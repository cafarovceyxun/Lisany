-- Lisany hesabları (2026-12-08). Hesab istəyə bağlıdır; app hesabsız da tam işləyir.
--
-- Giriş: server təsadüfi AÇAR (20 simvol, ~100 bit) yaradır — açar = hesab. Qeydiyyatda PAROL
-- seçilir: o, açarı yeniləmək / itəndə yenisini almaq üçündür. Açar itsə:
--   istifadəçi adı + parol  və ya  bərpa kodu (24 simvol) + parol  →  yeni açar (köhnəsi ölür).
-- Paylaşma: istifadəçi adı seçən və "paylaş"ı açan istifadəçinin irəliləyişi adı ilə görünür,
-- ümumi reytinqdə çıxır (ayrıca söndürmək olar); dostlar (qarşılıqlı əlavə) bir-birini həmişə görür.
--
-- GoTrue (auth.users) işlədilmir: cədvəllərə anon/authenticated-in BİRBAŞA girişi yoxdur, hər şey
-- `security definer` RPC-lərdən keçir və açar hər çağırışda yoxlanır. Açar və bərpa kodu sha256 ilə
-- (yüksək entropiya — yavaş hash lazım deyil), parol bcrypt ilə saxlanır.
-- Parol səhvi sayılır və hesab müvəqqəti kilidlənir; IP üzrə limitlər `lisany_rate`-dədir.
-- Diqqət: kilid/sayğac yazılan funksiyalar xəta ATMIR (exception yazını geri qaytarardı) —
-- `{"error": "..."}` qaytarır.

create extension if not exists pgcrypto with schema extensions;

-- ---------------------------------------------------------------- cədvəllər

create table public.lisany_accounts (
  id uuid primary key default gen_random_uuid(),
  key_hash bytea not null unique,
  recovery_hash bytea not null unique,
  password_hash text not null,
  username text unique
    check (username ~ '^[a-z0-9][a-z0-9_.]{2,19}$' and username !~ '\.\.' and username !~ '\.$'),
  share_progress boolean not null default false,
  in_leaderboard boolean not null default true,
  hidden boolean not null default false,          -- moderasiya (admin): reytinqdən/axtarışdan gizli
  progress jsonb not null default '{}'::jsonb,
  progress_rev integer not null default 0,
  lessons_done integer not null default 0,
  crowns integer not null default 0,
  xp integer not null default 0,
  streak integer not null default 0,
  last_study_day date,
  failed_attempts integer not null default 0,
  locked_until timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  last_seen_at timestamptz not null default now(),
  check (jsonb_typeof(progress) = 'object')
);
create index lisany_accounts_board on public.lisany_accounts
  (lessons_done desc, crowns desc, xp desc, created_at)
  where share_progress and in_leaderboard and not hidden and username is not null;

