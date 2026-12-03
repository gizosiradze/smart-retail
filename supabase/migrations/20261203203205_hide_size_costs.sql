-- products now carry per-size purchase prices (zc): cashiers must not receive them
create or replace function public.sr_pull(p_colls text[], p_cursors jsonb default '{}', p_limit int default 2000)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare
  x app.ctx_t := app.ctx();
  out jsonb := '{}';
  c text; meta app.colls; cur jsonb; t timestamptz; cid uuid;
  rows jsonb; rm jsonb; last_t timestamptz; last_id uuid; n int; strip text[];
begin
  p_limit := least(greatest(coalesce(p_limit, 2000), 50), 5000);
  foreach c in array p_colls loop
    cur := p_cursors->c;
    t := coalesce((cur->>'t')::timestamptz, '-infinity');
    cid := coalesce((cur->>'id')::uuid, '00000000-0000-0000-0000-000000000000');

    if c = 'st' then
      select coalesce(jsonb_object_agg(skey, qty), '{}'), max(updated_at) into rows, last_t
        from app.stock_levels where store_id = x.store_id and updated_at > t
         and (x.role = 'admin' or x.branch = '' or branch = x.branch or x.role = 'cashier');
      out := out || jsonb_build_object('st', jsonb_build_object('rows', rows,
                     'cursor', jsonb_build_object('t', coalesce(last_t, nullif(t, '-infinity'))), 'more', false));
      continue;
    elsif c = 'kv' then
      select coalesce(jsonb_object_agg(key, value), '{}'), max(updated_at) into rows, last_t
        from app.kv where store_id = x.store_id and updated_at > t
         and (x.role = 'admin' or key not in (select key from app.kv_admin_read));
      out := out || jsonb_build_object('kv', jsonb_build_object('rows', rows,
                     'cursor', jsonb_build_object('t', coalesce(last_t, nullif(t, '-infinity'))), 'more', false));
      continue;
    end if;

    select * into meta from app.colls where coll = c;
    if meta.coll is null then raise exception 'UNKNOWN_COLLECTION %', c; end if;
    if not (x.role = any (meta.read_roles)) then continue; end if;

    if c = 'us' then
      select coalesce(jsonb_agg(app.user_doc(u) order by u.updated_at, u.id) filter (where u.removed_at is null), '[]'),
             coalesce(jsonb_agg(u.id) filter (where u.removed_at is not null), '[]'),
             max(u.updated_at), count(*)
        into rows, rm, last_t, n
        from (select * from app.app_users where store_id = x.store_id and (updated_at, id) > (t, cid)
               order by updated_at, id limit p_limit) u;
      last_id := null;
    else
      strip := case when c in ('p','dp') and x.role = 'cashier' then array['cost','kv','kr','zc'] else array[]::text[] end;
      execute format($q$
        select coalesce(jsonb_agg((r.doc - $5) || jsonb_build_object('_k', r.id::text) order by r.updated_at, r.id)
                          filter (where r.removed_at is null %s), '[]'),
               coalesce(jsonb_agg(r.id) filter (where r.removed_at is not null %s), '[]'),
               max(r.updated_at), count(*), (array_agg(r.id order by r.updated_at desc, r.id desc))[1]
          from (select * from app.%I where store_id = $1 and (updated_at, id) > ($2, $3) %s
                 order by updated_at, id limit $4) r$q$,
        case when meta.tbl = 'products' then 'and r.coll = ' || quote_literal(c) else '' end,
        case when meta.tbl = 'products' then 'or (r.removed_at is null and r.coll <> ' || quote_literal(c) || ')' else '' end,
        meta.tbl,
        case when t = '-infinity' then 'and removed_at is null' else '' end)
      into rows, rm, last_t, n, last_id
      using x.store_id, t, cid, p_limit, strip;
      if meta.tbl = 'products' and t = '-infinity' then
        -- first load: only rows that currently belong to this collection
        rows := coalesce((select jsonb_agg(e) from jsonb_array_elements(rows) e), '[]');
      end if;
    end if;

    out := out || jsonb_build_object(c, jsonb_build_object('rows', rows, 'rm', rm, 'more', n >= p_limit,
      'cursor', case when last_t is null then cur
                     else jsonb_build_object('t', last_t, 'id', coalesce(last_id::text, cid::text)) end));
  end loop;
  return out;
end $$;
