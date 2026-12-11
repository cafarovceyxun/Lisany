-- Lisany server sərtləşdirməsi (2026-12-11, texniki audit: 1.7, 2.3, 2.4, 2.6 + səhər planı 1a–1d).
--
--   1a. Reytinq (lisany_leaderboard, anon-a açıq) hər sorğuda bütün hesabları sıralamır: sıra
--       lisany_board_cache-dədir, ən çox 60 saniyədən bir yenilənir. Ad/rəqəm/gizlilik hər sorğuda
--       canlı sətirdən götürülür — gizlənən və ya paylaşmanı söndürən dərhal siyahıdan çıxır.
--       Paylaşmanı açan öz yerini dərhal alır (lisany_update_profile tək sətri yazır).
--   1b. lisany_save_progress açıq xülasəni hədləyir: dərs/tac ≤ kursdakı dərs sayı (lisany_lesson_count),
--       seriya ≤ qeydiyyatdan keçən gün + 1, bir yazışda XP ən çox +lisany_xp_step() artır (azalma
--       sərbəstdir — sıfırlama), istifadəçi üzrə ~2 s-də bir yazı (`{"error":"rate_limited"}`, raise yox).
--       Şifrəli nüsxəyə toxunulmur: hədd yalnız reytinqdə görünən rəqəmlərədir.
--   1c. «Görünməz şagird»: sinif üzvü (və sinfi olan müəllim) adını silə bilmir → `in_class`.
--       Əvvəl adını silmiş üzvlərin üzvlüyü (müəllim onları görmür, çıxara da bilmirdi) bir dəfə silinir.
--   1d. lisany_friend_add / lisany_friend_remove gizli (paylaşmayan və ya moderasiya ilə gizlədilmiş)
--       hesab üçün lisany_profile kimi `not_found` qaytarır — ad yoxlanaraq hesabın varlığı aşkarlanmır.
--       İstisna: aramızda artıq sorğu/dostluq varsa (o məni əlavə edib — qəbul etmək; ya da silmək).
--   2.6 Qeydiyyat hook-unda IP boşdursa bütün dünya bir «unknown» qovasına (5/saat) düşmür: ayrıca,
--       daha geniş qova (30/saat) + Postgres log-una xəbərdarlıq. Ümumi limit (300/saat) qalır.

-- ---------------------------------------------------------------- sabitlər

-- Kursdakı dərs sayı (app: `course`, Kitab 1–4). Kurs böyüyəndə bunu da artır.
create or replace function public.lisany_lesson_count() returns integer
language sql immutable set search_path = public, pg_temp as $$ select 88 $$;

-- Bir yazışda açıq xülasədə XP-nin ən çox artımı (oflayn qazanc sonrakı yazılarla çatır).
create or replace function public.lisany_xp_step() returns integer
language sql immutable set search_path = public, pg_temp as $$ select 2000 $$;

-- ---------------------------------------------------------------- 1a. reytinq keşi

create table if not exists public.lisany_board_cache (
  user_id uuid primary key references public.lisany_accounts(user_id) on delete cascade,
  place integer not null
);
create index if not exists lisany_board_cache_place on public.lisany_board_cache (place);

create table if not exists public.lisany_board_meta (
  id boolean primary key default true check (id),
  refreshed_at timestamptz not null default '-infinity'
);
insert into public.lisany_board_meta default values on conflict do nothing;

alter table public.lisany_board_cache enable row level security;
alter table public.lisany_board_meta enable row level security;
revoke all on public.lisany_board_cache, public.lisany_board_meta from public, anon, authenticated;

-- Reytinqdə görünür? (lisany_accounts_board indeksinin şərti ilə eyni.)
create or replace function public.lisany_board_visible(a public.lisany_accounts) returns boolean
language sql immutable set search_path = public, pg_temp as $$
  select coalesce(a.share_progress and a.in_leaderboard and not a.hidden and a.username is not null, false)
$$;

-- Bir hesabın yeri (rank(): öndə olanların sayı + 1) — tək sətri yeniləmək üçün.
create or replace function public.lisany_board_place(a public.lisany_accounts) returns integer
language sql stable security definer set search_path = public, pg_temp as $$
  select 1 + count(*)::int from lisany_accounts b
  where b.share_progress and b.in_leaderboard and not b.hidden and b.username is not null
    and (b.lessons_done, b.crowns, b.xp) > (a.lessons_done, a.crowns, a.xp)
$$;

