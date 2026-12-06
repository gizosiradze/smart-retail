-- Warehouse staff send transfers but cannot receive them.
begin;
create function pg_temp.ctx(r text) returns app.ctx_t language plpgsql as
$$ declare x app.ctx_t; begin x.role := r; x.branch := ''; return x; end $$;
create function pg_temp.err(r text, d jsonb, o jsonb) returns text language plpgsql as
$$ begin perform app.check_record(pg_temp.ctx(r), 'tr', d, o); return ''; exception when others then return sqlerrm; end $$;
do $$ begin
  assert pg_temp.err('wh', '{"st":"sent"}', null) = '', 'wh sends';
  assert pg_temp.err('wh', '{"st":"recv"}', '{"st":"sent"}') = 'NO_PERMISSION rcv', 'wh cannot receive';
  assert pg_temp.err('wh', '{"st":"recv"}', null) = 'NO_PERMISSION rcv', 'wh cannot create a received transfer';
  assert pg_temp.err('wh', '{"st":"recv"}', '{"st":"recv"}') = '', 'old received records are not blocked by the receive rule';
  assert pg_temp.err('wh', '{"st":"recv","note":"x"}', '{"st":"recv"}') = 'TRANSFER_CHANGED', 'a finished transfer no longer changes';
  assert pg_temp.err('admin', '{"st":"recv"}', '{"st":"sent"}') = '', 'admin receives';
end $$;
rollback;
