-- Lisany sinif lövhəsi (2026-12-09): sinfin statistikası şagirdlərə də görünür — müəllim istəsə.
--
-- Qayda (istifadəçinin qərarı):
--   * Müəllim sinifdə «lövhəni» açır (lisany_classes.board). Bağlıdırsa şagird heç nə görmür.
--   * Sinfin ÜMUMİ rəqəmləri (şagird sayı, bu gün/bu həftə oxuyanların sayı, orta dərs, cəmi XP)
--     adsızdır — lövhə açıqdırsa hər üzv görür.
--   * ADLI siyahı (ad, dərs, XP, seriya, bu gün oxuyubmu) QARŞILIQLIDIR: şagird yalnız özü razılıq
--     veribsə (lisany_class_members.show_name) siyahıda görünür VƏ yalnız onda başqalarını görür.
--     Razılıq vermədən sinif yoldaşlarının adını/rəqəmini görmək olmur.
--   * Göstərilən yalnız açıq xülasədir (lisany_summary). Şifrəli nüsxə (səhvlər, sözlər, gündəlik
--     fəaliyyət) yenə yalnız müəllimdədir. Moderasiya ilə gizlədilmiş (hidden) ad siyahıya düşmür.
--   * Ayrılanda üzvlük sətri silinir — razılıq da onunla gedir; yenidən qoşulan şagird default gizlidir.
--   * Paylaşmanı geri götürmək: razılıq verən şagird adlı siyahını avtomatik görmür — «Sıralamaya bax»
--     (p_names) deməlidir. Hələ baxmayıbsa (səhvən açıb) paylaşmanı dərhal bağlaya bilir. Baxıbsa
--     (siyahıda özündən başqa kimsə vardı — peeked_at) 1 gün bağlaya bilmir: baxıb dərhal gizlənmək olmur.
--     Sinifdən ayrılmaq isə həmişə mümkündür (müəllimə razılığın geri götürülməsi qadağan olunmur).

alter table public.lisany_classes add column board boolean not null default false;
alter table public.lisany_class_members add column show_name boolean not null default false;
-- Şagird sinif yoldaşlarının adlı siyahısına ilk dəfə nə vaxt baxıb (paylaşma açıq olduğu müddətdə).
alter table public.lisany_class_members add column peeked_at timestamptz;

-- Müəllim şagirdin sinfə adını göstərib-göstərmədiyini də görür.
create or replace function public.lisany_student_row(a public.lisany_accounts, m public.lisany_class_members) returns jsonb
language sql stable set search_path = public, pg_temp as $$
  select lisany_summary(a) || jsonb_build_object(
    'joined_at', m.joined_at,
    'payload', m.payload,
    'payload_at', m.payload_at,
    'show_name', m.show_name)
$$;

create or replace function public.lisany_class_json(c public.lisany_classes) returns jsonb
language sql stable security definer set search_path = public, pg_temp as $$
  select jsonb_build_object(
    'id', c.id,
    'name', c.name,
    'code', lisany_format_code(c.code),
    'created_at', c.created_at,
    'board', c.board,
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
                                        'board', c.board, 'show_name', m.show_name)
                     order by m.joined_at)
    from lisany_class_members m
    join lisany_classes c on c.id = m.class_id
    join lisany_accounts t on t.user_id = c.teacher_id
    where m.student_id = me.user_id), '[]'::jsonb));
end $$;

-- ---------------------------------------------------------------- RPC

-- Müəllim: lövhəni aç/bağla.
create function public.lisany_class_set_board(p_class uuid, p_on boolean) returns jsonb
language plpgsql volatile security definer set search_path = public, pg_temp as $$
declare c lisany_classes := lisany_my_class(p_class);
begin
  if c.id is null then return jsonb_build_object('error', 'not_found'); end if;
  update lisany_classes set board = coalesce(p_on, false) where id = c.id returning * into c;
  return jsonb_build_object('class', lisany_class_json(c));
end $$;

-- Şagird: adımı və rəqəmlərimi sinif yoldaşlarına göstər (və onlarınkını gör) — razılıq.
create function public.lisany_class_show_me(p_class uuid, p_on boolean) returns jsonb
language plpgsql volatile security definer set search_path = public, pg_temp as $$
-- Açmaq: artıq açıqdırsa heç nə dəyişmir (baxış qeydi sıfırlanmır).
-- Bağlamaq: siyahıya baxıbsa, baxışdan 1 gün keçməyincə 'share_locked'.
declare
  mine lisany_class_members;
  until timestamptz;
