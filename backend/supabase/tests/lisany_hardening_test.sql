-- Sərtləşdirmə (20261211150000_lisany_hardening.sql) yoxlaması. Tranzaksiya içində, sonda ROLLBACK:
--   cd backend/supabase && (echo 'begin;'; cat tests/lisany_hardening_test.sql; echo 'rollback;') \
--     | ssh lisany 'sudo docker exec -i lisany-db psql -U supabase_admin -d postgres -v ON_ERROR_STOP=1 -q'
-- Miqrasiya hələ tətbiq olunmayıbsa onu da eyni tranzaksiyaya qoş (test faylından əvvəl).
-- Bir tranzaksiyada now() sabitdir: reytinq keşi «təzə» qalır, eyni istifadəçinin təkrar yazısı limitə
-- düşmür — ona görə vaxt lazım olan yerlərdə sütunlar admin kimi geri çəkilir. `authenticated` rolu
-- lisany_today()-i çağıra bilmir — Bakı günü `(now() at time zone 'Asia/Baku')::date` ilə yazılır.
-- A, B, C — app hesabları; T — müəllim, S — şagird.

create temp table t_ids as select gen_random_uuid() as a, gen_random_uuid() as b, gen_random_uuid() as c,
                                  gen_random_uuid() as t, gen_random_uuid() as s;
grant select on t_ids to authenticated, anon;
create temp table t_class (id uuid, code text);
grant select, insert on t_class to authenticated;

insert into auth.users (instance_id, id, aud, role, email, encrypted_password, email_confirmed_at, created_at, updated_at)
select '00000000-0000-0000-0000-000000000000', id, 'authenticated', 'authenticated', lisany_recovery_email(code),
       extensions.crypt('parol12345', extensions.gen_salt('bf', 4)), now(), now(), now()
from (select a as id, 'HAAA-AAAA-AAAA-AAAA-AAAA-AAAA' as code from t_ids
      union all select b, 'HBBB-BBBB-BBBB-BBBB-BBBB-BBBB' from t_ids
      union all select c, 'HCCC-CCCC-CCCC-CCCC-CCCC-CCCC' from t_ids
      union all select t, 'HTTT-TTTT-TTTT-TTTT-TTTT-TTTT' from t_ids
      union all select s, 'HSSS-SSSS-SSSS-SSSS-SSSS-SSSS' from t_ids) x;

-- ---- 2.6: IP-siz qeydiyyat ayrıca qovadadır (əvvəl bütün dünya «unknown» 5/saat idi)
delete from lisany_rate where bucket in ('signup', 'signup:noip', 'signup:203.0.113.9');
set local client_min_messages = error;                          -- hook-un 31 xəbərdarlığı
do $$
declare r jsonb; e text := lisany_recovery_email('HZZZ-ZZZZ-ZZZZ-ZZZZ-ZZZZ-ZZZZ'); ok integer := 0;
begin
  for i in 1..40 loop
    r := lisany_before_user_created(jsonb_build_object('user', jsonb_build_object('email', e),
           'metadata', jsonb_build_object('ip_address', case when i % 2 = 0 then '' else null end)));
    exit when r ? 'error';
    ok := ok + 1;
  end loop;
  assert ok = 30 and (r -> 'error' ->> 'http_code')::int = 429, format('IP-siz: %s keçdi, %s', ok, r);
  -- IP-li qova ayrıdır və əvvəlki kimi 5/saat
  for i in 1..5 loop
    r := lisany_before_user_created(jsonb_build_object('user', jsonb_build_object('email', e),
           'metadata', jsonb_build_object('ip_address', '203.0.113.9')));
    assert r = '{}'::jsonb, r::text;
  end loop;
  r := lisany_before_user_created(jsonb_build_object('user', jsonb_build_object('email', e),
         'metadata', jsonb_build_object('ip_address', '203.0.113.9')));
  assert (r -> 'error' ->> 'http_code')::int = 429, r::text;
  r := lisany_before_user_created('{"user":{"email":"kimse@example.com"},"metadata":{}}');
  assert r -> 'error' ->> 'message' = 'signup_closed', r::text;
end $$;
set local client_min_messages = notice;

set local role authenticated;