-- Dostluq: A→B sorğudur; həm A→B, həm B→A varsa dostdurlar.
create table public.lisany_friend_links (
  from_id uuid not null references public.lisany_accounts(id) on delete cascade,
  to_id uuid not null references public.lisany_accounts(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (from_id, to_id),
  check (from_id <> to_id)
);
create index lisany_friend_links_to on public.lisany_friend_links (to_id);

create table public.lisany_rate (
  bucket text not null,
  window_start timestamptz not null,
  hits integer not null default 0,
  primary key (bucket, window_start)
);

alter table public.lisany_accounts enable row level security;
alter table public.lisany_friend_links enable row level security;
alter table public.lisany_rate enable row level security;
revoke all on public.lisany_accounts, public.lisany_friend_links, public.lisany_rate
  from public, anon, authenticated;

-- Admin (lisany_admins) moderasiya üçün yalnız açıq sütunları görür və `hidden`-i dəyişir.
grant select (id, username, share_progress, in_leaderboard, hidden, lessons_done, crowns, xp, streak,
              last_study_day, created_at, last_seen_at) on public.lisany_accounts to authenticated;
grant update (hidden) on public.lisany_accounts to authenticated;
create policy lisany_accounts_admin_read on public.lisany_accounts
  for select to authenticated using (public.is_lisany_admin());
create policy lisany_accounts_admin_hide on public.lisany_accounts
  for update to authenticated using (public.is_lisany_admin()) with check (public.is_lisany_admin());

-- ---------------------------------------------------------------- daxili köməkçilər

-- Kod normallaşdırma: böyük hərf, ayırıcılar atılır, O→0, I/L→1 (Crockford).
create function public.lisany_norm_code(p text) returns text
language sql immutable set search_path = public, pg_temp as $$
  select translate(upper(regexp_replace(coalesce(p, ''), '[^0-9A-Za-z]', '', 'g')), 'OIL', '011')
$$;

create function public.lisany_hash_code(p text) returns bytea
language sql immutable set search_path = public, extensions, pg_temp as $$
  select extensions.digest(public.lisany_norm_code(p), 'sha256')
$$;

-- n simvol Crockford base32 (256 % 32 = 0 — meylsiz).
create function public.lisany_random_code(n integer) returns text
language sql volatile set search_path = public, extensions, pg_temp as $$
  select string_agg(substr('0123456789ABCDEFGHJKMNPQRSTVWXYZ', get_byte(b, i) % 32 + 1, 1), '' order by i)
  from (select extensions.gen_random_bytes(n) as b) x, generate_series(0, n - 1) i
$$;

create function public.lisany_format_code(p text) returns text
language sql immutable set search_path = public, pg_temp as $$
  select regexp_replace(p, '(.{4})(?!$)', '\1-', 'g')
$$;

-- Müştəri IP-si: supabase-caddy X-Forwarded-For-u müştərinin ünvanı ilə ƏVƏZ edir (gələni qəbul
-- etmir), lisany-web ona güvənib saxlayır — birinci element real ünvandır.
create function public.lisany_client_ip() returns text
language sql stable set search_path = public, pg_temp as $$
  select coalesce(nullif(trim(split_part(
    (nullif(current_setting('request.headers', true), '')::json ->> 'x-forwarded-for'), ',', 1)), ''), 'unknown')
$$;

-- Pəncərə üzrə sayğac; limit aşılıbsa false.
create function public.lisany_rate_hit(p_bucket text, p_limit integer, p_window interval) returns boolean
language plpgsql volatile security definer set search_path = public, pg_temp as $$
declare
  w timestamptz := date_bin(p_window, now(), timestamptz '2026-01-01');
  n integer;
begin
  insert into lisany_rate as r (bucket, window_start, hits) values (p_bucket, w, 1)
  on conflict (bucket, window_start) do update set hits = r.hits + 1
  returning hits into n;
  if random() < 0.02 then
    delete from lisany_rate where window_start < now() - interval '2 days';
  end if;
  return n <= p_limit;
end $$;

create function public.lisany_account_by_key(p_key text) returns public.lisany_accounts
language sql stable security definer set search_path = public, pg_temp as $$
  select * from lisany_accounts
  where length(lisany_norm_code(p_key)) = 20 and key_hash = lisany_hash_code(p_key)
$$;

create function public.lisany_check_username(p text) returns text  -- xəta kodu və ya null
language sql immutable set search_path = public, pg_temp as $$
  select case
    when p is null then null
    when p !~ '^[a-z0-9][a-z0-9_.]{2,19}$' or p ~ '\.\.' or p ~ '\.$' then 'bad_username'
    when p ~ '^(admin|administrator|lisany|support|destek|moderator|mod|root|system|official|anamuslim)([._0-9].*)?$'
      then 'reserved_username'
    else null end
$$;

-- Parolu yoxlayır, səhvləri sayır və kilidləyir. null = düzgün, əks halda {"error": ...}.
-- 5 səhvdən sonra 15 dəq kilid, hər növbəti səhvdə ikiqat (ən çoxu 24 saat).
create function public.lisany_verify_password(p_id uuid, p_password text) returns jsonb
language plpgsql volatile security definer set search_path = public, extensions, pg_temp as $$
declare
  a lisany_accounts;
  lock_for interval;
begin
  select * into a from lisany_accounts where id = p_id for update;
  if a.locked_until is not null and a.locked_until > now() then
    return jsonb_build_object('error', 'locked',
      'retry_after', ceil(extract(epoch from a.locked_until - now()))::int);
  end if;
  if a.password_hash = extensions.crypt(coalesce(p_password, ''), a.password_hash) then
    if a.failed_attempts <> 0 or a.locked_until is not null then
      update lisany_accounts set failed_attempts = 0, locked_until = null where id = p_id;
    end if;
    return null;
  end if;
  if a.failed_attempts + 1 >= 5 then
    lock_for := least(interval '15 minutes' * power(2, a.failed_attempts + 1 - 5), interval '24 hours');
    update lisany_accounts set failed_attempts = a.failed_attempts + 1, locked_until = now() + lock_for
    where id = p_id;
  else
    update lisany_accounts set failed_attempts = a.failed_attempts + 1 where id = p_id;
  end if;
  return jsonb_build_object('error', 'bad_credentials');
end $$;

create function public.lisany_password_error(p text) returns text
language sql immutable set search_path = public, pg_temp as $$
  select case when p is null or length(p) < 8 then 'weak_password'
              when octet_length(p) > 72 then 'long_password' else null end
$$;

-- Baku günü (app günü cihaz vaxtı ilə sayır; Azərbaycan auditoriyası).
create function public.lisany_today() returns date
language sql stable set search_path = public, pg_temp as $$
  select (now() at time zone 'Asia/Baku')::date
$$;

-- Başqalarına göstərilən xülasə (seriya qırılıbsa 0).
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

create function public.lisany_int(p jsonb, lo integer, hi integer) returns integer
language sql immutable set search_path = public, pg_temp as $$
  select case when jsonb_typeof(p) = 'number' and (p::text) ~ '^-?\d{1,9}$'
              then greatest(lo, least(hi, (p::text)::integer)) else lo end
$$;

create function public.lisany_date(p text) returns date
language plpgsql immutable set search_path = public, pg_temp as $$
begin
  if p !~ '^\d{4}-\d{2}-\d{2}$' then return null; end if;
  return p::date;
exception when others then return null;
end $$;

-- ---------------------------------------------------------------- RPC: hesab

create function public.lisany_signup(p_password text, p_username text default null) returns jsonb
language plpgsql volatile security definer set search_path = public, extensions, pg_temp as $$
declare
  k text := lisany_random_code(20);
  r text := lisany_random_code(24);
  u text := nullif(lower(trim(p_username)), '');
  e text;
  a lisany_accounts;
begin
  if not lisany_rate_hit('signup:' || lisany_client_ip(), 5, interval '1 hour')
     or not lisany_rate_hit('signup', 300, interval '1 hour') then
    return jsonb_build_object('error', 'rate_limited');
  end if;
  e := coalesce(lisany_password_error(p_password), lisany_check_username(u));
  if e is not null then return jsonb_build_object('error', e); end if;
  begin
    insert into lisany_accounts (key_hash, recovery_hash, password_hash, username)
    values (lisany_hash_code(k), lisany_hash_code(r), extensions.crypt(p_password, extensions.gen_salt('bf', 10)), u)
    returning * into a;
  exception when unique_violation then
    return jsonb_build_object('error', 'username_taken');
  end;
  return jsonb_build_object('key', lisany_format_code(k), 'recovery_code', lisany_format_code(r),
                            'account', lisany_me_json(a));
end $$;

create function public.lisany_me(p_key text) returns jsonb
language plpgsql volatile security definer set search_path = public, pg_temp as $$
declare a lisany_accounts := lisany_account_by_key(p_key);
begin
  if a.id is null then return jsonb_build_object('error', 'bad_key'); end if;
  if a.last_seen_at < now() - interval '1 hour' then
    update lisany_accounts set last_seen_at = now() where id = a.id;
  end if;
  return jsonb_build_object('account', lisany_me_json(a));
end $$;

-- İrəliləyişi yazır. p_base_rev serverdəkinə uyğun deyilsə (başqa cihaz yazıb) yazmır, serverdəkini
-- qaytarır — app birləşdirib yenidən göndərir.
create function public.lisany_save_progress(p_key text, p_progress jsonb, p_base_rev integer) returns jsonb
language plpgsql volatile security definer set search_path = public, pg_temp as $$
declare
  a lisany_accounts := lisany_account_by_key(p_key);
  lv jsonb;
  d text;
begin
  if a.id is null then return jsonb_build_object('error', 'bad_key'); end if;
  if p_progress is null or jsonb_typeof(p_progress) <> 'object' or octet_length(p_progress::text) > 65536 then
    return jsonb_build_object('error', 'bad_progress');
  end if;
  select * into a from lisany_accounts where id = a.id for update;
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
    updated_at = now(),
    last_seen_at = now()
  where id = a.id;
  return jsonb_build_object('rev', a.progress_rev + 1);
end $$;

-- Ad və paylaşma. Hər üçü birlikdə göndərilir (app tam vəziyyəti yazır).
create function public.lisany_update_profile(p_key text, p_username text, p_share boolean, p_leaderboard boolean)
returns jsonb
language plpgsql volatile security definer set search_path = public, pg_temp as $$
declare
  a lisany_accounts := lisany_account_by_key(p_key);
  u text := nullif(lower(trim(p_username)), '');
  e text;
begin
  if a.id is null then return jsonb_build_object('error', 'bad_key'); end if;
  e := case when u is distinct from a.username then lisany_check_username(u) end;
  if e is not null then return jsonb_build_object('error', e); end if;
  if u is distinct from a.username
     and not lisany_rate_hit('rename:' || a.id, 10, interval '1 day') then
    return jsonb_build_object('error', 'rate_limited');
  end if;
  begin
    update lisany_accounts set username = u, share_progress = coalesce(p_share, false),
      in_leaderboard = coalesce(p_leaderboard, true), updated_at = now()
    where id = a.id returning * into a;
  exception when unique_violation then
    return jsonb_build_object('error', 'username_taken');
  end;
  return jsonb_build_object('account', lisany_me_json(a));
end $$;

create function public.lisany_change_password(p_key text, p_old text, p_new text) returns jsonb
language plpgsql volatile security definer set search_path = public, extensions, pg_temp as $$
declare
  a lisany_accounts := lisany_account_by_key(p_key);
  e jsonb;
begin
  if a.id is null then return jsonb_build_object('error', 'bad_key'); end if;
  e := lisany_verify_password(a.id, p_old);
  if e is not null then return e; end if;
  if lisany_password_error(p_new) is not null then
    return jsonb_build_object('error', lisany_password_error(p_new));
  end if;
  update lisany_accounts set password_hash = extensions.crypt(p_new, extensions.gen_salt('bf', 10)),
    updated_at = now() where id = a.id;
  return jsonb_build_object('ok', true);
end $$;

-- Açarı yeniləyir (oğurlanıbsa): köhnə açar dərhal ölür, başqa cihazlar çıxır.
create function public.lisany_new_key(p_key text, p_password text) returns jsonb
language plpgsql volatile security definer set search_path = public, pg_temp as $$
declare
  a lisany_accounts := lisany_account_by_key(p_key);
  e jsonb;
  k text := lisany_random_code(20);
begin
  if a.id is null then return jsonb_build_object('error', 'bad_key'); end if;
  e := lisany_verify_password(a.id, p_password);
  if e is not null then return e; end if;
  update lisany_accounts set key_hash = lisany_hash_code(k), updated_at = now() where id = a.id;
  return jsonb_build_object('key', lisany_format_code(k));
end $$;

create function public.lisany_new_recovery_code(p_key text, p_password text) returns jsonb
language plpgsql volatile security definer set search_path = public, pg_temp as $$
declare
  a lisany_accounts := lisany_account_by_key(p_key);
  e jsonb;
  r text := lisany_random_code(24);
begin
  if a.id is null then return jsonb_build_object('error', 'bad_key'); end if;
  e := lisany_verify_password(a.id, p_password);
  if e is not null then return e; end if;
  update lisany_accounts set recovery_hash = lisany_hash_code(r), updated_at = now() where id = a.id;
  return jsonb_build_object('recovery_code', lisany_format_code(r));
end $$;

-- Açar itəndə: istifadəçi adı və ya bərpa kodu + parol → yeni açar.
create function public.lisany_recover(p_login text, p_password text) returns jsonb
language plpgsql volatile security definer set search_path = public, pg_temp as $$
declare
  a lisany_accounts;
  e jsonb;
  k text := lisany_random_code(20);
  login text := trim(coalesce(p_login, ''));
begin
  if not lisany_rate_hit('recover:' || lisany_client_ip(), 20, interval '1 hour') then
    return jsonb_build_object('error', 'rate_limited');
  end if;
  -- Ad ən çoxu 20 simvoldur, bərpa kodu 24 — qarışmır.
  if length(lisany_norm_code(login)) = 24 then
    select * into a from lisany_accounts where recovery_hash = lisany_hash_code(login);
  else
    select * into a from lisany_accounts where username = lower(login);
  end if;
  if a.id is null then
    perform extensions.crypt('x', extensions.gen_salt('bf', 10));  -- vaxta görə ayırmaq olmasın
    return jsonb_build_object('error', 'bad_credentials');
  end if;
  e := lisany_verify_password(a.id, p_password);
  if e is not null then return e; end if;
  update lisany_accounts set key_hash = lisany_hash_code(k), updated_at = now(), last_seen_at = now()
  where id = a.id returning * into a;
  return jsonb_build_object('key', lisany_format_code(k), 'account', lisany_me_json(a));
end $$;

create function public.lisany_delete_account(p_key text, p_password text) returns jsonb
language plpgsql volatile security definer set search_path = public, pg_temp as $$
declare
  a lisany_accounts := lisany_account_by_key(p_key);
  e jsonb;
begin
  if a.id is null then return jsonb_build_object('error', 'bad_key'); end if;
  e := lisany_verify_password(a.id, p_password);
  if e is not null then return e; end if;
  delete from lisany_accounts where id = a.id;
  return jsonb_build_object('ok', true);
end $$;

-- ---------------------------------------------------------------- RPC: paylaşma

create function public.lisany_are_friends(x uuid, y uuid) returns boolean
language sql stable security definer set search_path = public, pg_temp as $$
  select exists (select 1 from lisany_friend_links where from_id = x and to_id = y)
     and exists (select 1 from lisany_friend_links where from_id = y and to_id = x)
$$;

-- Profil: paylaşan (və gizlədilməmiş) hər kəsə, dosta və özünə görünür. Görünmürsə "not_found".
create function public.lisany_profile(p_username text, p_key text default null) returns jsonb
language plpgsql stable security definer set search_path = public, pg_temp as $$
declare
  me lisany_accounts := case when p_key is null then null else lisany_account_by_key(p_key) end;
  a lisany_accounts;
  friends boolean;
begin
  select * into a from lisany_accounts where username = lower(trim(coalesce(p_username, '')));
  if a.id is null then return jsonb_build_object('error', 'not_found'); end if;
  friends := me.id is not null and lisany_are_friends(me.id, a.id);
  -- ⚠️ me.id null ola bilər: `me.id = a.id` NULL verir və `not (NULL or …)` şərti keçirdi.
  if not (coalesce(me.id = a.id, false) or friends or (a.share_progress and not a.hidden)) then
    return jsonb_build_object('error', 'not_found');
  end if;
  return lisany_summary(a) || jsonb_build_object(
    'lesson_levels', coalesce(a.progress -> 'lessonLevels', '{}'::jsonb),
    'is_me', me.id is not null and me.id = a.id,
    'is_friend', friends,
    'request_sent', me.id is not null and exists (
      select 1 from lisany_friend_links where from_id = me.id and to_id = a.id),
    'request_received', me.id is not null and exists (
      select 1 from lisany_friend_links where from_id = a.id and to_id = me.id));
end $$;

create function public.lisany_leaderboard(p_key text default null, p_limit integer default 50) returns jsonb
language plpgsql stable security definer set search_path = public, pg_temp as $$
declare
  me lisany_accounts := case when p_key is null then null else lisany_account_by_key(p_key) end;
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
            filter (where (r.acc).id = me.id))[1]
  into top, mine
  from ranked r;
  return jsonb_build_object('top', top, 'me', mine);
