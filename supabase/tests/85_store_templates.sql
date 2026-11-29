-- Store template: new stores of a kind get it, existing stores are filled without losing their own settings.
begin;
create function pg_temp.ok(c boolean, msg text) returns void language plpgsql as
$$ begin if c is not true then raise exception 'FAILED: %', msg; end if; end $$;
create function pg_temp.err(q text) returns text language plpgsql as
$$ begin execute q; return ''; exception when others then return sqlerrm; end $$;
create function pg_temp.as_user(j jsonb) returns void language plpgsql as
$$ begin perform set_config('role', 'authenticated', true); perform set_config('request.jwt.claims', j::text, true); end $$;

insert into auth.users (id, email) values ('cccccccc-0000-0000-0000-000000000001', 'owner@example.com'),
                                          ('cccccccc-0000-0000-0000-000000000002', 'stranger@example.com');
insert into app.platform_admins (user_id, email) values ('cccccccc-0000-0000-0000-000000000001', 'owner@example.com');

-- an existing pet shop with its own settings, and a shop of another kind (inserted before the template is changed)
insert into app.stores (slug, name, doc) values ('oldpets', 'old', '{"kind":"pet"}'), ('shoes', 'shoes', '{"kind":"shoe"}');
insert into app.kv (store_id, key, value)
  select id, x.k, x.v from app.stores, (values ('fee', '{"Glovo": 20, "Wolt": 25}'::jsonb), ('cats', '["საკუთარი", "გალიები"]'::jsonb)) x(k, v)
  where slug = 'oldpets'
  on conflict (store_id, key) do update set value = excluded.value;
delete from app.kv where key = 'pma' and store_id = (select id from app.stores where slug = 'oldpets');  -- as if it predated the template

select pg_temp.as_user('{"role":"authenticated","sub":"cccccccc-0000-0000-0000-000000000002","aal":"aal2"}');
select pg_temp.ok(pg_temp.err($$select public.sr_platform_apply_template('pet')$$) = 'PLATFORM_ADMIN_REQUIRED', 'non-admin cannot apply');
select pg_temp.ok(pg_temp.err($$select public.sr_platform_save_template('pet','{}')$$) = 'PLATFORM_ADMIN_REQUIRED', 'non-admin cannot save');
reset role;

select pg_temp.as_user('{"role":"authenticated","sub":"cccccccc-0000-0000-0000-000000000001","aal":"aal2"}');
select public.sr_platform_save_template('pet', '{"pma":["Bolt"],"fee":{"Bolt":20,"Glovo":25},"cats":["გალიები","ჯამები"]}');
create temp table ap as select public.sr_platform_apply_template('pet') r;
grant select on ap to authenticated;
reset role;
select pg_temp.ok((select r->>'stores' from ap) = '1', 'applies to pet shops only');
select pg_temp.ok((select value from app.kv k join app.stores s on s.id = k.store_id where s.slug = 'oldpets' and key = 'pma') = '["Bolt"]', 'old shop got the payment method');
select pg_temp.ok((select value from app.kv k join app.stores s on s.id = k.store_id where s.slug = 'oldpets' and key = 'fee') = '{"Bolt": 20, "Glovo": 20, "Wolt": 25}', 'fees merged, own value kept');
select pg_temp.ok((select value from app.kv k join app.stores s on s.id = k.store_id where s.slug = 'oldpets' and key = 'cats') = '["საკუთარი", "გალიები", "ჯამები"]', 'categories united, no duplicates');
select pg_temp.ok(not exists (select 1 from app.kv k join app.stores s on s.id = k.store_id where s.slug = 'shoes' and key = 'pma'), 'other kinds untouched');
select pg_temp.as_user('{"role":"authenticated","sub":"cccccccc-0000-0000-0000-000000000001","aal":"aal2"}');
select pg_temp.ok((public.sr_platform_apply_template('pet'))->>'changed' = '0', 'second run changes nothing');

-- a store registered afterwards starts with the template
select public.sr_platform_register_store('{"login":"newpets","name":"ახალი","kind":"pet","plan":"std","branches":["მთავარი"]}'::jsonb);
reset role;
select pg_temp.ok((select value from app.kv k join app.stores s on s.id = k.store_id where s.slug = 'newpets' and key = 'pma') = '["Bolt"]', 'new shop has the payment method');
select pg_temp.ok((select value from app.kv k join app.stores s on s.id = k.store_id where s.slug = 'newpets' and key = 'cats') = '["გალიები", "ჯამები"]', 'new shop has the categories');
reset role;
rollback;
