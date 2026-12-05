-- Stale devices cannot undo a finished transfer or shrink a merged one.
begin;
create function pg_temp.err(d jsonb, o jsonb) returns text language plpgsql as
$$ declare x app.ctx_t; begin x.role := 'admin'; perform app.check_record(x, 'tr', d, o); return ''; exception when others then return sqlerrm; end $$;
do $$ declare a jsonb := '{"st":"sent","L":[{"q":1}]}'; b jsonb := '{"st":"sent","L":[{"q":1},{"q":2}]}'; begin
  assert pg_temp.err(b, a) = '', 'merge grows the target';
  assert pg_temp.err(jsonb_set(a, '{st}', '"merged"'), a) = '', 'source becomes merged';
  assert pg_temp.err(jsonb_set(b, '{st}', '"recv"'), b) = '', 'receive';
  assert pg_temp.err(a, b) = 'TRANSFER_CHANGED', 'stale overwrite';
  assert pg_temp.err(jsonb_set(a, '{st}', '"recv"'), b) = 'TRANSFER_CHANGED', 'stale receive of target';
  assert pg_temp.err(jsonb_set(a, '{st}', '"recv"'), '{"st":"merged"}') = 'TRANSFER_CHANGED', 'stale receive of source';
end $$;
rollback;
