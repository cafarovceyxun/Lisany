-- Sinif lövhəsi (20261209120000_lisany_class_board.sql) yoxlaması. Tranzaksiya içində, sonda ROLLBACK:
--   cd backend/supabase && (echo 'begin;'; cat migrations/20261209120000_lisany_class_board.sql \
--     tests/lisany_class_board_test.sql; echo 'rollback;') | ssh ... 'sudo docker exec -i lisany-db psql ...'
-- (miqrasiya tətbiq olunubsa yalnız test faylı). T = müəllim, A = razı şagird, B = razı olmayan, X = kənar.

create temp table t_ids as
  select gen_random_uuid() as t, gen_random_uuid() as a, gen_random_uuid() as b, gen_random_uuid() as x;
grant select on t_ids to authenticated;
create temp table t_class (id uuid, code text);
grant select, insert on t_class to authenticated;

insert into auth.users (instance_id, id, aud, role, email, encrypted_password, email_confirmed_at, created_at, updated_at)
select '00000000-0000-0000-0000-000000000000', id, 'authenticated', 'authenticated', mail,
       extensions.crypt('parol12345', extensions.gen_salt('bf', 4)), now(), now(), now()
from (select t as id, lisany_recovery_email('TTTT-TTTT-TTTT-TTTT-TTTT-TTTT') as mail from t_ids
      union all select a, lisany_recovery_email('AAAA-AAAA-AAAA-AAAA-AAAA-AAAA') from t_ids
      union all select b, lisany_recovery_email('BBBB-BBBB-BBBB-BBBB-BBBB-BBBB') from t_ids
      union all select x, lisany_recovery_email('XXXX-XXXX-XXXX-XXXX-XXXX-XXXX') from t_ids) x;

set local role authenticated;

-- ---- T: sinif yaradır (lövhə default bağlı)
select set_config('request.jwt.claims', json_build_object('sub', (select t from t_ids), 'role', 'authenticated')::text, true);
do $$
declare r jsonb;
begin
  perform lisany_me();
  perform lisany_update_profile('muellim_t', false, true);
  perform lisany_set_keys('parol12345', '{"v":1}', repeat('T', 43) || '=', 'AQ==');
  r := lisany_class_create('7-A');
  assert r->'class'->>'board' = 'false', r::text;
  insert into t_class values ((r->'class'->>'id')::uuid, r->'class'->>'code');
end $$;

-- ---- A və B qoşulur. A bu gün oxuyub (xp 120), B dünən (xp 40).
select set_config('request.jwt.claims', json_build_object('sub', (select a from t_ids), 'role', 'authenticated')::text, true);
do $$
declare r jsonb;
begin
  perform lisany_me();
  perform lisany_update_profile('sagird_a', false, true);   -- ümumi paylaşma BAĞLI
  perform lisany_set_keys('parol12345', '{"v":1}', repeat('A', 43) || '=', 'AQ==');
  perform lisany_save_progress('A', jsonb_build_object('lessonsDone', 6, 'crowns', 0, 'xp', 120,
    'streak', 3, 'lastStudyDay', to_char((now() at time zone 'Asia/Baku')::date, 'YYYY-MM-DD')), 0);
  r := lisany_class_join((select code from t_class), 'NUSXE-A');
  assert (r->>'ok')::boolean, r::text;
  r := lisany_my_classes();
  assert r->'classes'->0->>'board' = 'false' and r->'classes'->0->>'show_name' = 'false', r::text;
  r := lisany_class_board((select id from t_class));
  assert r->>'error' = 'board_off', r::text;                -- müəllim açmayıb
end $$;

select set_config('request.jwt.claims', json_build_object('sub', (select b from t_ids), 'role', 'authenticated')::text, true);
do $$
declare r jsonb;
begin
  perform lisany_me();
  perform lisany_update_profile('sagird_b', false, true);
  perform lisany_set_keys('parol12345', '{"v":1}', repeat('B', 43) || '=', 'AQ==');
  perform lisany_save_progress('B', jsonb_build_object('lessonsDone', 2, 'crowns', 0, 'xp', 40,
    'streak', 1, 'lastStudyDay', to_char((now() at time zone 'Asia/Baku')::date - 1, 'YYYY-MM-DD')), 0);
  r := lisany_class_join((select code from t_class), 'NUSXE-B');
  assert (r->>'ok')::boolean, r::text;