end $$;

create function public.lisany_friends(p_key text) returns jsonb
language plpgsql stable security definer set search_path = public, pg_temp as $$
declare me lisany_accounts := lisany_account_by_key(p_key);
begin
  if me.id is null then return jsonb_build_object('error', 'bad_key'); end if;
  return jsonb_build_object(
    'friends', coalesce((
      select jsonb_agg(lisany_summary(a) order by a.lessons_done desc, a.xp desc)
      from lisany_accounts a
      where a.username is not null and lisany_are_friends(me.id, a.id)), '[]'),
    'incoming', coalesce((
      select jsonb_agg(a.username order by l.created_at desc)
      from lisany_friend_links l join lisany_accounts a on a.id = l.from_id
      where l.to_id = me.id and a.username is not null
        and not exists (select 1 from lisany_friend_links b where b.from_id = me.id and b.to_id = a.id)), '[]'),
    'outgoing', coalesce((
      select jsonb_agg(a.username order by l.created_at desc)
      from lisany_friend_links l join lisany_accounts a on a.id = l.to_id
      where l.from_id = me.id and a.username is not null
        and not exists (select 1 from lisany_friend_links b where b.from_id = a.id and b.to_id = me.id)), '[]'));
end $$;

-- Sorğu göndərir; qarşı tərəf də göndəribsə dost olurlar. Dostluq üçün öz adın olmalıdır.
create function public.lisany_friend_add(p_key text, p_username text) returns jsonb
language plpgsql volatile security definer set search_path = public, pg_temp as $$
declare
  me lisany_accounts := lisany_account_by_key(p_key);
  a lisany_accounts;
