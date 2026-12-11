-- lisany_accounts (passkey sxemi) yoxlaması. Tranzaksiya içində işlət, sonda ROLLBACK:
--   cd backend/supabase && (echo 'begin;'; cat tests/lisany_accounts_test.sql; echo 'rollback;') \
--     | ssh lisany 'sudo docker exec -i lisany-db psql -U supabase_admin -d postgres -v ON_ERROR_STOP=1 -q'
-- İstifadəçilər birbaşa auth.users-ə yazılır (GoTrue-suz); auth.uid() request.jwt.claims ilə verilir.

create temp table t_ids as select gen_random_uuid() as a, gen_random_uuid() as b, gen_random_uuid() as c;
grant select on t_ids to authenticated, anon;
create temp table t_code (code text);
grant insert on t_code to authenticated;

insert into auth.users (instance_id, id, aud, role, email, encrypted_password, email_confirmed_at, created_at, updated_at)
select '00000000-0000-0000-0000-000000000000', id, 'authenticated', 'authenticated', mail,
       extensions.crypt('parol12345', extensions.gen_salt('bf', 4)), now(), now(), now()
from (select a as id, lisany_recovery_email('AAAA-AAAA-AAAA-AAAA-AAAA-AAAA') as mail from t_ids
      union all select b, lisany_recovery_email('BBBB-BBBB-BBBB-BBBB-BBBB-BBBB') from t_ids
      union all select c, 'admin@example.com' from t_ids) x;
insert into auth.identities (provider_id, user_id, identity_data, provider, created_at, updated_at)
select id::text, id, jsonb_build_object('sub', id::text, 'email', email), 'email', now(), now()
from auth.users where id in (select a from t_ids union all select b from t_ids);

do $$
declare r jsonb; e text;
begin
  -- gizli e-poçt qaydası (app-dakı recoveryEmail() ilə eyni olmalıdır — Dart testi bu dəyəri yoxlayır)
  e := lisany_recovery_email('abcd efgh-jkmn-pqrs-tvwx-yz01');
  assert e = lisany_recovery_email('ABCD-EFGH-JKMN-PQRS-TVWX-YZ01'), e;
  assert lisany_is_app_email(e) and not lisany_is_app_email('x@example.com'), e;
  raise notice 'recovery_email(ABCD-EFGH-JKMN-PQRS-TVWX-YZ01) = %', e;

  -- hook
  r := lisany_before_user_created(jsonb_build_object('user', jsonb_build_object('email', e),
         'metadata', jsonb_build_object('ip_address', '198.51.100.7')));
  assert r = '{}'::jsonb, r::text;
  r := lisany_before_user_created('{"user":{"email":"kimse@gmail.com"},"metadata":{"ip_address":"198.51.100.8"}}');
  assert r -> 'error' ->> 'message' = 'signup_closed', r::text;
  insert into lisany_admin_emails values ('kimse@gmail.com');
  r := lisany_before_user_created('{"user":{"email":"KIMSE@gmail.com"},"metadata":{"ip_address":"198.51.100.8"}}');
  assert r = '{}'::jsonb, r::text;
  for i in 1..4 loop
    perform lisany_before_user_created(jsonb_build_object('user', jsonb_build_object('email', e),
              'metadata', jsonb_build_object('ip_address', '198.51.100.7')));
  end loop;
  r := lisany_before_user_created(jsonb_build_object('user', jsonb_build_object('email', e),
         'metadata', jsonb_build_object('ip_address', '198.51.100.7')));
  assert (r -> 'error' ->> 'http_code')::int = 429, r::text;
end $$;

-- ---- istifadəçi A
set local role authenticated;
select set_config('request.jwt.claims', json_build_object('sub', (select a from t_ids), 'role', 'authenticated')::text, true);

