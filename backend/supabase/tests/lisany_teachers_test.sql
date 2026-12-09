-- Müəllim modu (20261208190000_lisany_teachers.sql, uçdan-uca şifrə ilə) yoxlaması.
-- Tranzaksiya içində, sonda ROLLBACK. Miqrasiyalar hələ tətbiq olunmayıbsa eyni tranzaksiyada işlət:
--   cd backend/supabase && (echo 'begin;'; cat migrations/20261208185000_lisany_e2e.sql \
--     migrations/20261208190000_lisany_teachers.sql tests/lisany_teachers_test.sql; echo 'rollback;') \
--     | ssh lisany 'sudo docker exec -i lisany-db psql -U supabase_admin -d postgres -v ON_ERROR_STOP=1 -q'
-- (tətbiq olunubsa yalnız test faylı). T = müəllim, S = şagird, X = başqa müəllim/kənar.

create temp table t_ids as select gen_random_uuid() as t, gen_random_uuid() as s, gen_random_uuid() as x;
grant select on t_ids to authenticated;
create temp table t_class (id uuid, code text);
grant select, insert on t_class to authenticated;

insert into auth.users (instance_id, id, aud, role, email, encrypted_password, email_confirmed_at, created_at, updated_at)
select '00000000-0000-0000-0000-000000000000', id, 'authenticated', 'authenticated', mail,
       extensions.crypt('parol12345', extensions.gen_salt('bf', 4)), now(), now(), now()
from (select t as id, lisany_recovery_email('TTTT-TTTT-TTTT-TTTT-TTTT-TTTT') as mail from t_ids
      union all select s, lisany_recovery_email('SSSS-SSSS-SSSS-SSSS-SSSS-SSSS') from t_ids
      union all select x, lisany_recovery_email('XXXX-XXXX-XXXX-XXXX-XXXX-XXXX') from t_ids) x;

set local role authenticated;

-- ---- T: sinif yaradır
select set_config('request.jwt.claims', json_build_object('sub', (select t from t_ids), 'role', 'authenticated')::text, true);
do $$
declare r jsonb;
begin
  perform lisany_me();
  r := lisany_class_create('7-A');
  assert r->>'error' = 'need_username', r::text;
  perform lisany_update_profile('muellim_t', false, true);
  r := lisany_class_create('7-A');
  assert r->>'error' = 'no_keys', r::text;                 -- şagirdlər onun açarı ilə şifrələyir
  perform lisany_set_keys('parol12345', '{"v":1}', repeat('T', 43) || '=', 'AQ==');
  r := lisany_class_create('   ');
  assert r->>'error' = 'bad_name', r::text;
  r := lisany_class_create('  7-A   sinfi ');
  assert r->'class'->>'name' = '7-A sinfi' and r->'class'->>'code' ~ '^[0-9A-Z]{4}-[0-9A-Z]{4}$'
         and r->'class'->'students' = '[]', r::text;
  insert into t_class values ((r->'class'->>'id')::uuid, r->'class'->>'code');
  r := lisany_class_preview(lower((select code from t_class)));
  assert (r->>'self')::boolean, r::text;
  r := lisany_class_join((select code from t_class), 'X');
  assert r->>'error' = 'self', r::text;
end $$;

-- ---- S: kodla qoşulur (razılıq)
select set_config('request.jwt.claims', json_build_object('sub', (select s from t_ids), 'role', 'authenticated')::text, true);
do $$
declare r jsonb; ok boolean;
begin
  perform lisany_me();
  perform lisany_set_keys('parol12345', '{"v":1}', repeat('S', 43) || '=', 'AQ==');
  perform lisany_save_progress('SAGIRD-SIFRELI', jsonb_build_object(
    'lessonsDone', 1, 'crowns', 0, 'xp', 50, 'streak', 1,
    'lastStudyDay', to_char(current_date, 'YYYY-MM-DD'), 'lessonLevels', '{"1":2}'::jsonb), 0);
  r := lisany_class_preview('YANLIS-KOD');
  assert r->>'error' = 'not_found', r::text;
  r := lisany_class_preview((select replace(code, '-', ' ') from t_class));   -- boşluq/defis fərq etmir
  assert r->>'teacher' = 'muellim_t' and r->>'name' = '7-A sinfi' and not (r->>'joined')::boolean
         and r->>'teacher_key' = repeat('T', 43) || '=', r::text;
  r := lisany_class_join((select code from t_class), 'NUSXE-1');
  assert r->>'error' = 'need_username', r::text;                 -- müəllim şagirdi adla görür
  perform lisany_update_profile('sagird_s', false, true);         -- paylaşma BAĞLI qalır
  r := lisany_class_join((select code from t_class), null);
  assert r->>'error' = 'bad_payload', r::text;
  r := lisany_class_join((select code from t_class), 'NUSXE-1');
  assert (r->>'ok')::boolean, r::text;
  r := lisany_class_join((select code from t_class), 'NUSXE-2');  -- təkrar qoşulma nüsxəni yeniləyir
  assert (r->>'ok')::boolean, r::text;
  r := lisany_my_classes();
  assert jsonb_array_length(r->'classes') = 1 and r->'classes'->0->>'teacher' = 'muellim_t'
         and r->'classes'->0->>'teacher_key' = repeat('T', 43) || '=', r::text;
  r := lisany_class_push((select id from t_class), 'NUSXE-3');
  assert (r->>'ok')::boolean, r::text;
  r := lisany_class_push(gen_random_uuid(), 'NUSXE-3');           -- qoşulmadığı sinif
  assert r->>'error' = 'not_found', r::text;
  -- şagird müəllim funksiyası ilə özünə/başqasına baxa bilməz
  r := lisany_teacher_student((select id from t_class), 'sagird_s');
  assert r->>'error' = 'not_found', r::text;
  -- cədvəllər birbaşa bağlıdır
  begin
    perform 1 from lisany_class_members;
    ok := true;
  exception when insufficient_privilege then ok := false;
  end;
  assert not ok, 'lisany_class_members birbaşa oxundu';
  begin
    perform lisany_class_json(c) from (select null::lisany_classes as c) z;
    ok := true;
  exception when insufficient_privilege then ok := false;
  end;
  assert not ok, 'köməkçi funksiya RPC kimi çağırıldı';