begin
  if me.id is null then return jsonb_build_object('error', 'bad_key'); end if;
  if me.username is null then return jsonb_build_object('error', 'need_username'); end if;
  select * into a from lisany_accounts where username = lower(trim(coalesce(p_username, '')));
  if a.id is null then return jsonb_build_object('error', 'not_found'); end if;
  if a.id = me.id then return jsonb_build_object('error', 'self'); end if;
  if not lisany_rate_hit('friend:' || me.id, 50, interval '1 day') then
    return jsonb_build_object('error', 'rate_limited');
  end if;
  if (select count(*) from lisany_friend_links where from_id = me.id) >= 200 then
    return jsonb_build_object('error', 'limit');
  end if;
  insert into lisany_friend_links (from_id, to_id) values (me.id, a.id) on conflict do nothing;
  return jsonb_build_object('status',
    case when lisany_are_friends(me.id, a.id) then 'friends' else 'requested' end);
end $$;

-- Dostluğu, göndərilən və ya gələn sorğunu silir (hər iki istiqamət).
create function public.lisany_friend_remove(p_key text, p_username text) returns jsonb
language plpgsql volatile security definer set search_path = public, pg_temp as $$
declare
  me lisany_accounts := lisany_account_by_key(p_key);
  a lisany_accounts;
