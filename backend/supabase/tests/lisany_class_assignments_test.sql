-- Dərs tapşırığı (20261211120000_lisany_class_assignments.sql) yoxlaması. Tranzaksiya içində, sonda ROLLBACK:
--   cd backend/supabase && (echo 'begin;'; cat migrations/20261211120000_lisany_class_assignments.sql \
--     tests/lisany_class_assignments_test.sql; echo 'rollback;') | ssh ... 'sudo docker exec -i lisany-db psql ...'
-- (miqrasiya tətbiq olunubsa yalnız test faylı). T = müəllim, A = şagird, X = kənar.

create temp table t_ids as
  select gen_random_uuid() as t, gen_random_uuid() as a, gen_random_uuid() as x;
grant select on t_ids to authenticated;
create temp table t_class (id uuid, code text);
grant select, insert on t_class to authenticated;

insert into auth.users (instance_id, id, aud, role, email, encrypted_password, email_confirmed_at, created_at, updated_at)
select '00000000-0000-0000-0000-000000000000', id, 'authenticated', 'authenticated', mail,
       extensions.crypt('parol12345', extensions.gen_salt('bf', 4)), now(), now(), now()
from (select t as id, lisany_recovery_email('TTTT-TTTT-TTTT-TTTT-TTTT-TTTT') as mail from t_ids
      union all select a, lisany_recovery_email('AAAA-AAAA-AAAA-AAAA-AAAA-AAAA') from t_ids
      union all select x, lisany_recovery_email('XXXX-XXXX-XXXX-XXXX-XXXX-XXXX') from t_ids) x;

set local role authenticated;

-- ---- T: sinif yaradır, tapşırıq siyahısı boşdur
select set_config('request.jwt.claims', json_build_object('sub', (select t from t_ids), 'role', 'authenticated')::text, true);
do $$
declare r jsonb;
begin
  perform lisany_me();
  perform lisany_update_profile('muellim_t', false, true);
  perform lisany_set_keys('parol12345', '{"v":1}', repeat('T', 43) || '=', 'AQ==');
  r := lisany_class_create('7-A');
  assert r->'class'->'assignments' = '[]'::jsonb, r::text;
  insert into t_class values ((r->'class'->>'id')::uuid, r->'class'->>'code');
end $$;

-- ---- A qoşulur
select set_config('request.jwt.claims', json_build_object('sub', (select a from t_ids), 'role', 'authenticated')::text, true);
do $$
declare r jsonb;
begin
  perform lisany_me();
  perform lisany_update_profile('sagird_a', false, true);
  perform lisany_set_keys('parol12345', '{"v":1}', repeat('A', 43) || '=', 'AQ==');
  r := lisany_class_join((select code from t_class), 'NUSXE-A');
  assert (r->>'ok')::boolean, r::text;
  r := lisany_my_classes();
  assert r->'classes'->0->'assignments' = '[]'::jsonb, r::text;
  -- şagird tapşırıq verə / silə bilməz
  r := lisany_class_assign((select id from t_class), 5, 1, null);
  assert r->>'error' = 'not_found', r::text;
  r := lisany_class_unassign((select id from t_class), 5);
  assert r->>'error' = 'not_found', r::text;
end $$;

-- ---- T: tapşırıq verir, yoxlamalar
select set_config('request.jwt.claims', json_build_object('sub', (select t from t_ids), 'role', 'authenticated')::text, true);
do $$
declare
  r jsonb;
  c uuid := (select id from t_class);
  d date := (now() at time zone 'Asia/Baku')::date;
