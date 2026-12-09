-- Lisany uçdan-uca şifrələmə (2026-12-08).
--
-- İrəliləyiş (dərslər, səhvlər, gündəlik fəaliyyət, təkrar tarixçəsi) telefonda AES-256-GCM ilə
-- şifrələnir; server yalnız `progress_enc`-i (şifrəli mətn) saxlayır və OXUYA BİLMİR.
-- Açıq qalanlar yalnız reytinq/dostlar üçün lazım olan rəqəmlərdir (`p_summary`):
-- dərs sayı, tac sayı, XP, seriya, son oxuma günü, dərs səviyyələri (dost profili).
--
-- Açarlar (app: lib/data/account/vault.dart):
--   key_wrap    — məlumat açarı, paroldan Argon2id ilə törəyən açarla bağlanıb (server parolu bilmir:
--                 GoTrue-da yalnız bcrypt hash-i var). Yeni telefonda parol bir dəfə soruşulur.
--   public_key  — X25519 açıq açarı (müəllim modu: şagird müəllimə nüsxəni bununla şifrələyir).
--   private_enc — X25519 gizli açarı, məlumat açarı ilə şifrəli.
-- Köhnə açıq `progress` sütunu ilk şifrəli yazıda boşaldılır.

alter table public.lisany_accounts
  add column progress_enc text check (progress_enc is null or length(progress_enc) <= 120000),
  add column key_wrap jsonb check (key_wrap is null or (jsonb_typeof(key_wrap) = 'object'
                                   and octet_length(key_wrap::text) <= 2048)),
  add column public_key text check (public_key is null or public_key ~ '^[A-Za-z0-9+/]{43}=$'),
  add column private_enc text check (private_enc is null or length(private_enc) <= 512),
  add column lesson_levels jsonb not null default '{}'::jsonb
    check (jsonb_typeof(lesson_levels) = 'object' and octet_length(lesson_levels::text) <= 8192);

-- Admin panelində progress_enc/key_wrap-a ehtiyac yoxdur; açıq açar və səviyyələr reytinq kimi açıqdır.
grant select (lesson_levels, public_key) on public.lisany_accounts to authenticated;

update public.lisany_accounts set lesson_levels = case
  when jsonb_typeof(progress -> 'lessonLevels') = 'object' then progress -> 'lessonLevels' else '{}' end;

drop function public.lisany_save_progress(jsonb, integer);
drop function public.lisany_change_password(text, text);
create or replace function public.lisany_me_json(a public.lisany_accounts) returns jsonb
language sql stable set search_path = public, pg_temp as $$
  select jsonb_build_object(
    'username', a.username,
    'share_progress', a.share_progress,
    'in_leaderboard', a.in_leaderboard,
    'hidden', a.hidden,
    'created_at', a.created_at,
    'progress', a.progress,            -- köhnə (şifrəsiz) hesablar üçün, ilk şifrəli yazıda boşalır
    'progress_enc', a.progress_enc,
    'key_wrap', a.key_wrap,
    'public_key', a.public_key,
    'private_enc', a.private_enc,
    'rev', a.progress_rev)
$$;

-- Dərs səviyyələrini təmizləyir: yalnız "rəqəm": 1..9.
create function public.lisany_clean_levels(p jsonb) returns jsonb
language sql immutable set search_path = public, pg_temp as $$
  select coalesce(jsonb_object_agg(key, lisany_int(value, 1, 9)), '{}'::jsonb)
  from jsonb_each(case when jsonb_typeof(p) = 'object' then p else '{}' end)
  where key ~ '^\d{1,4}$' and jsonb_typeof(value) = 'number'
$$;

-- Açarları ilk dəfə qoyur (qeydiyyat və ya köhnə hesab). Parol yoxlanır ki, səhv parolla bağlanmış
-- açar hesabı kilidləməsin. Açar artıq varsa dəyişmir (parol dəyişəndə lisany_change_password).
create function public.lisany_set_keys(p_password text, p_key_wrap jsonb, p_public_key text,
                                       p_private_enc text) returns jsonb
language plpgsql volatile security definer set search_path = public, pg_temp as $$
declare a lisany_accounts := lisany_my_account();
begin
  if a.user_id is null then return jsonb_build_object('error', 'no_account'); end if;
  if a.key_wrap is not null then return jsonb_build_object('error', 'keys_exist'); end if;
  if not lisany_rate_hit('pw:' || a.user_id, 10, interval '1 hour') then
    return jsonb_build_object('error', 'rate_limited');
  end if;
  if not lisany_check_password(p_password) then return jsonb_build_object('error', 'bad_credentials'); end if;
  if p_key_wrap is null or jsonb_typeof(p_key_wrap) <> 'object' or p_public_key is null
     or p_private_enc is null then
    return jsonb_build_object('error', 'bad_keys');
  end if;
  begin
    update lisany_accounts set key_wrap = p_key_wrap, public_key = p_public_key, private_enc = p_private_enc,
      updated_at = now() where user_id = a.user_id;
  exception when check_violation then
    return jsonb_build_object('error', 'bad_keys');
  end;
  return jsonb_build_object('ok', true);