begin
  if me.id is null then return jsonb_build_object('error', 'bad_key'); end if;
  select * into a from lisany_accounts where username = lower(trim(coalesce(p_username, '')));
  if a.id is null then return jsonb_build_object('error', 'not_found'); end if;
  delete from lisany_friend_links
  where (from_id = me.id and to_id = a.id) or (from_id = a.id and to_id = me.id);
  return jsonb_build_object('ok', true);
end $$;

-- ---------------------------------------------------------------- icazələr

-- Hamısını bağla, sonra yalnız RPC-ləri aç. Köməkçilər (açarı/parolu yoxlayan, sayğac yazan)
-- RPC kimi açılmamalıdır.
do $$
declare f record;
begin
  for f in select p.oid::regprocedure as sig, p.proname from pg_proc p
           join pg_namespace n on n.oid = p.pronamespace
           where n.nspname = 'public' and p.proname like 'lisany\_%'
             and p.proname not in ('lisany_releases_touch', 'lisany_update_policy_touch')
  loop
    execute format('revoke all on function %s from public, anon, authenticated', f.sig);
    if f.proname in ('lisany_signup', 'lisany_me', 'lisany_save_progress', 'lisany_update_profile',
                     'lisany_change_password', 'lisany_new_key', 'lisany_new_recovery_code',
                     'lisany_recover', 'lisany_delete_account', 'lisany_profile',
                     'lisany_leaderboard', 'lisany_friends', 'lisany_friend_add', 'lisany_friend_remove') then
      execute format('grant execute on function %s to anon, authenticated', f.sig);
    end if;
  end loop;
end $$;