do $$
declare r jsonb; ok boolean;
begin
  r := lisany_me();
  assert r -> 'account' ->> 'rev' = '0' and r -> 'account' ->> 'username' is null, r::text;
  -- uçdan-uca: açarsız yazı yoxdur; açar parolla qorunur
  r := lisany_save_progress('AQ==', '{}', 0);
  assert r->>'error' = 'no_keys', r::text;
  r := lisany_set_keys('sehv', '{"v":1}', repeat('A', 43) || '=', 'AQ==');
  assert r->>'error' = 'bad_credentials', r::text;
  r := lisany_set_keys('parol12345', '{"v":1}', 'pis-acar', 'AQ==');
  assert r->>'error' = 'bad_keys', r::text;
  r := lisany_set_keys('parol12345', '{"v":1,"salt":"x"}', repeat('A', 43) || '=', 'AQ==');
  assert (r->>'ok')::boolean, r::text;
  r := lisany_set_keys('parol12345', '{"v":2}', repeat('B', 43) || '=', 'AQ==');
  assert r->>'error' = 'keys_exist', r::text;
  r := lisany_save_progress('SIFRELI-1',
         '{"lessonsDone":2,"crowns":1,"xp":120,"streak":4,"lastStudyDay":"2026-12-08","lessonLevels":{"1":3,"2":1,"x":5}}', 0);
  assert (r->>'rev')::int = 1, r::text;
  r := lisany_save_progress('SIFRELI-2', '{"xp":1}', 0);
  assert r->>'error' = 'conflict' and r->>'progress_enc' = 'SIFRELI-1' and r->'progress' = '{}', r::text;
  r := lisany_me();
  assert r->'account'->>'progress_enc' = 'SIFRELI-1' and r->'account'->'key_wrap'->>'salt' = 'x', r::text;
  r := lisany_update_profile('Admin', false, true);
  assert r->>'error' = 'reserved_username', r::text;
  r := lisany_update_profile('smoke_a', true, true);
  assert (r->'account'->>'share_progress')::boolean, r::text;
  r := lisany_update_profile(null, true, true);           -- adsız paylaşma olmur
  assert not (r->'account'->>'share_progress')::boolean, r::text;
  r := lisany_update_profile('smoke_a', false, true);

  r := lisany_change_password('sehv', 'yeni-parol-1', '{"v":1}');
  assert r->>'error' = 'bad_credentials', r::text;
  r := lisany_change_password('parol12345', 'qisa', '{"v":1}');
  assert r->>'error' = 'weak_password', r::text;
  r := lisany_change_password('parol12345', 'yeni-parol-1', null);   -- açar yenidən bağlanmalıdır
  assert r->>'error' = 'bad_keys', r::text;
  r := lisany_change_password('parol12345', 'yeni-parol-1', '{"v":1,"salt":"y"}');
  assert (r->>'ok')::boolean, r::text;
  assert lisany_me()->'account'->'key_wrap'->>'salt' = 'y', 'açar yeni parolla bağlanmadı';
  r := lisany_new_recovery_code('parol12345');
  assert r->>'error' = 'bad_credentials', r::text;
  r := lisany_new_recovery_code('yeni-parol-1');
  assert r->>'recovery_code' ~ '^[0-9A-Z]{4}(-[0-9A-Z]{4}){5}$', r::text;
  insert into t_code values (r->>'recovery_code');

  -- authenticated-in sütun icazəsi admin paneli üçündür; RLS adi istifadəçiyə heç nə göstərmir.
  assert (select count(*) from lisany_accounts) = 0, 'adi istifadəçi lisany_accounts-u birbaşa gördü';
  begin
    perform progress from lisany_accounts;
    ok := true;
  exception when insufficient_privilege then ok := false;
  end;
  assert not ok, 'progress sütunu birbaşa oxundu';
  begin
    perform lisany_before_user_created('{}');
    ok := true;
  exception when insufficient_privilege then ok := false;
  end;
  assert not ok, 'hook RPC kimi çağırıldı';
end $$;

reset role;
do $$
begin
  assert (select email from auth.users where id = (select a from t_ids)) = lisany_recovery_email((select code from t_code)),
    'e-poçt yeni koda keçməli idi';
  assert (select email from auth.identities where user_id = (select a from t_ids)) = lisany_recovery_email((select code from t_code)),
    'identity e-poçtu da';
end $$;
set local role authenticated;

-- ---- istifadəçi B: paylaşma və dostlar
select set_config('request.jwt.claims', json_build_object('sub', (select b from t_ids), 'role', 'authenticated')::text, true);
do $$
declare r jsonb;
begin
  r := lisany_profile('smoke_a');                         -- A paylaşmır
  assert r->>'error' = 'not_found', r::text;
  r := lisany_friend_add('smoke_a');
  assert r->>'error' = 'need_username', r::text;
  perform lisany_update_profile('smoke_b', true, true);   -- B paylaşır
  r := lisany_friend_add('smoke_a');                      -- A gizlidir: ad ilə tapılmır (20261211150000)
  assert r->>'error' = 'not_found', r::text;
end $$;

select set_config('request.jwt.claims', json_build_object('sub', (select a from t_ids), 'role', 'authenticated')::text, true);
do $$
declare r jsonb;
begin
  r := lisany_friend_add('smoke_b');
  assert r->>'status' = 'requested', r::text;
  r := lisany_friends();
  assert r->'outgoing' = '["smoke_b"]', r::text;
end $$;

select set_config('request.jwt.claims', json_build_object('sub', (select b from t_ids), 'role', 'authenticated')::text, true);
do $$
declare r jsonb;
begin
  r := lisany_friends();
  assert r->'incoming' = '["smoke_a"]', r::text;
  r := lisany_friend_add('smoke_a');                      -- A məni əlavə edib — indi tapılır
  assert r->>'status' = 'friends', r::text;
  r := lisany_profile('smoke_a');                         -- dost görür
  assert (r->>'is_friend')::boolean and (r->>'lessons_done')::int = 2 and r->'lesson_levels'->>'1' = '3', r::text;
  r := lisany_delete_account('sehv');
  assert r->>'error' = 'bad_credentials', r::text;
  r := lisany_delete_account('parol12345');
  assert (r->>'ok')::boolean, r::text;
end $$;
reset role;
do $$ begin assert not exists (select 1 from auth.users where id = (select b from t_ids)), 'B silinmədi'; end $$;
set local role authenticated;

-- ---- admin (app e-poçtu yox): hesab sətri yaranmır
select set_config('request.jwt.claims', json_build_object('sub', (select c from t_ids), 'role', 'authenticated')::text, true);
do $$
begin
  assert lisany_me()->>'error' = 'no_account';
end $$;

-- ---- anon
reset role;
set local role anon;
select set_config('request.jwt.claims', '{"role":"anon"}', true);
do $$
declare r jsonb; ok boolean;
begin
  r := lisany_profile('smoke_a');
  assert r->>'error' = 'not_found', r::text;
  r := lisany_leaderboard();
  assert r ? 'top', r::text;
  begin
    perform lisany_me();
    ok := true;
  exception when insufficient_privilege then ok := false;
  end;
  assert not ok, 'anon lisany_me-ni çağırdı';
  raise notice 'lisany_accounts (passkey): HAMISI KEÇDİ';
end $$;
