-- Lisany hesabları v2 (2026-12-08): GİRİŞ PASSKEY İLƏ (Supabase Auth, beta).
-- Əvvəlki açar (key) sxemi (20261208150000) heç vaxt buraxılmayıb — real istifadəçi yoxdur, silinir.
--
-- Axın:
--   Qeydiyyat: app 24 simvolluq BƏRPA KODU yaradır, ondan gizli e-poçt çıxarır
--     r-<sha256(kod)[0:32] hex>@lisany.invalid   (lisany_recovery_email ilə eyni qayda — app-da da)
--     və GoTrue signUp(e-poçt, parol) çağırır (autoconfirm). Sonra app passkey qeydiyyat edir
--     (Bitwarden / Google Password Manager saxlayır, girişdə özü doldurur).
--   Giriş: signInWithPasskey — ad/e-poçt yazılmır.
--   Passkey itsə: bərpa kodu + parol → signInWithPassword (e-poçt koddan çıxır) → yeni passkey.
--     Bərpa kodu olmadan parol heç nəyə yaramır: e-poçtu yalnız kodu bilən tapır (~120 bit).
--   `lisany_before_user_created` hook-u yalnız bu formadakı e-poçtları qəbul edir və IP üzrə limit
--   qoyur — açıq qeydiyyat başqa e-poçtlarla bağlıdır (admin Studio-dan yaradılır, hook onu buraxır).

-- ---------------------------------------------------------------- köhnəni sil

do $$
declare f record;
begin
  for f in select p.oid::regprocedure as sig from pg_proc p join pg_namespace n on n.oid = p.pronamespace
           where n.nspname = 'public' and p.proname in (
             'lisany_signup', 'lisany_me', 'lisany_save_progress', 'lisany_update_profile',
             'lisany_change_password', 'lisany_new_key', 'lisany_new_recovery_code', 'lisany_recover',
             'lisany_delete_account', 'lisany_profile', 'lisany_leaderboard', 'lisany_friends',
             'lisany_friend_add', 'lisany_friend_remove', 'lisany_account_by_key', 'lisany_verify_password',
             'lisany_summary', 'lisany_me_json', 'lisany_are_friends', 'lisany_password_error',
             'lisany_format_code')
  loop
    execute format('drop function %s cascade', f.sig);
  end loop;
end $$;
drop table if exists public.lisany_friend_links;
drop table if exists public.lisany_accounts;

-- ---------------------------------------------------------------- cədvəllər

