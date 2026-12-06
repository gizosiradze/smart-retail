-- Low stock push: notify on every decrease at or below the threshold (2, then 1, then 0),
-- not only when the quantity first crosses it.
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
           else coalesce(prefs->'ev'->>p_kind, '0') = '1'
         end
$$;

-- distinct tag per quantity so each step shows as its own notification (same tag would replace silently)
create or replace function app.stock_push() returns trigger
language plpgsql volatile security definer set search_path = '' as $$
declare nm text;
begin
  begin
    if tg_op <> 'UPDATE' or new.qty >= old.qty then return new; end if;
    if not exists (select 1 from app.push_subs where store_id = new.store_id and prefs->'ev'->>'low' = '1') then return new; end if;
    select p.name into nm from app.products p where p.store_id = new.store_id and p.lid = new.product_lid and p.coll = 'p' limit 1;
    perform app.push_event(new.store_id, array['low'],
      case when new.qty <= 0 then 'მარაგი ამოიწურა · ' else 'მარაგი იწურება · ' end || coalesce(new.branch, ''),
      coalesce(nm, 'პროდუქტი') || coalesce(' (' || nullif(new.variant, '') || ')', '')
        || case when new.qty <= 0 then ' · დარჩა 0 ც.' else ' · დარჩა ' || new.qty::text || ' ც.' end,
      'low-' || new.skey || '-' || new.qty::text, new.branch, new.qty, old.qty);
  exception when others then null;
  end;
  return new;
end $$;
