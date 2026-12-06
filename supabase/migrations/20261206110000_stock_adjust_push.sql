-- Stock correction from the product edit page (reason "მარაგის შესწორება: <comment>") reaches admins as a notification.
-- New event kind "adj". On by default: a device that never chose is treated as wanting it.

create or replace function app.push_clean(p jsonb) returns jsonb
language sql immutable set search_path = '' as $$
  select jsonb_build_object(
    'ev', coalesce((select jsonb_object_agg(k, case when coalesce(p->'ev'->>k, case when k = 'adj' then '1' end) in ('1', 'true') then 1 else 0 end)
                      from unnest(array['sale','ret','big','sho','shc','shd','cm','pu','trs','trr','trd','low','adj']) k), '{}'::jsonb),
    'bigN', least(greatest(coalesce(app.to_num(p->>'bigN'), 500), 0), 10000000),
    'lowN', least(greatest(floor(coalesce(app.to_num(p->>'lowN'), 2)), 0), 1000),
    'br', coalesce((select jsonb_agg(b) from (
                      select left(x, 100) b from jsonb_array_elements_text(
                        case when jsonb_typeof(p->'br') = 'array' then p->'br' else '[]'::jsonb end) x limit 50) q), '[]'::jsonb))
$$;

create or replace function app.push_wants(prefs jsonb, p_kind text, p_branch text, p_amount numeric, p_prev numeric) returns boolean
language sql immutable set search_path = '' as $$
  select (coalesce(jsonb_array_length(case when jsonb_typeof(prefs->'br') = 'array' then prefs->'br' end), 0) = 0
          or p_branch is null or prefs->'br' ? p_branch)
     and case p_kind
           when 'big' then coalesce(prefs->'ev'->>'big', '0') = '1'
                           and coalesce(p_amount, 0) >= coalesce(app.to_num(prefs->>'bigN'), 500)
           when 'low' then coalesce(prefs->'ev'->>'low', '0') = '1'
                           and p_amount <= coalesce(app.to_num(prefs->>'lowN'), 2)
           when 'sale' then coalesce(prefs->'ev'->>'sale', '1') = '1'
           when 'ret' then coalesce(prefs->'ev'->>'ret', '1') = '1'
           when 'adj' then coalesce(prefs->'ev'->>'adj', '1') = '1'
           else coalesce(prefs->'ev'->>p_kind, '0') = '1'
         end
$$;

create function app.stock_adjust_push() returns trigger
language plpgsql volatile security definer set search_path = '' as $$
declare d jsonb := new.doc; o numeric := app.to_num(new.doc->>'o'); n numeric := app.to_num(new.doc->>'n'); df numeric;
begin
  begin
    if d->>'k' <> 'stock' or coalesce(d->>'r', '') not like 'მარაგის შესწორება%' or o is null or n is null then return new; end if;
    if coalesce(app.ms_to_ts(d->>'t'), now()) < now() - interval '1 day' then return new; end if;   -- late sync is not news
    df := n - o;
    perform app.push_event(new.store_id, array['adj'],
      'მარაგი შესწორდა · ' || coalesce(d->>'b', ''),
      coalesce(d->>'e', 'პროდუქტი') || coalesce(' (' || nullif(d->>'z', '') || ')', '')
        || ' · ' || o::text || ' → ' || n::text || ' (' || case when df > 0 then '+' else '' end || df::text || ' ც.)'
        || coalesce(' · ' || nullif(d->>'un', ''), '')
        || coalesce(' · ' || nullif(btrim(regexp_replace(d->>'r', '^მარაგის შესწორება:?', '')), ''), ''),
      'adj-' || new.id, d->>'b');
  exception when others then null;
  end;
  return new;
end $$;
create trigger audit_stock_adjust_push after insert on app.audit_log for each row execute function app.stock_adjust_push();

revoke execute on function app.stock_adjust_push() from public, anon, authenticated;
grant execute on function app.stock_adjust_push() to service_role;
