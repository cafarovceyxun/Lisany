-- Lisany müəllim modu (2026-12-08): sinif + sinif kodu + şagird razılığı.
--
-- Axın:
--   Müəllim (adı olan istənilən hesab) sinif yaradır → 8 simvolluq kod alır (ABCD-EFGH) və şagirdlərə verir.
--   Şagird kodu yazır → app sinfin adını və müəllimi göstərir (lisany_class_preview), müəllimin nə
--   görəcəyini sadalayır → şagird razılıq verib qoşulur (lisany_class_join). RAZILIQ = ÜZVLÜK:
--   sətri yalnız şagird özü yaradır; ayrılanda (lisany_class_leave) sətir silinir və müəllim dərhal
--   heç nə görmür. Müəllim şagirdi sinifdən çıxara bilər, amma əlavə edə bilməz.
--   Müəllim yalnız öz sinfindəki şagirdi görür: açıq xülasə (reytinq rəqəmləri) + `payload`.
--   UÇDAN-UCA ŞİFRƏ (20261208185000_lisany_e2e.sql): payload-u şagirdin app-ı müəllimin açıq açarı
--   (X25519) ilə şifrələyir — dərs səviyyələri, gündəlik fəaliyyət, səhv etdiyi suallar/sözlər.
--   Server onu oxuya bilmir, yalnız ötürür. Şagird hər sinxrondan sonra yeniləyir (lisany_class_push).
--   Bərpa kodu, parol, giriş açarları, dostlar heç vaxt göstərilmir.
--
-- Cədvəllərə birbaşa giriş yoxdur (RLS açıq, heç bir policy/grant yoxdur) — hər şey security definer RPC-lərlə.

create table public.lisany_classes (
  id uuid primary key default gen_random_uuid(),
  teacher_id uuid not null references public.lisany_accounts(user_id) on delete cascade,
  name text not null check (length(name) between 1 and 40),
  code text not null unique check (code ~ '^[0-9A-HJKMNP-TV-Z]{8}$'),
  created_at timestamptz not null default now()
);
create index lisany_classes_teacher on public.lisany_classes (teacher_id);

create table public.lisany_class_members (
  class_id uuid not null references public.lisany_classes(id) on delete cascade,
  student_id uuid not null references public.lisany_accounts(user_id) on delete cascade,
  joined_at timestamptz not null default now(),
  payload text check (payload is null or length(payload) <= 200000),  -- müəllimin açarı ilə şifrəli
  payload_at timestamptz,
  primary key (class_id, student_id)
);
create index lisany_class_members_student on public.lisany_class_members (student_id);

alter table public.lisany_classes enable row level security;
alter table public.lisany_class_members enable row level security;
revoke all on public.lisany_classes, public.lisany_class_members from public, anon, authenticated;

-- ---------------------------------------------------------------- köməkçilər

-- Müəllimə görünən şagird sətri: açıq xülasə + şifrəli payload (yalnız müəllimin app-ı açır).
create function public.lisany_student_row(a public.lisany_accounts, m public.lisany_class_members) returns jsonb
language sql stable set search_path = public, pg_temp as $$
  select lisany_summary(a) || jsonb_build_object(
    'joined_at', m.joined_at,
    'payload', m.payload,
    'payload_at', m.payload_at)
$$;

create function public.lisany_class_json(c public.lisany_classes) returns jsonb
language sql stable security definer set search_path = public, pg_temp as $$
  select jsonb_build_object(
    'id', c.id,
    'name', c.name,
    'code', lisany_format_code(c.code),
    'created_at', c.created_at,
    'students', coalesce((
      select jsonb_agg(lisany_student_row(a, m) order by a.username)
      from lisany_class_members m join lisany_accounts a on a.user_id = m.student_id
      where m.class_id = c.id and a.username is not null), '[]'::jsonb))  -- adını silən şagird görünmür
$$;