-- Keş 60 saniyədən köhnədirsə yenidən qurulur. Eyni anda yalnız bir sorğu qurur (advisory lock),
-- qalanları köhnə keşi verir — anonim sorğu seli bütün cədvəli dəqiqədə bir dəfədən çox sıralamır.
create or replace function public.lisany_board_refresh() returns void
language plpgsql volatile security definer set search_path = public, pg_temp as $$
begin
  if exists (select 1 from lisany_board_meta where refreshed_at > now() - interval '60 seconds') then
    return;
  end if;
  if not pg_try_advisory_xact_lock(hashtext('lisany_board_refresh')) then
    return;
  end if;
  -- Kilidi gözləyərkən başqası qurub bitiribsə, yenidən qurma.
  update lisany_board_meta set refreshed_at = now() where refreshed_at <= now() - interval '60 seconds';
  if not found then return; end if;
  delete from lisany_board_cache where true;  -- pg_safeupdate: WHERE-siz DELETE PostgREST-də rədd olunur
  insert into lisany_board_cache (user_id, place)
  select a.user_id, rank() over (order by a.lessons_done desc, a.crowns desc, a.xp desc)
  from lisany_accounts a
  where a.share_progress and a.in_leaderboard and not a.hidden and a.username is not null
  on conflict (user_id) do update set place = excluded.place;
end $$;

-- Yazdığı üçün artıq `stable` deyil (PostgREST POST ilə çağırılır — app belə edir).
create or replace function public.lisany_leaderboard(p_limit integer default 50) returns jsonb
language plpgsql volatile security definer set search_path = public, pg_temp as $$
declare
  uid uuid := auth.uid();
  top jsonb;
  mine jsonb;
begin
  perform lisany_board_refresh();
  -- Yer keşdəndir; ad, rəqəmlər və görünmə canlı sətirdən (gizlənən dərhal çıxır).
  select coalesce(jsonb_agg(lisany_summary(x.acc) || jsonb_build_object('rank', x.place)
                            order by x.place, (x.acc).created_at), '[]')
  into top
  from (
    select a as acc, c.place
    from lisany_board_cache c join lisany_accounts a on a.user_id = c.user_id
    where a.share_progress and a.in_leaderboard and not a.hidden and a.username is not null
    order by c.place, a.created_at
    limit least(greatest(coalesce(p_limit, 50), 1), 100)
  ) x;
  if uid is not null then
    select lisany_summary(a) || jsonb_build_object('rank', c.place) into mine
    from lisany_board_cache c join lisany_accounts a on a.user_id = c.user_id
    where c.user_id = uid and lisany_board_visible(a);
  end if;
  return jsonb_build_object('top', top, 'me', mine);
end $$;

-- ---------------------------------------------------------------- 1b. irəliləyiş hədləri

alter table public.lisany_accounts add column if not exists progress_saved_at timestamptz;

-- 20261208185000_lisany_e2e.sql-dəki tərif + hədlər və yazı limiti.
create or replace function public.lisany_save_progress(p_progress_enc text, p_summary jsonb, p_base_rev integer)
returns jsonb
language plpgsql volatile security definer set search_path = public, pg_temp as $$
declare
  a lisany_accounts := lisany_my_account();
  d text;
  days integer;
begin
  if a.user_id is null then return jsonb_build_object('error', 'no_account'); end if;
  if a.key_wrap is null then return jsonb_build_object('error', 'no_keys'); end if;
  if p_progress_enc is null or length(p_progress_enc) > 120000
     or p_summary is null or jsonb_typeof(p_summary) <> 'object' then
    return jsonb_build_object('error', 'bad_progress');
  end if;
  select * into a from lisany_accounts where user_id = a.user_id for update;
  if a.progress_rev <> p_base_rev then
    return jsonb_build_object('error', 'conflict', 'progress_enc', a.progress_enc,
                              'progress', a.progress, 'rev', a.progress_rev);
  end if;
  -- ~2 s-də bir yazı. Eyni tranzaksiyadakı təkrar yazı (now() eynidir) sayılmır — PostgREST hər RPC-ni
  -- ayrı tranzaksiyada işlədir, bu yalnız SQL testlərinə (bir tranzaksiyada bir neçə yazı) aiddir.
  if a.progress_saved_at is not null and a.progress_saved_at <> now()
     and a.progress_saved_at > now() - interval '2 seconds' then
    return jsonb_build_object('error', 'rate_limited');
  end if;
  d := p_summary ->> 'lastStudyDay';
  days := lisany_today() - (a.created_at at time zone 'Asia/Baku')::date;
  update lisany_accounts set
    progress_enc = p_progress_enc,
    progress = '{}'::jsonb,
    progress_rev = a.progress_rev + 1,
    progress_saved_at = now(),
    lessons_done = lisany_int(p_summary -> 'lessonsDone', 0, lisany_lesson_count()),
    crowns = lisany_int(p_summary -> 'crowns', 0, lisany_lesson_count()),
    xp = least(lisany_int(p_summary -> 'xp', 0, 100000000), a.xp + lisany_xp_step()),
    streak = lisany_int(p_summary -> 'streak', 0, greatest(days, 0) + 1),
    last_study_day = case when lisany_date(d) <= lisany_today() + 1 then lisany_date(d) end,
    lesson_levels = lisany_clean_levels(p_summary -> 'lessonLevels'),
    updated_at = now()
  where user_id = a.user_id;
  return jsonb_build_object('rev', a.progress_rev + 1);