end $$;

-- ---- T: lövhəni açır; yalnız müəllim aça bilər
select set_config('request.jwt.claims', json_build_object('sub', (select a from t_ids), 'role', 'authenticated')::text, true);
do $$
declare r jsonb;
begin
  r := lisany_class_set_board((select id from t_class), true);
  assert r->>'error' = 'not_found', r::text;
end $$;
select set_config('request.jwt.claims', json_build_object('sub', (select t from t_ids), 'role', 'authenticated')::text, true);
do $$
declare r jsonb;
begin
  r := lisany_class_set_board((select id from t_class), true);
  assert r->'class'->>'board' = 'true', r::text;
  -- heç kim razılıq verməyib: müəllimin lövhəsində də adlı siyahı boşdur, ümumi rəqəmlər var
  r := lisany_class_board((select id from t_class));
  assert (r->>'is_teacher')::boolean and (r->>'total')::int = 2 and (r->>'today')::int = 1
         and (r->>'week')::int = 2 and (r->>'xp')::int = 160 and (r->>'avg_lessons')::numeric = 4
         and (r->>'shown')::int = 0 and r->'students' = '[]', r::text;
end $$;

-- ---- A: razılıq verməyib → yalnız ümumi rəqəmlər; razılıq verir → siyahıda yalnız özü
select set_config('request.jwt.claims', json_build_object('sub', (select a from t_ids), 'role', 'authenticated')::text, true);
do $$
declare r jsonb;
begin
  r := lisany_class_board((select id from t_class));
  assert (r->>'total')::int = 2 and r->'students' = '[]' and not (r->>'show_name')::boolean
         and r->>'teacher' = 'muellim_t' and not (r ? 'payload'), r::text;
  r := lisany_class_show_me((select id from t_class), true);
  assert (r->>'ok')::boolean, r::text;
  -- razılıq verdi, amma siyahı «Sıralamaya bax» deməyincə gəlmir
  r := lisany_class_board((select id from t_class));
  assert (r->>'names_hidden')::boolean and r->'students' = '[]' and (r->>'shown')::int = 1, r::text;
  r := lisany_class_board((select id from t_class), true);
  -- siyahıda yalnız özüdür → baxış sayılmır, kilid yoxdur
  assert r->'locked_until' = 'null' and not (r->>'names_hidden')::boolean, r::text;
  assert (r->>'shown')::int = 1 and jsonb_array_length(r->'students') = 1
         and r->'students'->0->>'username' = 'sagird_a' and (r->'students'->0->>'me')::boolean
         and (r->'students'->0->>'today')::boolean and (r->'students'->0->>'xp')::int = 120, r::text;
  -- şifrəli nüsxə və açarlar lövhəyə düşmür
  assert r::text not like '%NUSXE%' and not (r->'students'->0 ? 'payload'), r::text;
end $$;