create function public.lisany_clean_class_name(p text) returns text
language sql immutable set search_path = public, pg_temp as $$
  select nullif(left(regexp_replace(trim(coalesce(p, '')), '\s+', ' ', 'g'), 40), '')
$$;

-- Müəllimin öz sinfi (başqasınınkı → null).
create function public.lisany_my_class(p_class uuid) returns public.lisany_classes
language sql stable security definer set search_path = public, pg_temp as $$
  select c from lisany_classes c where c.id = p_class and c.teacher_id = auth.uid()
$$;

-- ---------------------------------------------------------------- RPC: müəllim

create function public.lisany_teacher_classes() returns jsonb
language plpgsql volatile security definer set search_path = public, pg_temp as $$
declare me lisany_accounts := lisany_my_account();
begin
  if me.user_id is null then return jsonb_build_object('error', 'no_account'); end if;
  return jsonb_build_object('classes', coalesce((
    select jsonb_agg(lisany_class_json(c) order by c.created_at)
    from lisany_classes c where c.teacher_id = me.user_id), '[]'::jsonb));
end $$;

create function public.lisany_class_create(p_name text) returns jsonb
language plpgsql volatile security definer set search_path = public, pg_temp as $$
declare
  me lisany_accounts := lisany_my_account();
  n text := lisany_clean_class_name(p_name);
  c lisany_classes;
begin
  if me.user_id is null then return jsonb_build_object('error', 'no_account'); end if;
  -- Şagird razılıq verəndə müəllimi adı ilə görməlidir.
  if me.username is null then return jsonb_build_object('error', 'need_username'); end if;
  -- Şagirdlər nüsxəni müəllimin açıq açarı ilə şifrələyir.
  if me.public_key is null then return jsonb_build_object('error', 'no_keys'); end if;
  if n is null then return jsonb_build_object('error', 'bad_name'); end if;
  if (select count(*) from lisany_classes where teacher_id = me.user_id) >= 20 then
    return jsonb_build_object('error', 'limit');
  end if;
  if not lisany_rate_hit('class:' || me.user_id, 30, interval '1 day') then
    return jsonb_build_object('error', 'rate_limited');
  end if;
  for i in 1..5 loop
    begin
      insert into lisany_classes (teacher_id, name, code) values (me.user_id, n, lisany_random_code(8))
      returning * into c;
      exit;
    exception when unique_violation then null;
    end;
  end loop;
  if c.id is null then return jsonb_build_object('error', 'server'); end if;
  return jsonb_build_object('class', lisany_class_json(c));
end $$;

create function public.lisany_class_rename(p_class uuid, p_name text) returns jsonb
language plpgsql volatile security definer set search_path = public, pg_temp as $$
declare
  c lisany_classes := lisany_my_class(p_class);
  n text := lisany_clean_class_name(p_name);
begin
  if c.id is null then return jsonb_build_object('error', 'not_found'); end if;
  if n is null then return jsonb_build_object('error', 'bad_name'); end if;
  update lisany_classes set name = n where id = c.id returning * into c;
  return jsonb_build_object('class', lisany_class_json(c));
end $$;

-- Kod sızıbsa: yenisi, köhnə kod dərhal işləməz olur. Qoşulmuş şagirdlər qalır.
create function public.lisany_class_new_code(p_class uuid) returns jsonb
language plpgsql volatile security definer set search_path = public, pg_temp as $$
declare c lisany_classes := lisany_my_class(p_class);
begin
  if c.id is null then return jsonb_build_object('error', 'not_found'); end if;
  if not lisany_rate_hit('class:' || auth.uid(), 30, interval '1 day') then
    return jsonb_build_object('error', 'rate_limited');
  end if;
  for i in 1..5 loop
    begin
      update lisany_classes set code = lisany_random_code(8) where id = c.id returning * into c;
      return jsonb_build_object('class', lisany_class_json(c));
    exception when unique_violation then null;
    end;
  end loop;
  return jsonb_build_object('error', 'server');