end $$;

-- ---- X: başqa müəllim T-nin sinfini görə bilməz
select set_config('request.jwt.claims', json_build_object('sub', (select x from t_ids), 'role', 'authenticated')::text, true);
do $$
declare r jsonb;
begin
  perform lisany_me();
  perform lisany_update_profile('kenar_x', false, true);
  r := lisany_teacher_student((select id from t_class), 'sagird_s');
  assert r->>'error' = 'not_found', r::text;
  r := lisany_class_remove((select id from t_class), 'sagird_s');
  assert r->>'error' = 'not_found', r::text;
  r := lisany_class_delete((select id from t_class));
  assert r->>'error' = 'not_found', r::text;
  r := lisany_class_new_code((select id from t_class));
  assert r->>'error' = 'not_found', r::text;
  r := lisany_teacher_classes();
  assert r->'classes' = '[]', r::text;
  -- X sinfə qoşulmayıb: T onu görmür (aşağıda yoxlanır)
end $$;

-- ---- T: şagirdi görür
select set_config('request.jwt.claims', json_build_object('sub', (select t from t_ids), 'role', 'authenticated')::text, true);
do $$
declare r jsonb; st jsonb;
begin
  r := lisany_teacher_classes();
  assert jsonb_array_length(r->'classes') = 1, r::text;
  st := r->'classes'->0->'students';
  assert jsonb_array_length(st) = 1 and st->0->>'username' = 'sagird_s'
         and st->0->>'payload' = 'NUSXE-3' and (st->0->>'lessons_done')::int = 1, r::text;
  r := lisany_teacher_student((select id from t_class), 'SAGIRD_S');
  assert r->>'payload' = 'NUSXE-3' and r->>'payload_at' is not null, r::text;
  -- şagirdin öz şifrəli irəliləyişi və açarları müəllimə getmir
  assert not (r ? 'progress') and not (r ? 'progress_enc') and not (r ? 'key_wrap')
         and not (r ? 'private_enc') and not (r ? 'recovery_code'), 'artıq sahə göstərildi';
  r := lisany_teacher_student((select id from t_class), 'kenar_x');   -- qoşulmayıb
  assert r->>'error' = 'not_found', r::text;
  r := lisany_class_rename((select id from t_class), 'Ərəb dili 7-A');
  assert r->'class'->>'name' = 'Ərəb dili 7-A', r::text;
  r := lisany_class_new_code((select id from t_class));
  assert r->'class'->>'code' <> (select code from t_class)
         and jsonb_array_length(r->'class'->'students') = 1, r::text;   -- şagirdlər qalır
end $$;

-- ---- S: köhnə kod ölüb; razılığı geri götürür
select set_config('request.jwt.claims', json_build_object('sub', (select s from t_ids), 'role', 'authenticated')::text, true);
do $$
declare r jsonb;
begin
  r := lisany_class_preview((select code from t_class));
  assert r->>'error' = 'not_found', r::text;
  r := lisany_class_leave((select id from t_class));
  assert (r->>'ok')::boolean, r::text;
  r := lisany_my_classes();
  assert r->'classes' = '[]', r::text;
end $$;

select set_config('request.jwt.claims', json_build_object('sub', (select t from t_ids), 'role', 'authenticated')::text, true);
do $$
declare r jsonb;
begin
  r := lisany_teacher_student((select id from t_class), 'sagird_s');   -- ayrılandan sonra görünmür
  assert r->>'error' = 'not_found', r::text;
  assert lisany_teacher_classes()->'classes'->0->'students' = '[]', 'şagird siyahıda qaldı';
  r := lisany_class_delete((select id from t_class));
  assert (r->>'ok')::boolean, r::text;
end $$;

-- ---- anon heç nə çağıra bilməz
reset role;
set local role anon;
select set_config('request.jwt.claims', '{"role":"anon"}', true);
do $$
declare ok boolean;
begin
  begin
    perform lisany_class_preview('ABCD-EFGH');
    ok := true;
  exception when insufficient_privilege then ok := false;
  end;
  assert not ok, 'anon lisany_class_preview-i çağırdı';
  raise notice 'lisany_teachers: HAMISI KEÇDİ';
end $$;