end $$;

-- ---------------------------------------------------------------- 1c. sinif üzvü adsız qala bilməz

-- 20261208170000_lisany_accounts_passkey.sql-dəki tərif + `in_class` + reytinq keşinin tək sətri.
create or replace function public.lisany_update_profile(p_username text, p_share boolean, p_leaderboard boolean)
returns jsonb
language plpgsql volatile security definer set search_path = public, pg_temp as $$
declare
  a lisany_accounts := lisany_my_account();
  u text := nullif(lower(trim(p_username)), '');
  e text;
begin
  if a.user_id is null then return jsonb_build_object('error', 'no_account'); end if;
  -- Müəllim şagirdi (şagird müəllimi) adla görür; adsız üzv siyahıdan düşür, müəllim onu çıxara bilmir.
  if u is null and a.username is not null and (
       exists (select 1 from lisany_class_members where student_id = a.user_id)
       or exists (select 1 from lisany_classes where teacher_id = a.user_id)) then
    return jsonb_build_object('error', 'in_class');
  end if;
  e := case when u is distinct from a.username then lisany_check_username(u) end;
  if e is not null then return jsonb_build_object('error', e); end if;
  if u is distinct from a.username
     and not lisany_rate_hit('rename:' || a.user_id, 10, interval '1 day') then
    return jsonb_build_object('error', 'rate_limited');
  end if;
  begin
    update lisany_accounts set username = u, share_progress = coalesce(p_share, false) and u is not null,
      in_leaderboard = coalesce(p_leaderboard, true), updated_at = now()
    where user_id = a.user_id returning * into a;
  exception when unique_violation then
    return jsonb_build_object('error', 'username_taken');
  end;
  -- Paylaşmanı açan reytinqdə öz yerini dərhal görür (qalan sıra keşdən).
  if lisany_board_visible(a) then
    insert into lisany_board_cache (user_id, place) values (a.user_id, lisany_board_place(a))
    on conflict (user_id) do update set place = excluded.place;
  end if;
  return jsonb_build_object('account', lisany_me_json(a));
end $$;

-- Bir dəfəlik təmizlik: adını əvvəl silmiş üzvlər müəllimə görünmürdü və çıxarıla bilmirdi.
-- Üzvlük = razılıq; onu silmək müəllimin görüşünü yalnız daraldır. Şagird ad seçib yenidən qoşula bilər.
delete from public.lisany_class_members m
using public.lisany_accounts a
where a.user_id = m.student_id and a.username is null;

-- ---------------------------------------------------------------- 1d. dostluq: gizli hesab tapılmır

-- `me` `a`-nı ad ilə tapa bilərmi: paylaşır və gizli deyil, və ya aramızda artıq sorğu/dostluq var.
create or replace function public.lisany_can_find(me uuid, a public.lisany_accounts) returns boolean
language sql stable security definer set search_path = public, pg_temp as $$
  select coalesce(a.share_progress and not a.hidden, false)
      or exists (select 1 from lisany_friend_links l
                 where (l.from_id = me and l.to_id = a.user_id) or (l.from_id = a.user_id and l.to_id = me))
$$;

create or replace function public.lisany_friend_add(p_username text) returns jsonb
language plpgsql volatile security definer set search_path = public, pg_temp as $$
declare
  me lisany_accounts := lisany_my_account();
  a lisany_accounts;
begin
  if me.user_id is null then return jsonb_build_object('error', 'no_account'); end if;
  if me.username is null then return jsonb_build_object('error', 'need_username'); end if;
  -- Limit axtarışdan ƏVVƏL: hər cəhd sayılır. Sonra olsaydı, yalnız mövcud adlar sayılardı və 50-dən
  -- sonra «var, amma gizli» (rate_limited) ilə «yoxdur» (not_found) fərqlənərdi.
  if not lisany_rate_hit('friend:' || me.user_id, 50, interval '1 day') then
    return jsonb_build_object('error', 'rate_limited');
  end if;
  select * into a from lisany_accounts where username = lower(trim(coalesce(p_username, '')));
  if a.user_id = me.user_id then return jsonb_build_object('error', 'self'); end if;
  if a.user_id is null or not lisany_can_find(me.user_id, a) then
    return jsonb_build_object('error', 'not_found');
  end if;
  if (select count(*) from lisany_friend_links where from_id = me.user_id) >= 200 then
    return jsonb_build_object('error', 'limit');
  end if;
  insert into lisany_friend_links (from_id, to_id) values (me.user_id, a.user_id) on conflict do nothing;
  return jsonb_build_object('status',
    case when lisany_are_friends(me.user_id, a.user_id) then 'friends' else 'requested' end);