begin
  if auth.uid() is null then return jsonb_build_object('error', 'no_account'); end if;
  select * into mine from lisany_class_members
  where class_id = p_class and student_id = auth.uid() for update;
  if mine.class_id is null then return jsonb_build_object('error', 'not_found'); end if;
  if coalesce(p_on, false) then
    if not mine.show_name then
      update lisany_class_members set show_name = true, peeked_at = null
      where class_id = mine.class_id and student_id = mine.student_id;
    end if;
    return jsonb_build_object('ok', true);
  end if;
  until := mine.peeked_at + interval '1 day';
  if mine.show_name and until > now() then
    return jsonb_build_object('error', 'share_locked', 'locked_until', until);
  end if;
  update lisany_class_members set show_name = false, peeked_at = null
  where class_id = mine.class_id and student_id = mine.student_id;
  return jsonb_build_object('ok', true);
end $$;

-- Sinif lövhəsi. Müəllim həmişə görür; şagird yalnız üzvdürsə və lövhə açıqdırsa.
-- Adlı siyahı: müəllimə və özü razılıq vermiş şagirdə — yalnız razılıq vermiş şagirdlər.
-- Şagird siyahını ilk dəfə yalnız p_names = true ilə alır (baxış qeyd olunur, paylaşma 1 gün kilidlənir);
-- sonrakı açılışlarda siyahı özü gəlir.
create function public.lisany_class_board(p_class uuid, p_names boolean default false) returns jsonb
language plpgsql volatile security definer set search_path = public, pg_temp as $$
declare
  me lisany_accounts := lisany_my_account();
  c lisany_classes;
  mine lisany_class_members;
  is_teacher boolean;
  sees_names boolean;
  names_hidden boolean := false;
  others int;
  until timestamptz;
  today date := lisany_today();
  t text;
  agg jsonb;
  names jsonb := '[]'::jsonb;
begin
  if me.user_id is null then return jsonb_build_object('error', 'no_account'); end if;
  select * into c from lisany_classes where id = p_class;
  if c.id is null then return jsonb_build_object('error', 'not_found'); end if;
  is_teacher := c.teacher_id = me.user_id;
  if not is_teacher then
    select * into mine from lisany_class_members where class_id = c.id and student_id = me.user_id;
    if mine.class_id is null then return jsonb_build_object('error', 'not_found'); end if;
    if not c.board then return jsonb_build_object('error', 'board_off'); end if;
  end if;
  sees_names := is_teacher or coalesce(mine.show_name, false);
  if sees_names and not is_teacher and mine.peeked_at is null and not coalesce(p_names, false) then
    sees_names := false;
    names_hidden := true;
  end if;

  select jsonb_build_object(
      'total', count(*),
      'today', count(*) filter (where a.last_study_day >= today),
      'week', count(*) filter (where a.last_study_day >= today - 6),
      'avg_lessons', coalesce(round(avg(a.lessons_done), 1), 0),
      'xp', coalesce(sum(a.xp), 0),
      'shown', count(*) filter (where m.show_name and not a.hidden))
    into agg
  from lisany_class_members m join lisany_accounts a on a.user_id = m.student_id
  where m.class_id = c.id and a.username is not null;

  if sees_names then
    select coalesce(jsonb_agg(s order by (s->>'xp')::int desc, s->>'username'), '[]'::jsonb) into names
    from (
      select jsonb_build_object(
          'username', a.username,
          'lessons_done', a.lessons_done,
          'xp', a.xp,
          'streak', lisany_summary(a)->'streak',
          'today', coalesce(a.last_study_day >= today, false),
          'me', a.user_id = me.user_id) as s
      from lisany_class_members m join lisany_accounts a on a.user_id = m.student_id
      where m.class_id = c.id and m.show_name and not a.hidden and a.username is not null
    ) z;
    if not is_teacher and mine.peeked_at is null then
      select count(*) into others from jsonb_array_elements(names) e where not (e->>'me')::boolean;
      if others > 0 then
        update lisany_class_members set peeked_at = now()
        where class_id = mine.class_id and student_id = mine.student_id
        returning * into mine;
      end if;
    end if;
  end if;
  until := mine.peeked_at + interval '1 day';
  if until <= now() then until := null; end if;

  select username into t from lisany_accounts where user_id = c.teacher_id;
  return agg || jsonb_build_object(
    'name', c.name,
    'teacher', t,
    'board', c.board,
    'is_teacher', is_teacher,
    'show_name', coalesce(mine.show_name, false),
    'names_hidden', names_hidden,
    'locked_until', until,
    'students', names);
end $$;

-- ---------------------------------------------------------------- icazələr

do $$
declare f record;
begin
  for f in select p.oid::regprocedure as sig, p.proname from pg_proc p
           join pg_namespace n on n.oid = p.pronamespace
           where n.nspname = 'public' and p.proname in (
             'lisany_student_row', 'lisany_class_json', 'lisany_my_classes',
             'lisany_class_set_board', 'lisany_class_show_me', 'lisany_class_board')
  loop
    execute format('revoke all on function %s from public, anon, authenticated', f.sig);
    if f.proname in ('lisany_my_classes', 'lisany_class_set_board', 'lisany_class_show_me',
                     'lisany_class_board') then
      execute format('grant execute on function %s to authenticated', f.sig);
    end if;
  end loop;
end $$;