-- ---- 1b: A-nın açıq xülasəsi hədlənir
select set_config('request.jwt.claims', json_build_object('sub', (select a from t_ids), 'role', 'authenticated')::text, true);
do $$
declare r jsonb;
begin
  perform lisany_me();
  perform lisany_set_keys('parol12345', '{"v":1}', repeat('A', 43) || '=', 'AQ==');
  r := lisany_save_progress('A1', jsonb_build_object('lessonsDone', 500, 'crowns', 9999, 'xp', 100000,
         'streak', 365, 'lastStudyDay', to_char((now() at time zone 'Asia/Baku')::date, 'YYYY-MM-DD')), 0);
  assert (r->>'rev')::int = 1, r::text;
end $$;

reset role;
do $$
declare x lisany_accounts;
begin
  select * into x from lisany_accounts where user_id = (select a from t_ids);
  assert x.lessons_done = 88 and x.crowns = 88, format('dərs/tac: %s/%s', x.lessons_done, x.crowns);
  assert x.xp = 2000, format('XP artımı +2000 ilə hədlənməli idi: %s', x.xp);
  assert x.streak = 1, format('bu gün yaranan hesabın seriyası ≤ 1: %s', x.streak);
  assert x.progress_saved_at = now(), 'progress_saved_at yazılmadı';
  -- hesab 10 gün əvvəl yaranıb; son yazı 1 saniyə əvvəl olub
  update lisany_accounts set created_at = now() - interval '10 days', progress_saved_at = now() - interval '1 second'
  where user_id = x.user_id;
end $$;
set local role authenticated;

do $$
declare r jsonb;
begin
  r := lisany_save_progress('A2', '{"xp":100000}', 0);          -- köhnə rev: conflict limitdən əvvəl
  assert r->>'error' = 'conflict', r::text;
  r := lisany_save_progress('A2', '{"xp":100000}', 1);          -- 1 s əvvəl yazılıb
  assert r->>'error' = 'rate_limited' and not r ? 'rev', r::text;
  assert (lisany_me()->'account'->>'rev')::int = 1 and lisany_me()->'account'->>'progress_enc' = 'A1',
    'rate_limited yazmamalı idi';
end $$;

reset role;
update lisany_accounts set progress_saved_at = now() - interval '3 seconds' where user_id = (select a from t_ids);
set local role authenticated;
do $$
declare r jsonb;
begin
  r := lisany_save_progress('A3', jsonb_build_object('lessonsDone', 5, 'crowns', 2, 'xp', 100000, 'streak', 365,
         'lastStudyDay', to_char((now() at time zone 'Asia/Baku')::date, 'YYYY-MM-DD')), 1);
  assert (r->>'rev')::int = 2, r::text;
  -- eyni tranzaksiyada təkrar yazı limitə düşmür (yalnız testlər üçün; PostgREST hər RPC-ni ayrı işlədir)
  r := lisany_save_progress('A4', jsonb_build_object('lessonsDone', 5, 'crowns', 2, 'xp', 3000, 'streak', 3,
         'lastStudyDay', to_char((now() at time zone 'Asia/Baku')::date, 'YYYY-MM-DD')), 2);
  assert (r->>'rev')::int = 3, r::text;
end $$;

reset role;
do $$
declare x lisany_accounts;
begin
  select * into x from lisany_accounts where user_id = (select a from t_ids);
  -- A3: 2000 + 2000 = 4000, seriya 10 gün + 1 = 11; A4: azalma sərbəstdir (sıfırlama)
  assert x.xp = 3000 and x.streak = 3 and x.lessons_done = 5 and x.progress_enc = 'A4',
    format('xp %s, seriya %s, dərs %s', x.xp, x.streak, x.lessons_done);
end $$;
set local role authenticated;
do $$
declare r jsonb;
begin
  r := lisany_save_progress('A5', '{"xp":999999,"streak":365}', 3);
  assert (r->>'rev')::int = 4, r::text;
end $$;
reset role;
do $$
declare x lisany_accounts;
begin
  select * into x from lisany_accounts where user_id = (select a from t_ids);
  assert x.xp = 5000 and x.streak = 11, format('xp %s (5000), seriya %s (11)', x.xp, x.streak);
  update lisany_accounts set xp = 4000, lessons_done = 5, crowns = 2 where user_id = x.user_id;
