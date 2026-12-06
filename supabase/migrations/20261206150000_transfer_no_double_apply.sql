-- Two people pressing "send" / "receive" / "cancel" on the same transfer at almost the same time must not
-- both succeed: each push carries its own stock changes, so the second one would move the stock twice.
-- The second push is refused as a whole (documents and stock), the first one stands.
create or replace function app.check_record(x app.ctx_t, c text, d jsonb, existing jsonb) returns void
language plpgsql stable set search_path = '' as $$
begin
  if c = 'tr' and existing is not null then
    -- a finished transfer never changes again (a different status, or a second receive/cancel with other details)
    if existing->>'st' in ('recv', 'cancel', 'merged') and d is distinct from existing then
      raise exception 'TRANSFER_CHANGED';
    end if;
    if existing->>'st' = 'sent' and d->>'st' is distinct from 'merged' then
      -- a stale device must not shrink a transfer that was merged meanwhile
      if (select coalesce(sum(app.to_num(l->>'q')), 0) from jsonb_array_elements(coalesce(d->'L', '[]'::jsonb)) l)
         < (select coalesce(sum(app.to_num(l->>'q')), 0) from jsonb_array_elements(coalesce(existing->'L', '[]'::jsonb)) l) then
        raise exception 'TRANSFER_CHANGED';
      end if;
      -- "send" pressed again on a transfer that is already sent: same lines, new sending time or sender
      if d->>'st' = 'sent'
         and (d->>'ts' is distinct from existing->>'ts' or d->>'us' is distinct from existing->>'us')
         and (select coalesce(sum(app.to_num(l->>'q')), 0) from jsonb_array_elements(coalesce(d->'L', '[]'::jsonb)) l)
           = (select coalesce(sum(app.to_num(l->>'q')), 0) from jsonb_array_elements(coalesce(existing->'L', '[]'::jsonb)) l) then
        raise exception 'TRANSFER_CHANGED';
      end if;
    end if;
  end if;
  if x.role = 'admin' then return; end if;
  -- warehouse staff only send transfers: confirming receipt belongs to the destination branch (or an admin)
  if x.role = 'wh' and c = 'tr' and d->>'st' = 'recv' and coalesce(existing->>'st', '') <> 'recv' then
    raise exception 'NO_PERMISSION rcv';
  end if;
  if x.role = 'cashier' then
    if c = 's' then
      if existing is null and x.branch <> '' and coalesce(d->>'b', '') <> x.branch then raise exception 'WRONG_BRANCH'; end if;
      if existing is null and coalesce(d->>'u', '') <> x.username then raise exception 'WRONG_USER'; end if;
    elsif c = 'c' then
      if not app.has_perm(x, 'reg') and existing is null then raise exception 'NO_PERMISSION reg'; end if;
    elsif c = 'cm' then
      if not app.has_perm(x, 'cmv') then raise exception 'NO_PERMISSION cmv'; end if;
    elsif c = 'tr' then
      -- cashiers only confirm receipt of transfers addressed to their branch
      if existing is null or not app.has_perm(x, 'rcv') or coalesce(d->>'to', '') <> x.branch then
        raise exception 'NO_PERMISSION rcv';
      end if;
    elsif c = 'hold' then
      if coalesce(d->>'u', '') <> x.username then raise exception 'WRONG_USER'; end if;
    elsif c = 'sh' then
      if x.branch <> '' and coalesce(d->>'b', x.branch) <> x.branch then raise exception 'WRONG_BRANCH'; end if;
    end if;
  end if;
end $$;
