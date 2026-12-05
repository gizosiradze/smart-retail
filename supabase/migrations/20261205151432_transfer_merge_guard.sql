-- Merging transfers: protect finished and merged transfers from stale devices.
create or replace function app.check_record(x app.ctx_t, c text, d jsonb, existing jsonb) returns void
language plpgsql stable set search_path = '' as $$
begin
  -- a stale device must not undo a finished transfer, or shrink one that was merged meanwhile
  if c = 'tr' and existing is not null then
    if existing->>'st' in ('recv', 'cancel', 'merged') and d->>'st' is distinct from existing->>'st' then
      raise exception 'TRANSFER_CHANGED';
    end if;
    if existing->>'st' = 'sent' and d->>'st' is distinct from 'merged'
       and (select coalesce(sum(app.to_num(l->>'q')), 0) from jsonb_array_elements(coalesce(d->'L', '[]'::jsonb)) l)
         < (select coalesce(sum(app.to_num(l->>'q')), 0) from jsonb_array_elements(coalesce(existing->'L', '[]'::jsonb)) l) then
      raise exception 'TRANSFER_CHANGED';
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