end $$;

create function public.lisany_class_delete(p_class uuid) returns jsonb
language plpgsql volatile security definer set search_path = public, pg_temp as $$
declare c lisany_classes := lisany_my_class(p_class);
begin
  if c.id is null then return jsonb_build_object('error', 'not_found'); end if;
  delete from lisany_classes where id = c.id;
  return jsonb_build_object('ok', true);
end $$;

-- Bir şagirdin sətri (yeniləmə üçün). Yalnız şagird HAZIRDA bu müəllimin bu sinfindədirsə.
create function public.lisany_teacher_student(p_class uuid, p_username text) returns jsonb
language plpgsql volatile security definer set search_path = public, pg_temp as $$
declare
  c lisany_classes := lisany_my_class(p_class);
  r jsonb;
begin
  if c.id is null then return jsonb_build_object('error', 'not_found'); end if;
  select lisany_student_row(a, m) into r
  from lisany_class_members m join lisany_accounts a on a.user_id = m.student_id
  where m.class_id = c.id and a.username = lower(trim(coalesce(p_username, '')));
  if r is null then return jsonb_build_object('error', 'not_found'); end if;
  return r;
end $$;

create function public.lisany_class_remove(p_class uuid, p_username text) returns jsonb
language plpgsql volatile security definer set search_path = public, pg_temp as $$
declare c lisany_classes := lisany_my_class(p_class);
begin
  if c.id is null then return jsonb_build_object('error', 'not_found'); end if;
  delete from lisany_class_members m using lisany_accounts a
  where m.class_id = c.id and a.user_id = m.student_id and a.username = lower(trim(coalesce(p_username, '')));
  return jsonb_build_object('ok', true);
end $$;

-- ---------------------------------------------------------------- RPC: şagird

-- Koda görə sinfin adı və müəllim — razılıq ekranı üçün. Kod təxmin etməyə qarşı limit.
create function public.lisany_class_preview(p_code text) returns jsonb
language plpgsql volatile security definer set search_path = public, pg_temp as $$
declare
  me lisany_accounts := lisany_my_account();
  c lisany_classes;
  t text;
  k text;
begin
  if me.user_id is null then return jsonb_build_object('error', 'no_account'); end if;
  if not lisany_rate_hit('classcode:' || me.user_id, 30, interval '1 hour') then
    return jsonb_build_object('error', 'rate_limited');
  end if;
  select * into c from lisany_classes where code = lisany_norm_code(p_code);
  if c.id is null then return jsonb_build_object('error', 'not_found'); end if;
  select username, public_key into t, k from lisany_accounts where user_id = c.teacher_id;
  return jsonb_build_object(
    'id', c.id, 'name', c.name, 'teacher', t, 'teacher_key', k,
    'self', c.teacher_id = me.user_id,
    'joined', exists (select 1 from lisany_class_members where class_id = c.id and student_id = me.user_id));
end $$;

-- Razılıq: şagird özü qoşulur. Müəllim şagirdi adı ilə görür, ona görə ad lazımdır.
create function public.lisany_class_join(p_code text, p_payload text) returns jsonb
language plpgsql volatile security definer set search_path = public, pg_temp as $$
declare
  me lisany_accounts := lisany_my_account();
  c lisany_classes;
begin
  if me.user_id is null then return jsonb_build_object('error', 'no_account'); end if;
  if me.username is null then return jsonb_build_object('error', 'need_username'); end if;
  if not lisany_rate_hit('classcode:' || me.user_id, 30, interval '1 hour') then
    return jsonb_build_object('error', 'rate_limited');
  end if;
  select * into c from lisany_classes where code = lisany_norm_code(p_code);
  if c.id is null then return jsonb_build_object('error', 'not_found'); end if;
  if c.teacher_id = me.user_id then return jsonb_build_object('error', 'self'); end if;
  if (select count(*) from lisany_class_members where student_id = me.user_id) >= 20
     or (select count(*) from lisany_class_members where class_id = c.id) >= 300 then
    return jsonb_build_object('error', 'limit');
  end if;
  if p_payload is null or length(p_payload) > 200000 then
    return jsonb_build_object('error', 'bad_payload');
  end if;
  insert into lisany_class_members (class_id, student_id, payload, payload_at)
  values (c.id, me.user_id, p_payload, now())
  on conflict (class_id, student_id) do update set payload = excluded.payload, payload_at = now();
  return jsonb_build_object('ok', true);