-- ---- B: razılıq verməyib → A-nı GÖRMÜR (qarşılıqlı), amma sayda var
select set_config('request.jwt.claims', json_build_object('sub', (select b from t_ids), 'role', 'authenticated')::text, true);
do $$
declare r jsonb;
begin
  r := lisany_class_board((select id from t_class));
  assert (r->>'shown')::int = 1 and r->'students' = '[]', r::text;
  -- səhvən açdı, baxmadı → dərhal bağlaya bilir
  perform lisany_class_show_me((select id from t_class), true);
  r := lisany_class_board((select id from t_class));
  assert (r->>'names_hidden')::boolean and r->'students' = '[]', r::text;
  r := lisany_class_show_me((select id from t_class), false);
  assert (r->>'ok')::boolean, r::text;
  -- yenidən açır və baxır → 1 gün bağlaya bilmir
  perform lisany_class_show_me((select id from t_class), true);
  r := lisany_class_board((select id from t_class), true);
  assert (r->>'locked_until')::timestamptz between now() + interval '23 hours' and now() + interval '25 hours', r::text;
  assert jsonb_array_length(r->'students') = 2
         and r->'students'->0->>'username' = 'sagird_a'          -- XP-yə görə sıra
         and not (r->'students'->0->>'me')::boolean
         and (r->'students'->1->>'me')::boolean and not (r->'students'->1->>'today')::boolean, r::text;
  -- təkrar «aç» baxış qeydini sıfırlamır
  perform lisany_class_show_me((select id from t_class), true);
  r := lisany_class_show_me((select id from t_class), false);
  assert r->>'error' = 'share_locked' and r->>'locked_until' is not null, r::text;
  -- baxıbsa siyahı sonrakı açılışda özü gəlir
  r := lisany_class_board((select id from t_class));
  assert jsonb_array_length(r->'students') = 2 and not (r->>'names_hidden')::boolean, r::text;
end $$;
-- bir gün keçdi
reset role;
update lisany_class_members set peeked_at = now() - interval '25 hours'
where student_id = (select b from t_ids);
set local role authenticated;
do $$
declare r jsonb;
begin
  r := lisany_class_board((select id from t_class));
  assert r->'locked_until' = 'null', r::text;
  -- razılığı geri götürür → yenə heç kimi görmür, A-nın siyahısından da çıxır
  r := lisany_class_show_me((select id from t_class), false);
  assert (r->>'ok')::boolean, r::text;
  r := lisany_class_board((select id from t_class));
  assert r->'students' = '[]' and (r->>'shown')::int = 1, r::text;
end $$;
reset role;
do $$ begin
  assert (select peeked_at is null and not show_name from lisany_class_members
          where student_id = (select b from t_ids)), 'bağlananda baxış qeydi silinmədi';
end $$;
set local role authenticated;

-- ---- X: üzv deyil → heç nə
select set_config('request.jwt.claims', json_build_object('sub', (select x from t_ids), 'role', 'authenticated')::text, true);
do $$
declare r jsonb;
begin
  perform lisany_me();
  r := lisany_class_board((select id from t_class));
  assert r->>'error' = 'not_found', r::text;
  r := lisany_class_show_me((select id from t_class), true);
  assert r->>'error' = 'not_found', r::text;
end $$;

-- ---- T: müəllim kimin razı olduğunu görür; lövhəni bağlayır → şagird heç nə görmür
select set_config('request.jwt.claims', json_build_object('sub', (select t from t_ids), 'role', 'authenticated')::text, true);
do $$
declare r jsonb;
begin
  r := lisany_teacher_classes();
  assert (select bool_or((s->>'show_name')::boolean) from jsonb_array_elements(r->'classes'->0->'students') s)
         and r->'classes'->0->>'board' = 'true', r::text;
  r := lisany_class_board((select id from t_class));
  assert jsonb_array_length(r->'students') = 1, r::text;
  perform lisany_class_set_board((select id from t_class), false);
end $$;
select set_config('request.jwt.claims', json_build_object('sub', (select a from t_ids), 'role', 'authenticated')::text, true);
do $$
declare r jsonb;
begin
  r := lisany_class_board((select id from t_class));
  assert r->>'error' = 'board_off', r::text;
  -- ayrılıb yenidən qoşulanda razılıq sıfırlanır
  perform lisany_class_leave((select id from t_class));
  perform lisany_class_join((select code from t_class), 'NUSXE-A2');
  r := lisany_my_classes();
  assert r->'classes'->0->>'show_name' = 'false', r::text;
end $$;

-- ---- anon çağıra bilməz
reset role;
set local role anon;
select set_config('request.jwt.claims', '{"role":"anon"}', true);
do $$
declare ok boolean;
begin
  begin
    perform lisany_class_board(gen_random_uuid());
    ok := true;
  exception when insufficient_privilege then ok := false;
  end;
  assert not ok, 'anon lisany_class_board-u çağırdı';
  raise notice 'lisany_class_board: HAMISI KEÇDİ';
end $$;