begin
  r := lisany_class_assign(c, 12, 3, d + 7);
  assert jsonb_array_length(r->'class'->'assignments') = 1, r::text;
  assert r->'class'->'assignments'->0->>'lesson' = '12'
     and r->'class'->'assignments'->0->>'level' = '3'
     and r->'class'->'assignments'->0->>'due' = to_char(d + 7, 'YYYY-MM-DD'), r::text;
  -- tarixsiz tapşırıq; level null → 1
  r := lisany_class_assign(c, 4, null, null);
  assert r->'class'->'assignments'->1->>'lesson' = '4'
     and r->'class'->'assignments'->1->>'level' = '1'
     and r->'class'->'assignments'->1->'due' = 'null'::jsonb, r::text;  -- tarixi olan əvvəldir
  -- eyni dərs yenidən: yenilənir, ikinci sətir yaranmır
  r := lisany_class_assign(c, 12, 5, d);
  assert jsonb_array_length(r->'class'->'assignments') = 2, r::text;
  assert r->'class'->'assignments'->0->>'level' = '5'
     and r->'class'->'assignments'->0->>'due' = to_char(d, 'YYYY-MM-DD'), r::text;
  -- səhv dəyərlər
  assert lisany_class_assign(c, 0, 1, null)->>'error' = 'bad_lesson';
  assert lisany_class_assign(c, null, 1, null)->>'error' = 'bad_lesson';
  assert lisany_class_assign(c, 7, 6, null)->>'error' = 'bad_level';
  assert lisany_class_assign(c, 7, 0, null)->>'error' = 'bad_level';
  assert lisany_class_assign(c, 7, 1, d - 1)->>'error' = 'bad_due';
  assert lisany_class_assign(c, 7, 1, d + 400)->>'error' = 'bad_due';
  -- hədd: 30 tapşırıq; mövcud dərsi yeniləmək həddə də mümkündür
  for i in 100..127 loop
    perform lisany_class_assign(c, i, 1, null);
  end loop;
  assert lisany_class_assign(c, 200, 1, null)->>'error' = 'limit';
  assert lisany_class_assign(c, 12, 5, d)->'class' is not null;
  for i in 100..127 loop
    perform lisany_class_unassign(c, i);
  end loop;
  r := lisany_teacher_classes();
  assert jsonb_array_length(r->'classes'->0->'assignments') = 2, r::text;
end $$;

-- ---- A görür; X (kənar) görmür və dəyişə bilmir
select set_config('request.jwt.claims', json_build_object('sub', (select a from t_ids), 'role', 'authenticated')::text, true);
do $$
declare r jsonb;
begin
  r := lisany_my_classes();
  assert jsonb_array_length(r->'classes'->0->'assignments') = 2, r::text;
  assert r->'classes'->0->'assignments'->1->>'lesson' = '4', r::text;
end $$;

select set_config('request.jwt.claims', json_build_object('sub', (select x from t_ids), 'role', 'authenticated')::text, true);
do $$
declare r jsonb;
begin
  perform lisany_me();
  r := lisany_my_classes();
  assert r->'classes' = '[]'::jsonb, r::text;
  assert lisany_class_assign((select id from t_class), 9, 1, null)->>'error' = 'not_found';
  assert lisany_class_unassign((select id from t_class), 4)->>'error' = 'not_found';
end $$;

-- ---- cədvələ birbaşa giriş yoxdur; T silir; sinif silinəndə tapşırıqlar da gedir
do $$
declare ok boolean;
begin
  begin
    perform 1 from lisany_class_assignments;
    ok := true;
  exception when insufficient_privilege then ok := false;
  end;
  assert not ok, 'authenticated tapşırıq cədvəlini birbaşa oxudu';
end $$;

select set_config('request.jwt.claims', json_build_object('sub', (select t from t_ids), 'role', 'authenticated')::text, true);
do $$
declare r jsonb;
begin
  r := lisany_class_unassign((select id from t_class), 4);
  assert jsonb_array_length(r->'class'->'assignments') = 1, r::text;
  assert (lisany_class_delete((select id from t_class))->>'ok')::boolean;
end $$;
reset role;
do $$
begin
  assert not exists (select 1 from lisany_class_assignments where class_id = (select id from t_class)),
    'sinif silindi, tapşırıq qaldı';
end $$;

-- ---- anon çağıra bilməz
set local role anon;
select set_config('request.jwt.claims', '{"role":"anon"}', true);
do $$
declare ok boolean;
begin
  begin
    perform lisany_class_assign(gen_random_uuid(), 1, 1, null);
    ok := true;
  exception when insufficient_privilege then ok := false;
  end;
  assert not ok, 'anon lisany_class_assign-i çağırdı';
  raise notice 'lisany_class_assignments: HAMISI KEÇDİ';
end $$;