end $$;
set local role authenticated;

-- ---- 1a: reytinq keşi. A və B paylaşır; B A-dan öndədir.
do $$
declare r jsonb;
begin
  r := lisany_update_profile('hard_a', true, true);
  assert (r->'account'->>'share_progress')::boolean, r::text;
  r := lisany_leaderboard();                                   -- yeri dərhal görür (tək sətir yazıldı)
  assert r->'me'->>'username' = 'hard_a' and (r->'me'->>'rank')::int >= 1, r::text;
end $$;

select set_config('request.jwt.claims', json_build_object('sub', (select b from t_ids), 'role', 'authenticated')::text, true);
do $$
declare r jsonb;
begin
  perform lisany_me();
  perform lisany_set_keys('parol12345', '{"v":1}', repeat('B', 43) || '=', 'AQ==');
  perform lisany_save_progress('B1', jsonb_build_object('lessonsDone', 7, 'crowns', 1, 'xp', 900), 0);
  r := lisany_update_profile('hard_b', true, true);
  assert (r->'account'->>'share_progress')::boolean, r::text;
end $$;

reset role;
update lisany_board_meta set refreshed_at = '-infinity';         -- keş köhnəlib
set local role anon;
select set_config('request.jwt.claims', '{"role":"anon"}', true);
do $$
declare r jsonb;
begin
  r := lisany_leaderboard(500);                                 -- ən çox 100
  assert r ? 'top' and r->'me' = 'null' and jsonb_array_length(r->'top') <= 100, r::text;
end $$;
reset role;
do $$
begin
  assert (select refreshed_at from lisany_board_meta) = now(), 'keş yenilənmədi';
  assert (select place from lisany_board_cache where user_id = (select b from t_ids))
       < (select place from lisany_board_cache where user_id = (select a from t_ids)), 'B A-dan öndə olmalıdır';
  -- Keş təzədir: B-nin sətrini silsək, növbəti sorğu yenidən qurmur (dəqiqədə bir dəfə)
  delete from lisany_board_cache where user_id = (select b from t_ids);
end $$;
set local role authenticated;
select set_config('request.jwt.claims', json_build_object('sub', (select b from t_ids), 'role', 'authenticated')::text, true);
do $$
declare r jsonb;
begin
  r := lisany_leaderboard();
  assert r->'me' = 'null', 'təzə keş yenidən qurulmamalı idi: ' || r::text;
end $$;
reset role;
update lisany_board_meta set refreshed_at = now() - interval '61 seconds';
set local role authenticated;
do $$
declare r jsonb; ra int; rb int;
begin
  r := lisany_leaderboard();
  rb := (r->'me'->>'rank')::int;
  assert r->'me'->>'username' = 'hard_b' and rb >= 1, '61 s sonra yenidən qurulmalı idi: ' || r::text;
  -- Gizlənən dərhal çıxır (keş hələ təzədir)
  perform lisany_update_profile('hard_b', false, true);
  r := lisany_leaderboard();
  assert r->'me' = 'null' and not exists (
    select 1 from jsonb_array_elements(r->'top') e where e->>'username' = 'hard_b'), r::text;
  perform lisany_update_profile('hard_b', true, false);          -- profil açıq, reytinqdə yox
  assert lisany_leaderboard()->'me' = 'null', 'in_leaderboard=false';
  perform lisany_update_profile('hard_b', true, true);
end $$;

-- ---- 1d: gizli hesab ad ilə tapılmır. C-nin adı var, paylaşmır.
select set_config('request.jwt.claims', json_build_object('sub', (select c from t_ids), 'role', 'authenticated')::text, true);
do $$
begin
  perform lisany_me();
  perform lisany_update_profile('hard_c', false, true);
end $$;

select set_config('request.jwt.claims', json_build_object('sub', (select b from t_ids), 'role', 'authenticated')::text, true);
do $$
declare r jsonb;
begin
  r := lisany_friend_add('hard_c');
  assert r->>'error' = 'not_found', 'gizli hesab: ' || r::text;
  r := lisany_friend_add('hard_yoxdur_x');
  assert r->>'error' = 'not_found', r::text;                   -- yoxdur da eynidir
  r := lisany_friend_remove('hard_c');
  assert r->>'error' = 'not_found', r::text;
  r := lisany_friend_remove('hard_yoxdur_x');
  assert r->>'error' = 'not_found', r::text;
  r := lisany_friend_add('hard_b');
  assert r->>'error' = 'self', r::text;