create table public.lisany_accounts (
  user_id uuid primary key references auth.users(id) on delete cascade,
  username text unique
    check (username ~ '^[a-z0-9][a-z0-9_.]{2,19}$' and username !~ '\.\.' and username !~ '\.$'),
  share_progress boolean not null default false,
  in_leaderboard boolean not null default true,
  hidden boolean not null default false,          -- moderasiya (admin)
  progress jsonb not null default '{}'::jsonb check (jsonb_typeof(progress) = 'object'),
  progress_rev integer not null default 0,
  lessons_done integer not null default 0,
  crowns integer not null default 0,
  xp integer not null default 0,
  streak integer not null default 0,
  last_study_day date,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index lisany_accounts_board on public.lisany_accounts
  (lessons_done desc, crowns desc, xp desc, created_at)
  where share_progress and in_leaderboard and not hidden and username is not null;

create table public.lisany_friend_links (
  from_id uuid not null references public.lisany_accounts(user_id) on delete cascade,
  to_id uuid not null references public.lisany_accounts(user_id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (from_id, to_id),
  check (from_id <> to_id)
);
create index lisany_friend_links_to on public.lisany_friend_links (to_id);

alter table public.lisany_accounts enable row level security;
alter table public.lisany_friend_links enable row level security;
revoke all on public.lisany_accounts, public.lisany_friend_links from public, anon, authenticated;

grant select (user_id, username, share_progress, in_leaderboard, hidden, lessons_done, crowns, xp, streak,
              last_study_day, created_at) on public.lisany_accounts to authenticated;
grant update (hidden) on public.lisany_accounts to authenticated;
create policy lisany_accounts_admin_read on public.lisany_accounts
  for select to authenticated using (public.is_lisany_admin());
create policy lisany_accounts_admin_hide on public.lisany_accounts
  for update to authenticated using (public.is_lisany_admin()) with check (public.is_lisany_admin());

-- ---------------------------------------------------------------- köməkçilər

-- Bərpa kodundan gizli e-poçt. ⚠️ app-dakı `recoveryEmail()` ilə eyni olmalıdır (test yoxlayır).
create function public.lisany_recovery_email(p_code text) returns text
language sql immutable set search_path = public, extensions, pg_temp as $$
  select 'r-' || left(encode(extensions.digest(public.lisany_norm_code(p_code), 'sha256'), 'hex'), 32)
         || '@lisany.invalid'
$$;

create function public.lisany_is_app_email(p text) returns boolean
language sql immutable set search_path = public, pg_temp as $$
  select coalesce(p ~ '^r-[0-9a-f]{32}@lisany\.invalid$', false)
$$;

create function public.lisany_format_code(p text) returns text
language sql immutable set search_path = public, pg_temp as $$
  select regexp_replace(p, '(.{4})(?!$)', '\1-', 'g')
$$;

create function public.lisany_password_error(p text) returns text
language sql immutable set search_path = public, pg_temp as $$
  select case when p is null or length(p) < 8 then 'weak_password'
              when octet_length(p) > 72 then 'long_password' else null end
$$;

-- Cari istifadəçinin hesab sətri; yoxdursa yaradılır (yalnız app e-poçtlu istifadəçi üçün).
create function public.lisany_my_account() returns public.lisany_accounts
language plpgsql volatile security definer set search_path = public, pg_temp as $$
declare
  uid uuid := auth.uid();
  a lisany_accounts;
begin
  if uid is null then return null; end if;
  select * into a from lisany_accounts where user_id = uid;
  if a.user_id is null then
    if not exists (select 1 from auth.users u where u.id = uid and lisany_is_app_email(u.email)) then
      return null;
    end if;
    insert into lisany_accounts (user_id) values (uid) on conflict do nothing;
    select * into a from lisany_accounts where user_id = uid;
  end if;
  return a;
end $$;

-- Parolu auth.users-dəki bcrypt hash ilə yoxlayır (GoTrue $2a$ — pgcrypto ilə uyğundur).
create function public.lisany_check_password(p_password text) returns boolean
language sql stable security definer set search_path = public, extensions, pg_temp as $$
  select coalesce((select u.encrypted_password = extensions.crypt(coalesce(p_password, ''), u.encrypted_password)
                   from auth.users u where u.id = auth.uid() and u.encrypted_password like '$2%'), false)
$$;

create function public.lisany_summary(a public.lisany_accounts) returns jsonb
language sql stable set search_path = public, pg_temp as $$
  select jsonb_build_object(
    'username', a.username,
    'lessons_done', a.lessons_done,
    'crowns', a.crowns,
    'xp', a.xp,
    'streak', case when a.last_study_day >= lisany_today() - 1 then a.streak else 0 end,
    'last_study_day', a.last_study_day)
$$;

create function public.lisany_me_json(a public.lisany_accounts) returns jsonb
language sql stable set search_path = public, pg_temp as $$
  select jsonb_build_object(
    'username', a.username,
    'share_progress', a.share_progress,
    'in_leaderboard', a.in_leaderboard,
    'hidden', a.hidden,
    'created_at', a.created_at,
    'progress', a.progress,
    'rev', a.progress_rev)
$$;

create function public.lisany_are_friends(x uuid, y uuid) returns boolean
language sql stable security definer set search_path = public, pg_temp as $$
  select exists (select 1 from lisany_friend_links where from_id = x and to_id = y)
     and exists (select 1 from lisany_friend_links where from_id = y and to_id = x)
$$;

-- ---------------------------------------------------------------- GoTrue hook

-- Yalnız app-ın gizli e-poçtları (r-…@lisany.invalid) öz-özünə qeydiyyatdan keçə bilər; IP üzrə
-- saatda 5. Admin (Studio / admin API) başqa e-poçtla yarada bilər: hook admin yaratmasında da
-- işləyirsə, `lisany_admin_emails`-ə əvvəlcədən yazılan e-poçt buraxılır.
create table public.lisany_admin_emails (email text primary key);
alter table public.lisany_admin_emails enable row level security;
revoke all on public.lisany_admin_emails from public, anon, authenticated;

create function public.lisany_before_user_created(event jsonb) returns jsonb
language plpgsql volatile security definer set search_path = public, pg_temp as $$
declare
  v_email text := lower(coalesce(event -> 'user' ->> 'email', ''));
  v_ip text := coalesce(nullif(event -> 'metadata' ->> 'ip_address', ''), 'unknown');
begin
  if lisany_is_app_email(v_email) then
    if not lisany_rate_hit('signup:' || v_ip, 5, interval '1 hour')
       or not lisany_rate_hit('signup', 300, interval '1 hour') then
      return jsonb_build_object('error', jsonb_build_object('http_code', 429, 'message', 'rate_limited'));
    end if;
    return '{}'::jsonb;
  end if;
  if exists (select 1 from lisany_admin_emails a where a.email = v_email) then
    return '{}'::jsonb;
  end if;
  return jsonb_build_object('error', jsonb_build_object('http_code', 403, 'message', 'signup_closed'));
end $$;

-- ---------------------------------------------------------------- RPC: hesab (authenticated)

create function public.lisany_me() returns jsonb
language plpgsql volatile security definer set search_path = public, pg_temp as $$
declare a lisany_accounts := lisany_my_account();
begin
  if a.user_id is null then return jsonb_build_object('error', 'no_account'); end if;
  return jsonb_build_object('account', lisany_me_json(a));
end $$;

create function public.lisany_save_progress(p_progress jsonb, p_base_rev integer) returns jsonb
language plpgsql volatile security definer set search_path = public, pg_temp as $$
declare
  a lisany_accounts := lisany_my_account();
  lv jsonb;
  d text;
begin
  if a.user_id is null then return jsonb_build_object('error', 'no_account'); end if;
  if p_progress is null or jsonb_typeof(p_progress) <> 'object' or octet_length(p_progress::text) > 65536 then
    return jsonb_build_object('error', 'bad_progress');
  end if;
  select * into a from lisany_accounts where user_id = a.user_id for update;
  if a.progress_rev <> p_base_rev then
    return jsonb_build_object('error', 'conflict', 'progress', a.progress, 'rev', a.progress_rev);
  end if;
  lv := case when jsonb_typeof(p_progress -> 'lessonLevels') = 'object' then p_progress -> 'lessonLevels' else '{}' end;
  d := p_progress ->> 'lastStudyDay';
  update lisany_accounts set
    progress = p_progress,
    progress_rev = a.progress_rev + 1,
    lessons_done = case when jsonb_typeof(p_progress -> 'lessonScores') = 'object'
                        then (select count(*) from jsonb_object_keys(p_progress -> 'lessonScores')) else 0 end,
    crowns = (select count(*) from jsonb_each(lv) where lisany_int(value, 0, 9) >= 3),
    xp = lisany_int(p_progress -> 'xp', 0, 100000000),
    streak = lisany_int(p_progress -> 'streak', 0, 100000),
    last_study_day = case when lisany_date(d) <= lisany_today() + 1 then lisany_date(d) end,
    updated_at = now()
  where user_id = a.user_id;
  return jsonb_build_object('rev', a.progress_rev + 1);
end $$;

create function public.lisany_update_profile(p_username text, p_share boolean, p_leaderboard boolean)
returns jsonb
language plpgsql volatile security definer set search_path = public, pg_temp as $$
declare
  a lisany_accounts := lisany_my_account();
  u text := nullif(lower(trim(p_username)), '');
  e text;
begin
  if a.user_id is null then return jsonb_build_object('error', 'no_account'); end if;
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
  return jsonb_build_object('account', lisany_me_json(a));
end $$;

-- Parolu dəyişir (köhnə parol tələb olunur — GoTrue updateUser bunu yoxlamır).
create function public.lisany_change_password(p_old text, p_new text) returns jsonb
language plpgsql volatile security definer set search_path = public, extensions, pg_temp as $$
begin
  if auth.uid() is null then return jsonb_build_object('error', 'no_account'); end if;
  if not lisany_rate_hit('pw:' || auth.uid(), 10, interval '1 hour') then
    return jsonb_build_object('error', 'rate_limited');
  end if;
  if not lisany_check_password(p_old) then return jsonb_build_object('error', 'bad_credentials'); end if;
  if lisany_password_error(p_new) is not null then
    return jsonb_build_object('error', lisany_password_error(p_new));
  end if;
  update auth.users set encrypted_password = extensions.crypt(p_new, extensions.gen_salt('bf', 10)),
    updated_at = now() where id = auth.uid();
  return jsonb_build_object('ok', true);
end $$;

-- Yeni bərpa kodu: gizli e-poçt dəyişir, köhnə kod dərhal işləməz olur.
create function public.lisany_new_recovery_code(p_password text) returns jsonb
language plpgsql volatile security definer set search_path = public, extensions, pg_temp as $$
declare
  uid uuid := auth.uid();
  code text := lisany_random_code(24);
  mail text := lisany_recovery_email(code);
begin
  if uid is null then return jsonb_build_object('error', 'no_account'); end if;
  if not lisany_rate_hit('pw:' || uid, 10, interval '1 hour') then
    return jsonb_build_object('error', 'rate_limited');
  end if;
  if not lisany_check_password(p_password) then return jsonb_build_object('error', 'bad_credentials'); end if;
  if not exists (select 1 from auth.users where id = uid and lisany_is_app_email(email)) then
    return jsonb_build_object('error', 'no_account');
  end if;
  update auth.users set email = mail, updated_at = now() where id = uid;
  update auth.identities set identity_data = identity_data || jsonb_build_object('email', mail), updated_at = now()
  where user_id = uid and provider = 'email';
  return jsonb_build_object('recovery_code', lisany_format_code(code));
end $$;

-- Hesabı silir: auth.users → hesab, dostluqlar, passkey-lər, sessiyalar (cascade).
create function public.lisany_delete_account(p_password text) returns jsonb
language plpgsql volatile security definer set search_path = public, pg_temp as $$
declare uid uuid := auth.uid();
begin
  if uid is null then return jsonb_build_object('error', 'no_account'); end if;
  if not lisany_rate_hit('pw:' || uid, 10, interval '1 hour') then
    return jsonb_build_object('error', 'rate_limited');
  end if;
  if not lisany_check_password(p_password) then return jsonb_build_object('error', 'bad_credentials'); end if;
  if exists (select 1 from lisany_admins where user_id = uid) then
    return jsonb_build_object('error', 'admin_account');
  end if;
  delete from auth.users where id = uid;
  return jsonb_build_object('ok', true);
end $$;

-- ---------------------------------------------------------------- RPC: paylaşma

create function public.lisany_profile(p_username text) returns jsonb
language plpgsql volatile security definer set search_path = public, pg_temp as $$
declare
  me lisany_accounts := lisany_my_account();
  a lisany_accounts;
  friends boolean;
  is_me boolean;
begin
  select * into a from lisany_accounts where username = lower(trim(coalesce(p_username, '')));
  if a.user_id is null then return jsonb_build_object('error', 'not_found'); end if;
  is_me := coalesce(me.user_id = a.user_id, false);
  friends := me.user_id is not null and lisany_are_friends(me.user_id, a.user_id);
  -- ⚠️ me null ola bilər — müqayisələr coalesce ilə (NULL `not (…)` şərtini keçirdi).
  if not (is_me or friends or (a.share_progress and not a.hidden)) then
    return jsonb_build_object('error', 'not_found');
  end if;
  return lisany_summary(a) || jsonb_build_object(
    'lesson_levels', coalesce(a.progress -> 'lessonLevels', '{}'::jsonb),
    'is_me', is_me,
    'is_friend', friends,
    'request_sent', me.user_id is not null and exists (
      select 1 from lisany_friend_links where from_id = me.user_id and to_id = a.user_id),
    'request_received', me.user_id is not null and exists (
      select 1 from lisany_friend_links where from_id = a.user_id and to_id = me.user_id));
end $$;

create function public.lisany_leaderboard(p_limit integer default 50) returns jsonb
language plpgsql stable security definer set search_path = public, pg_temp as $$
declare
  uid uuid := auth.uid();
  top jsonb;
  mine jsonb;
begin
  with ranked as (
    select a as acc, rank() over (order by a.lessons_done desc, a.crowns desc, a.xp desc) as place,
           row_number() over (order by a.lessons_done desc, a.crowns desc, a.xp desc, a.created_at) as rn
    from lisany_accounts a
    where a.share_progress and a.in_leaderboard and not a.hidden and a.username is not null
  )
  select coalesce(jsonb_agg(lisany_summary(r.acc) || jsonb_build_object('rank', r.place)
                            order by r.rn) filter (where r.rn <= least(greatest(p_limit, 1), 100)), '[]'),
         (array_agg(lisany_summary(r.acc) || jsonb_build_object('rank', r.place))
            filter (where (r.acc).user_id = uid))[1]
  into top, mine
  from ranked r;
  return jsonb_build_object('top', top, 'me', mine);
end $$;

create function public.lisany_friends() returns jsonb
language plpgsql volatile security definer set search_path = public, pg_temp as $$
declare me lisany_accounts := lisany_my_account();
begin
  if me.user_id is null then return jsonb_build_object('error', 'no_account'); end if;
  return jsonb_build_object(
    'friends', coalesce((
      select jsonb_agg(lisany_summary(a) order by a.lessons_done desc, a.xp desc)
      from lisany_accounts a
      where a.username is not null and lisany_are_friends(me.user_id, a.user_id)), '[]'),
    'incoming', coalesce((
      select jsonb_agg(a.username order by l.created_at desc)
      from lisany_friend_links l join lisany_accounts a on a.user_id = l.from_id
      where l.to_id = me.user_id and a.username is not null
        and not exists (select 1 from lisany_friend_links b where b.from_id = me.user_id and b.to_id = a.user_id)), '[]'),
    'outgoing', coalesce((
      select jsonb_agg(a.username order by l.created_at desc)
      from lisany_friend_links l join lisany_accounts a on a.user_id = l.to_id
      where l.from_id = me.user_id and a.username is not null
        and not exists (select 1 from lisany_friend_links b where b.from_id = a.user_id and b.to_id = me.user_id)), '[]'));
end $$;

create function public.lisany_friend_add(p_username text) returns jsonb
language plpgsql volatile security definer set search_path = public, pg_temp as $$
declare
  me lisany_accounts := lisany_my_account();
  a lisany_accounts;
begin
  if me.user_id is null then return jsonb_build_object('error', 'no_account'); end if;
  if me.username is null then return jsonb_build_object('error', 'need_username'); end if;
  select * into a from lisany_accounts where username = lower(trim(coalesce(p_username, '')));
  if a.user_id is null then return jsonb_build_object('error', 'not_found'); end if;
  if a.user_id = me.user_id then return jsonb_build_object('error', 'self'); end if;
  if not lisany_rate_hit('friend:' || me.user_id, 50, interval '1 day') then
    return jsonb_build_object('error', 'rate_limited');
  end if;
  if (select count(*) from lisany_friend_links where from_id = me.user_id) >= 200 then
    return jsonb_build_object('error', 'limit');
  end if;
  insert into lisany_friend_links (from_id, to_id) values (me.user_id, a.user_id) on conflict do nothing;
  return jsonb_build_object('status',
    case when lisany_are_friends(me.user_id, a.user_id) then 'friends' else 'requested' end);
end $$;

create function public.lisany_friend_remove(p_username text) returns jsonb
language plpgsql volatile security definer set search_path = public, pg_temp as $$
declare
  me lisany_accounts := lisany_my_account();
  a lisany_accounts;
begin
  if me.user_id is null then return jsonb_build_object('error', 'no_account'); end if;
  select * into a from lisany_accounts where username = lower(trim(coalesce(p_username, '')));
  if a.user_id is null then return jsonb_build_object('error', 'not_found'); end if;
  delete from lisany_friend_links
  where (from_id = me.user_id and to_id = a.user_id) or (from_id = a.user_id and to_id = me.user_id);
  return jsonb_build_object('ok', true);
end $$;

-- ---------------------------------------------------------------- icazələr

do $$
declare f record;
begin
  for f in select p.oid::regprocedure as sig, p.proname from pg_proc p
           join pg_namespace n on n.oid = p.pronamespace
           where n.nspname = 'public' and p.proname like 'lisany\_%'
             and p.proname not in ('lisany_releases_touch', 'lisany_update_policy_touch')
  loop
    execute format('revoke all on function %s from public, anon, authenticated', f.sig);
    if f.proname in ('lisany_me', 'lisany_save_progress', 'lisany_update_profile', 'lisany_change_password',
                     'lisany_new_recovery_code', 'lisany_delete_account', 'lisany_friends',
                     'lisany_friend_add', 'lisany_friend_remove') then
      execute format('grant execute on function %s to authenticated', f.sig);
    elsif f.proname in ('lisany_profile', 'lisany_leaderboard') then
      execute format('grant execute on function %s to anon, authenticated', f.sig);
    end if;
  end loop;
end $$;

grant execute on function public.lisany_before_user_created(jsonb) to supabase_auth_admin;
grant usage on schema public to supabase_auth_admin;