end $$;

create or replace function public.lisany_friend_remove(p_username text) returns jsonb
language plpgsql volatile security definer set search_path = public, pg_temp as $$
declare
  me lisany_accounts := lisany_my_account();
  a lisany_accounts;
begin
  if me.user_id is null then return jsonb_build_object('error', 'no_account'); end if;
  select * into a from lisany_accounts where username = lower(trim(coalesce(p_username, '')));
  if a.user_id is null or not lisany_can_find(me.user_id, a) then
    return jsonb_build_object('error', 'not_found');
  end if;
  delete from lisany_friend_links
  where (from_id = me.user_id and to_id = a.user_id) or (from_id = a.user_id and to_id = me.user_id);
  return jsonb_build_object('ok', true);
end $$;

-- ---------------------------------------------------------------- 2.6. IP-siz qeydiyyat

-- 20261208170000_lisany_accounts_passkey.sql-dəki tərif; IP boşdursa ayrıca qova.
create or replace function public.lisany_before_user_created(event jsonb) returns jsonb
language plpgsql volatile security definer set search_path = public, pg_temp as $$
declare
  v_email text := lower(coalesce(event -> 'user' ->> 'email', ''));
  v_ip text := nullif(trim(coalesce(event -> 'metadata' ->> 'ip_address', '')), '');
begin
  if lisany_is_app_email(v_email) then
    if v_ip is null then
      -- GoTrue IP-ni ötürmədi (proksi başlığı itib?). Hamını bir 5/saatlıq qovaya salsaq bütün dünyada
      -- qeydiyyat dayanar; ayrıca, daha geniş qova + log-da xəbərdarlıq (smoke_test.py IP-ni yoxlayır).
      raise warning 'lisany_before_user_created: ip_address boşdur — X-Forwarded-For zəncirini yoxla';
      if not lisany_rate_hit('signup:noip', 30, interval '1 hour') then
        return jsonb_build_object('error', jsonb_build_object('http_code', 429, 'message', 'rate_limited'));
      end if;
    elsif not lisany_rate_hit('signup:' || v_ip, 5, interval '1 hour') then
      return jsonb_build_object('error', jsonb_build_object('http_code', 429, 'message', 'rate_limited'));
    end if;
    if not lisany_rate_hit('signup', 300, interval '1 hour') then
      return jsonb_build_object('error', jsonb_build_object('http_code', 429, 'message', 'rate_limited'));
    end if;
    return '{}'::jsonb;
  end if;
  if exists (select 1 from lisany_admin_emails a where a.email = v_email) then
    return '{}'::jsonb;
  end if;
  return jsonb_build_object('error', jsonb_build_object('http_code', 403, 'message', 'signup_closed'));
end $$;

-- ---------------------------------------------------------------- icazələr

-- `create or replace` mövcud funksiyanın icazələrini saxlayır; yenilər üçün açıq yazılır.
do $$
declare f record;
begin
  for f in select p.oid::regprocedure as sig, p.proname from pg_proc p
           join pg_namespace n on n.oid = p.pronamespace
           where n.nspname = 'public' and p.proname in (
             'lisany_lesson_count', 'lisany_xp_step', 'lisany_board_visible', 'lisany_board_place',
             'lisany_board_refresh', 'lisany_leaderboard', 'lisany_save_progress', 'lisany_update_profile',
             'lisany_can_find', 'lisany_friend_add', 'lisany_friend_remove', 'lisany_before_user_created')
  loop
    execute format('revoke all on function %s from public, anon, authenticated', f.sig);
    if f.proname in ('lisany_save_progress', 'lisany_update_profile', 'lisany_friend_add',
                     'lisany_friend_remove') then
      execute format('grant execute on function %s to authenticated', f.sig);
    elsif f.proname = 'lisany_leaderboard' then
      execute format('grant execute on function %s to anon, authenticated', f.sig);
    end if;
  end loop;
end $$;

grant execute on function public.lisany_before_user_created(jsonb) to supabase_auth_admin;
