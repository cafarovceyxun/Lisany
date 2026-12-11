-- Lisany: müəllim dərs tapşırır (2026-12-11).
--
-- Qayda:
--   * Tapşırıq = sinif + dərs nömrəsi (`n`, app-dakı ümumi nömrə) + səviyyə (1–5: «bu səviyyəyə qədər bitir»)
--     + istəyə bağlı son tarix. Bir sinifdə bir dərsə bir tapşırıq: təkrar vermək səviyyəni/tarixi yeniləyir.
--   * Yalnız sinfin müəllimi verir və silir. Sinfin üzvləri öz siniflərinin tapşırıqlarını görür
--     (lisany_my_classes → 'assignments').
--   * Kimin bitirdiyini server hesablamır və saxlamır: müəllimin app-ı şagirdin şifrəli nüsxəsindəki
--     səviyyələrdən (teacherView.lessonLevels) özü hesablayır. Yeni şəxsi məlumat toplanmır.
--   * Sinif silinəndə tapşırıqlar da silinir (cascade).

create table public.lisany_class_assignments (
  class_id uuid not null references public.lisany_classes(id) on delete cascade,
  lesson int not null check (lesson between 1 and 500),
  level int not null default 1 check (level between 1 and 5),
  due date,
  created_at timestamptz not null default now(),
  primary key (class_id, lesson)
);

alter table public.lisany_class_assignments enable row level security;
revoke all on public.lisany_class_assignments from public, anon, authenticated;

-- ---------------------------------------------------------------- köməkçilər

-- Son tarixi olanlar əvvəl (yaxın tarix birinci), sonra tarixsizlər dərs sırası ilə.
create function public.lisany_assignments_json(p_class uuid) returns jsonb
language sql stable security definer set search_path = public, pg_temp as $$
  select coalesce(jsonb_agg(jsonb_build_object(
      'lesson', x.lesson, 'level', x.level, 'due', x.due, 'created_at', x.created_at)
    order by x.due nulls last, x.lesson), '[]'::jsonb)
  from lisany_class_assignments x where x.class_id = p_class
$$;

-- 20261209120000_lisany_class_board.sql-dəki tərif + 'assignments'.
create or replace function public.lisany_class_json(c public.lisany_classes) returns jsonb
language sql stable security definer set search_path = public, pg_temp as $$
  select jsonb_build_object(
    'id', c.id,
    'name', c.name,
    'code', lisany_format_code(c.code),
    'created_at', c.created_at,
    'board', c.board,
    'assignments', lisany_assignments_json(c.id),
    'students', coalesce((
      select jsonb_agg(lisany_student_row(a, m) order by a.username)
      from lisany_class_members m join lisany_accounts a on a.user_id = m.student_id
      where m.class_id = c.id and a.username is not null), '[]'::jsonb))
$$;

create or replace function public.lisany_my_classes() returns jsonb
language plpgsql volatile security definer set search_path = public, pg_temp as $$
declare me lisany_accounts := lisany_my_account();
begin
  if me.user_id is null then return jsonb_build_object('error', 'no_account'); end if;
  return jsonb_build_object('classes', coalesce((
    select jsonb_agg(jsonb_build_object('id', c.id, 'name', c.name, 'teacher', t.username,
                                        'teacher_key', t.public_key, 'joined_at', m.joined_at,
                                        'board', c.board, 'show_name', m.show_name,
                                        'assignments', lisany_assignments_json(c.id))
                     order by m.joined_at)
    from lisany_class_members m
    join lisany_classes c on c.id = m.class_id
    join lisany_accounts t on t.user_id = c.teacher_id
    where m.student_id = me.user_id), '[]'::jsonb));
end $$;

-- ---------------------------------------------------------------- RPC: müəllim

create function public.lisany_class_assign(p_class uuid, p_lesson int, p_level int, p_due date)
returns jsonb
language plpgsql volatile security definer set search_path = public, pg_temp as $$
declare
  c lisany_classes := lisany_my_class(p_class);
  lv int := coalesce(p_level, 1);
  today date := lisany_today();
begin
  if c.id is null then return jsonb_build_object('error', 'not_found'); end if;
  if p_lesson is null or p_lesson not between 1 and 500 then
    return jsonb_build_object('error', 'bad_lesson');
  end if;
  if lv not between 1 and 5 then return jsonb_build_object('error', 'bad_level'); end if;
  -- Keçmiş tarix və ya bir ildən uzaq — səhv seçim.
  if p_due is not null and (p_due < today or p_due > today + 366) then
    return jsonb_build_object('error', 'bad_due');
  end if;
  if (select count(*) from lisany_class_assignments where class_id = c.id) >= 30
     and not exists (select 1 from lisany_class_assignments where class_id = c.id and lesson = p_lesson) then
    return jsonb_build_object('error', 'limit');
  end if;
  insert into lisany_class_assignments (class_id, lesson, level, due)
  values (c.id, p_lesson, lv, p_due)
  on conflict (class_id, lesson) do update set level = excluded.level, due = excluded.due;
  return jsonb_build_object('class', lisany_class_json(c));
end $$;

create function public.lisany_class_unassign(p_class uuid, p_lesson int) returns jsonb
language plpgsql volatile security definer set search_path = public, pg_temp as $$
declare c lisany_classes := lisany_my_class(p_class);
begin
  if c.id is null then return jsonb_build_object('error', 'not_found'); end if;
  delete from lisany_class_assignments where class_id = c.id and lesson = p_lesson;
  return jsonb_build_object('class', lisany_class_json(c));
end $$;

-- ---------------------------------------------------------------- icazələr

do $$
declare f record;
begin
  for f in select p.oid::regprocedure as sig, p.proname from pg_proc p
           join pg_namespace n on n.oid = p.pronamespace
           where n.nspname = 'public' and p.proname in (
             'lisany_assignments_json', 'lisany_class_json', 'lisany_my_classes',
             'lisany_class_assign', 'lisany_class_unassign')
  loop
    execute format('revoke all on function %s from public, anon, authenticated', f.sig);
    if f.proname in ('lisany_my_classes', 'lisany_class_assign', 'lisany_class_unassign') then
      execute format('grant execute on function %s to authenticated', f.sig);
    end if;
  end loop;
end $$;