end $$;

-- Şifrəli irəliləyiş + açıq xülasə (reytinq). `rev` uyğun deyilsə conflict + serverdəki.
create function public.lisany_save_progress(p_progress_enc text, p_summary jsonb, p_base_rev integer)
returns jsonb
language plpgsql volatile security definer set search_path = public, pg_temp as $$
declare
  a lisany_accounts := lisany_my_account();
  d text;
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
  d := p_summary ->> 'lastStudyDay';
  update lisany_accounts set
    progress_enc = p_progress_enc,
    progress = '{}'::jsonb,
    progress_rev = a.progress_rev + 1,
    lessons_done = lisany_int(p_summary -> 'lessonsDone', 0, 10000),
    crowns = lisany_int(p_summary -> 'crowns', 0, 10000),
    xp = lisany_int(p_summary -> 'xp', 0, 100000000),
    streak = lisany_int(p_summary -> 'streak', 0, 100000),
    last_study_day = case when lisany_date(d) <= lisany_today() + 1 then lisany_date(d) end,
    lesson_levels = lisany_clean_levels(p_summary -> 'lessonLevels'),
    updated_at = now()
  where user_id = a.user_id;
  return jsonb_build_object('rev', a.progress_rev + 1);
end $$;

-- Parolu dəyişir. Açar varsa yeni parolla bağlanmış açar (app köhnə açarı telefonda açıb yenidən
-- bağlayır) eyni tranzaksiyada yazılır — yoxsa yeni telefonda irəliləyiş açılmazdı.
create function public.lisany_change_password(p_old text, p_new text, p_key_wrap jsonb) returns jsonb
language plpgsql volatile security definer set search_path = public, extensions, pg_temp as $$
declare a lisany_accounts := lisany_my_account();
begin
  if a.user_id is null then return jsonb_build_object('error', 'no_account'); end if;
  if not lisany_rate_hit('pw:' || a.user_id, 10, interval '1 hour') then
    return jsonb_build_object('error', 'rate_limited');
  end if;
  if not lisany_check_password(p_old) then return jsonb_build_object('error', 'bad_credentials'); end if;
  if lisany_password_error(p_new) is not null then
    return jsonb_build_object('error', lisany_password_error(p_new));
  end if;
  if a.key_wrap is not null and (p_key_wrap is null or jsonb_typeof(p_key_wrap) <> 'object') then
    return jsonb_build_object('error', 'bad_keys');
  end if;
  update auth.users set encrypted_password = extensions.crypt(p_new, extensions.gen_salt('bf', 10)),
    updated_at = now() where id = a.user_id;
  if a.key_wrap is not null then
    update lisany_accounts set key_wrap = p_key_wrap, updated_at = now() where user_id = a.user_id;
  end if;
  return jsonb_build_object('ok', true);
end $$;

-- Dost profili: səviyyələr artıq açıq `lesson_levels` sütunundandır (progress şifrəlidir).
create or replace function public.lisany_profile(p_username text) returns jsonb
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
    'lesson_levels', a.lesson_levels,
    'is_me', is_me,
    'is_friend', friends,
    'request_sent', me.user_id is not null and exists (
      select 1 from lisany_friend_links where from_id = me.user_id and to_id = a.user_id),
    'request_received', me.user_id is not null and exists (
      select 1 from lisany_friend_links where from_id = a.user_id and to_id = me.user_id));
end $$;

-- ---------------------------------------------------------------- icazələr

do $$
declare f record;
begin
  for f in select p.oid::regprocedure as sig, p.proname from pg_proc p
           join pg_namespace n on n.oid = p.pronamespace
           where n.nspname = 'public' and p.proname in (
             'lisany_me_json', 'lisany_clean_levels', 'lisany_set_keys', 'lisany_save_progress',
             'lisany_change_password', 'lisany_profile')
  loop
    execute format('revoke all on function %s from public, anon, authenticated', f.sig);
    if f.proname in ('lisany_set_keys', 'lisany_save_progress', 'lisany_change_password') then
      execute format('grant execute on function %s to authenticated', f.sig);
    elsif f.proname = 'lisany_profile' then
      execute format('grant execute on function %s to anon, authenticated', f.sig);
    end if;
  end loop;
end $$;