end $$;

-- C (gizli) paylaşan B-ni əlavə edir — sorğu gedir
select set_config('request.jwt.claims', json_build_object('sub', (select c from t_ids), 'role', 'authenticated')::text, true);
do $$
declare r jsonb;
begin
  r := lisany_friend_add('hard_b');
  assert r->>'status' = 'requested', r::text;
end $$;

-- B indi C-ni tapır (o məni əlavə edib) — qəbul edir, sonra silir
select set_config('request.jwt.claims', json_build_object('sub', (select b from t_ids), 'role', 'authenticated')::text, true);
do $$
declare r jsonb;
begin
  r := lisany_friends();
  assert r->'incoming' = '["hard_c"]', r::text;
  r := lisany_friend_add('hard_c');
  assert r->>'status' = 'friends', r::text;
  r := lisany_profile('hard_c');
  assert (r->>'is_friend')::boolean, r::text;
  r := lisany_friend_remove('hard_c');
  assert (r->>'ok')::boolean, r::text;
  r := lisany_friend_remove('hard_c');                          -- əlaqə qalmadı → yenə gizli
  assert r->>'error' = 'not_found', r::text;
end $$;

-- Moderasiya ilə gizlədilmiş (paylaşsa da) tapılmır
reset role;
update lisany_accounts set hidden = true where user_id = (select b from t_ids);
set local role authenticated;
select set_config('request.jwt.claims', json_build_object('sub', (select c from t_ids), 'role', 'authenticated')::text, true);
do $$
declare r jsonb;
begin
  r := lisany_friend_add('hard_b');
  assert r->>'error' = 'not_found', 'hidden: ' || r::text;
end $$;
reset role;
update lisany_accounts set hidden = false where user_id = (select b from t_ids);
set local role authenticated;

-- ---- 1c: sinif üzvü və müəllim adını silə bilmir
select set_config('request.jwt.claims', json_build_object('sub', (select t from t_ids), 'role', 'authenticated')::text, true);
do $$
declare r jsonb;
begin
  perform lisany_me();
  perform lisany_update_profile('hard_t', false, true);
  perform lisany_set_keys('parol12345', '{"v":1}', repeat('T', 43) || '=', 'AQ==');
  r := lisany_class_create('Sinif');
  insert into t_class values ((r->'class'->>'id')::uuid, r->'class'->>'code');
end $$;

select set_config('request.jwt.claims', json_build_object('sub', (select s from t_ids), 'role', 'authenticated')::text, true);
do $$
declare r jsonb;
begin
  perform lisany_me();
  perform lisany_update_profile('hard_s', false, true);
  r := lisany_class_join((select code from t_class), 'NUSXE');
  assert (r->>'ok')::boolean, r::text;
  r := lisany_update_profile(null, false, true);
  assert r->>'error' = 'in_class', r::text;
  r := lisany_update_profile('  ', false, true);                -- boş ad da silmədir
  assert r->>'error' = 'in_class', r::text;
  r := lisany_update_profile('hard_s2', false, true);           -- adı dəyişmək olar
  assert r->'account'->>'username' = 'hard_s2', r::text;
end $$;

select set_config('request.jwt.claims', json_build_object('sub', (select t from t_ids), 'role', 'authenticated')::text, true);
do $$
declare r jsonb;
begin
  r := lisany_update_profile(null, false, true);
  assert r->>'error' = 'in_class', 'müəllim: ' || r::text;
  r := lisany_teacher_classes();
  assert r->'classes'->0->'students'->0->>'username' = 'hard_s2', r::text;
end $$;

select set_config('request.jwt.claims', json_build_object('sub', (select s from t_ids), 'role', 'authenticated')::text, true);
do $$
declare r jsonb;
begin
  perform lisany_class_leave((select id from t_class));
  r := lisany_update_profile(null, false, true);                -- sinifdən çıxandan sonra olar
  assert r->'account'->>'username' is null and not r ? 'error', r::text;
  raise notice 'lisany_hardening: HAMISI KEÇDİ';
end $$;