end $$;

-- Şagird müəllimə gedən şifrəli nüsxəni yeniləyir (hər sinxrondan sonra, dəyişibsə).
create function public.lisany_class_push(p_class uuid, p_payload text) returns jsonb
language plpgsql volatile security definer set search_path = public, pg_temp as $$
begin
  if auth.uid() is null then return jsonb_build_object('error', 'no_account'); end if;
  if p_payload is null or length(p_payload) > 200000 then
    return jsonb_build_object('error', 'bad_payload');
  end if;
  update lisany_class_members set payload = p_payload, payload_at = now()
  where class_id = p_class and student_id = auth.uid();
  if not found then return jsonb_build_object('error', 'not_found'); end if;
  return jsonb_build_object('ok', true);
end $$;

-- Qoşulduğum siniflər (razılığı geri götürmək üçün).
create function public.lisany_my_classes() returns jsonb
language plpgsql volatile security definer set search_path = public, pg_temp as $$
declare me lisany_accounts := lisany_my_account();
begin
  if me.user_id is null then return jsonb_build_object('error', 'no_account'); end if;
  return jsonb_build_object('classes', coalesce((
    select jsonb_agg(jsonb_build_object('id', c.id, 'name', c.name, 'teacher', t.username,
                                        'teacher_key', t.public_key, 'joined_at', m.joined_at)
                     order by m.joined_at)
    from lisany_class_members m
    join lisany_classes c on c.id = m.class_id
    join lisany_accounts t on t.user_id = c.teacher_id
    where m.student_id = me.user_id), '[]'::jsonb));
end $$;

-- Razılığı geri götür: müəllim dərhal heç nə görmür.
create function public.lisany_class_leave(p_class uuid) returns jsonb
language plpgsql volatile security definer set search_path = public, pg_temp as $$
begin
  if auth.uid() is null then return jsonb_build_object('error', 'no_account'); end if;
  delete from lisany_class_members where class_id = p_class and student_id = auth.uid();
  return jsonb_build_object('ok', true);
end $$;

-- ---------------------------------------------------------------- icazələr

do $$
declare f record;
begin
  for f in select p.oid::regprocedure as sig, p.proname from pg_proc p
           join pg_namespace n on n.oid = p.pronamespace
           where n.nspname = 'public' and p.proname in (
             'lisany_student_row', 'lisany_class_json', 'lisany_class_push',
             'lisany_clean_class_name', 'lisany_my_class', 'lisany_teacher_classes', 'lisany_class_create',
             'lisany_class_rename', 'lisany_class_new_code', 'lisany_class_delete', 'lisany_teacher_student',
             'lisany_class_remove', 'lisany_class_preview', 'lisany_class_join', 'lisany_my_classes',
             'lisany_class_leave')
  loop
    execute format('revoke all on function %s from public, anon, authenticated', f.sig);
    if f.proname in ('lisany_teacher_classes', 'lisany_class_create', 'lisany_class_rename',
                     'lisany_class_new_code', 'lisany_class_delete', 'lisany_teacher_student',
                     'lisany_class_remove', 'lisany_class_preview', 'lisany_class_join',
                     'lisany_my_classes', 'lisany_class_leave', 'lisany_class_push') then
      execute format('grant execute on function %s to authenticated', f.sig);
    end if;
  end loop;
end $$;
