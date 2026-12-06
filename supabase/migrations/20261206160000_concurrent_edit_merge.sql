-- Two people editing the same record (a product, a supplier, a customer) at almost the same time:
-- the page sends the version it started from ("_base") next to the new one. If the stored record changed
-- meanwhile, only the fields this user really changed are applied on top of the stored record (a field-by-field
-- three-way merge), so the other user's changes to other fields are kept. Without "_base" nothing changes.
create or replace function app.merge_base() returns trigger language plpgsql set search_path = '' as $$
declare b jsonb := new.doc->'_base';
begin
  if b is null then return new; end if;
  new.doc := new.doc - '_base';
  if tg_op = 'UPDATE' and jsonb_typeof(b) = 'object' and old.removed_at is null and old.doc is distinct from b
     and (to_jsonb(old)->>'coll') is not distinct from (to_jsonb(new)->>'coll') then
    new.doc := (old.doc || coalesce((select jsonb_object_agg(k, new.doc->k)
                                       from jsonb_object_keys(new.doc || b) k
                                      where new.doc->k is distinct from b->k and new.doc ? k), '{}'::jsonb))
               - coalesce((select array_agg(k) from jsonb_object_keys(new.doc || b) k
                            where new.doc->k is distinct from b->k and not new.doc ? k), '{}'::text[]);
  end if;
  return new;
end $$;

drop trigger if exists a_merge_base on app.products;
create trigger a_merge_base before insert or update on app.products for each row execute function app.merge_base();
drop trigger if exists a_merge_base on app.suppliers;
create trigger a_merge_base before insert or update on app.suppliers for each row execute function app.merge_base();
drop trigger if exists a_merge_base on app.customers;
create trigger a_merge_base before insert or update on app.customers for each row execute function app.merge_base();

-- small shared objects: each user changes only their own part, so keep what others saved meanwhile
--   favu = favourites per user, glc = goal flag per branch (merge by key), lgn = counter (the larger one wins)
create or replace function app.merge_kv() returns trigger language plpgsql set search_path = '' as $$
begin
  if tg_op = 'UPDATE' then
    if new.key in ('favu', 'glc') and jsonb_typeof(old.value) = 'object' and jsonb_typeof(new.value) = 'object' then
      new.value := old.value || new.value;
    elsif new.key = 'lgn' and jsonb_typeof(old.value) = 'number' and jsonb_typeof(new.value) = 'number' then
      new.value := to_jsonb(greatest((old.value #>> '{}')::numeric, (new.value #>> '{}')::numeric));
    end if;
  end if;
  return new;
end $$;
drop trigger if exists a_merge_kv on app.kv;
create trigger a_merge_kv before insert or update on app.kv for each row execute function app.merge_kv();
