-- Smart Retail · shared store template (per store kind)
-- Settings a store admin enters in "მართვა" (extra payment methods, commissions, terminal comparison,
-- categories) live per store in app.kv, so a newly registered store started empty while an older one
-- had them. A template per store kind ('pet', ...) now fills every new store, and can be re-applied to
-- all existing stores of that kind whenever it changes.
--   * new store    : the template is merged in by a trigger on app.stores (also covers imports)
--   * merge rule   : never overwrites what a store already has. Lists are united, objects get the
--                    template's missing keys, scalars are only set when missing.
--   * later change : public.sr_platform_save_template(kind, kv) + public.sr_platform_apply_template(kind)
-- The template is stored in app.platform_records (coll 'settings', id 'store_template:<kind>').

create function app.merge_kv_value(cur jsonb, tpl jsonb) returns jsonb
language sql immutable set search_path = '' as $$
  select case
    when cur is null or cur = 'null'::jsonb then tpl
    when jsonb_typeof(cur) = 'array' and jsonb_typeof(tpl) = 'array' then
      cur || coalesce((select jsonb_agg(t.v order by t.o) from jsonb_array_elements(tpl) with ordinality t(v, o)
                        where not cur @> jsonb_build_array(t.v)), '[]'::jsonb)
    when jsonb_typeof(cur) = 'object' and jsonb_typeof(tpl) = 'object' then tpl || cur
    else cur
  end
$$;

create function app.apply_store_template(p_store uuid) returns int
language plpgsql volatile set search_path = '' as $$
declare k text; v jsonb; n int := 0; kind text; tpl jsonb; cur jsonb; mv jsonb;
begin
  select coalesce(doc->>'kind', '') into kind from app.stores where id = p_store;
  select doc->'kv' into tpl from app.platform_records where coll = 'settings' and id = 'store_template:' || kind;
  if tpl is null then return 0; end if;
  for k, v in select * from jsonb_each(tpl) loop
    select value into cur from app.kv where store_id = p_store and key = k;
    mv := app.merge_kv_value(cur, v);
    if mv is distinct from cur then
      insert into app.kv (store_id, key, value) values (p_store, k, mv)
      on conflict (store_id, key) do update set value = excluded.value, updated_at = now();
      n := n + 1;
    end if;
  end loop;
  return n;
end $$;

create function app.stores_apply_template() returns trigger language plpgsql set search_path = '' as $$
begin
  perform app.apply_store_template(new.id);
  return new;
end $$;
create trigger apply_template after insert on app.stores for each row execute function app.stores_apply_template();

-- Super Admin: replace the template of a kind ({"pma": [...], "fee": {...}, "cmp": {...}, "cats": [...]}).
create function public.sr_platform_save_template(p_kind text, p_kv jsonb) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
begin
  perform app.require_platform_admin();
  if jsonb_typeof(p_kv) is distinct from 'object' then raise exception 'BAD_TEMPLATE'; end if;
  insert into app.platform_records (coll, id, doc) values ('settings', 'store_template:' || coalesce(p_kind, ''), jsonb_build_object('kv', p_kv))
  on conflict (coll, id) do update set doc = excluded.doc, updated_at = now();
  return jsonb_build_object('ok', true);
end $$;

-- Super Admin: merge the template into every existing store of the kind (or all kinds when p_kind is null).
create function public.sr_platform_apply_template(p_kind text default null) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare s record; changed int := 0; stores int := 0; n int;
begin
  perform app.require_platform_admin();
  for s in select id from app.stores where p_kind is null or coalesce(doc->>'kind', '') = p_kind loop
    n := app.apply_store_template(s.id);
    stores := stores + 1;
    if n > 0 then changed := changed + 1; end if;
  end loop;
  return jsonb_build_object('stores', stores, 'changed', changed);
end $$;

revoke execute on function app.merge_kv_value(jsonb, jsonb), app.apply_store_template(uuid), app.stores_apply_template()
  from public, anon, authenticated;
revoke execute on function public.sr_platform_save_template(text, jsonb), public.sr_platform_apply_template(text) from public, anon;
grant execute on function public.sr_platform_save_template(text, jsonb), public.sr_platform_apply_template(text) to authenticated;

-- Pet-shop template, taken from the shop where these settings were first entered ("test").
insert into app.platform_records (coll, id, doc) values ('settings', 'store_template:pet', jsonb_build_object('kv', jsonb_build_object(
  'pma', jsonb_build_array('Bolt'),
  'fee', jsonb_build_object('Bolt', 20, 'Wolt', 25, 'Glovo', 25, 'Keepz', 3, 'ბარათი', 1.5),
  'cmp', jsonb_build_object('Web', 1, 'Bolt', 1, 'Wolt', 1, 'Glovo', 1, 'ჩარიცხვა', 1),
  'cats', jsonb_build_array('ანტიპარაზიტული საშუალებები', 'გადასაყვანი საშუალებები', 'გალიები', 'გასაპრანჭი აქსესუარები',
    'ზაზუნის სათამაშოები', 'თოკები და ჯაჭვები', 'თოკი და საყელური', 'თრითები', 'თუთიყუშის სათამაშოები', 'კაბა - თბილი',
    'კაბა - თხელი', 'კატების სათამაშოები', 'კატების საპირფარეშო', 'კატის სახლები', 'კომბინიზონი დუტის', 'კომფორტი',
    'მაისური - თბილი', 'მაისური - თხელი', 'მედალიონები', 'მშრალი კვება', 'ნაჭრის კომბინიზონი - თბილი',
    'ნაჭრის კომბინიზონი - თხელი', 'ორცხობილები და სასუსნაოები', 'პარფიუმერია და ჰიგიენა', 'პრინტიანი ჩანთები', 'ჟილეტი',
    'ჟილეტი დუტის', 'რულეტკები', 'სავარცხლები', 'სატარებელი შლეიკა (დახურული)', 'სატარებელი შლეიკა (ღია)', 'საწვიმრები',
    'საწოლები', 'სველი კვება', 'ფეხსაცმელი', 'ქუდები', 'ქურთუკი', 'ქურთუკი დუტის', 'ყელსაბამი', 'შამპუნები',
    'ძაღლების საპირფარეშო', 'ძაღლების სათამაშოები', 'ძაღლის სახლები', 'ჯამები', 'ჰუდი - თბილი', 'ჰუდი - თხელი'))))
on conflict (coll, id) do nothing;

-- bring the existing pet shops in line (nothing they already have is overwritten)
select app.apply_store_template(id) from app.stores where doc->>'kind' = 'pet';
