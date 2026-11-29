-- Smart Retail · imported daily history (old program) is visible to the admin only
-- 'hist' (kv key) holds day-by-day revenue / markup / transactions imported from another system.
-- Like expenses, it must not be sent to cashiers or warehouse users.
insert into app.kv_admin_read values ('hist') on conflict do nothing;
