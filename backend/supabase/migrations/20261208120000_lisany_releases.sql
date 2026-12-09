-- Lisany — APK buraxılışları və yeniləmə siyasəti.
--
-- Lisany-nin öz Supabase stack-ı üçündür (Oracle, /opt/lisany, ayrı domen); AnaMuslim-in
-- `app_releases` cədvəli və `apk` bucket-i ilə heç bir əlaqəsi yoxdur. `lisany_` prefiksi
-- gələcəkdə başqa cədvəllərlə qarışmasın deyə.
--
-- Model:
--   lisany_releases       — hər build bir sətir (tarixçə). draft → published → (halted).
--                           App yalnız `published` sətirləri görür; ən böyük version_code qalib gəlir,
--                           amma rollout_percent-ə görə istifadəçi ondan əvvəlkini də ala bilər.
--   lisany_update_policy  — platforma başına bir sətir: min_supported_version_code-dan aşağı
--                           build-lər məcburi yenilənir (bloklayan ekran).
--   lisany_admins         — admin = auth.users-dəki istifadəçi; yoxlama yalnız serverdə (RLS).
--   storage `lisany-apk`  — public oxu, yazma yalnız admin. Fayl adı versiya nömrəli və dəyişməzdir:
--                           android/lisany-<versionCode>.apk — keş problemi yoxdur.

-- ---------------------------------------------------------------- admins
create table public.lisany_admins (
  user_id  uuid primary key references auth.users (id) on delete cascade,
  added_at timestamptz not null default now()
);
alter table public.lisany_admins enable row level security;

-- Admin öz sətrini görə bilir (panel "admin deyilsən" desin deyə). Siyahını dəyişmək yalnız SQL ilə.
create policy lisany_admins_self_read on public.lisany_admins
  for select to authenticated
  using (user_id = (select auth.uid()));

create function public.is_lisany_admin()
returns boolean
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select exists (select 1 from public.lisany_admins where user_id = auth.uid());
$$;
revoke execute on function public.is_lisany_admin() from public, anon;
grant execute on function public.is_lisany_admin() to authenticated;

-- ---------------------------------------------------------------- releases
create table public.lisany_releases (
  id              bigint generated always as identity primary key,
  platform        text not null default 'android_apk' check (platform = 'android_apk'),
  version_code    integer not null check (version_code > 0),
  version_name    text not null check (length(version_name) between 1 and 32),
  apk_path        text not null check (apk_path ~ '^android/[A-Za-z0-9._+-]+\.apk$'),
  apk_size        bigint not null check (apk_size > 0),
  apk_sha256      text not null check (apk_sha256 ~ '^[0-9a-f]{64}$'),
  -- İmza sertifikatının SHA-256-ı (admin paneli APK-dan oxuyur). Açar dəyişsə yeniləmə
  -- cihazda rədd edilir — panel fərqli açarla dərc etməyə qoymur.
  signer_sha256   text check (signer_sha256 is null or signer_sha256 ~ '^[0-9a-f]{64}$'),
  min_sdk         integer not null default 24 check (min_sdk >= 21),
  -- ["Yeni dərslər: Kitab 2", "Səs düzəlişləri"] — sətirlər, Azərbaycanca.
  release_notes   jsonb not null default '[]'::jsonb check (jsonb_typeof(release_notes) = 'array'),
  status          text not null default 'draft' check (status in ('draft', 'published', 'halted')),
  rollout_percent integer not null default 100 check (rollout_percent between 0 and 100),
  published_at    timestamptz,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  created_by      uuid default auth.uid() references auth.users (id) on delete set null,
  unique (platform, version_code),
  -- NULL-da keçməsin deyə case … else false (CLAUDE.md, Supabase tələləri).
  constraint lisany_releases_published_at check (
    case when status = 'draft' then true
         when published_at is not null then true
         else false end
  )
);
alter table public.lisany_releases enable row level security;

create function public.lisany_releases_touch()
returns trigger
language plpgsql
set search_path = public, pg_temp
as $$
begin
  new.updated_at := now();
  if new.status = 'published' and new.published_at is null then
    new.published_at := now();
  end if;
  return new;
end;
$$;
revoke execute on function public.lisany_releases_touch() from public, anon, authenticated;

create trigger lisany_releases_touch
  before insert or update on public.lisany_releases
  for each row execute function public.lisany_releases_touch();

-- Hamı yalnız dərc olunmuşları görür; admin hamısını (iki ayrı siyasət — anon funksiyanı çağıra bilmir).
create policy lisany_releases_public_read on public.lisany_releases
  for select to anon, authenticated
  using (status = 'published');
create policy lisany_releases_admin_read on public.lisany_releases
  for select to authenticated
  using ((select public.is_lisany_admin()));
create policy lisany_releases_admin_insert on public.lisany_releases
  for insert to authenticated
  with check ((select public.is_lisany_admin()));
create policy lisany_releases_admin_update on public.lisany_releases
  for update to authenticated
  using ((select public.is_lisany_admin()))
  with check ((select public.is_lisany_admin()));
-- Yalnız qaralama silinir; dərc olunmuşu "halted" et — tarixçə qalsın.
create policy lisany_releases_admin_delete on public.lisany_releases
  for delete to authenticated
  using ((select public.is_lisany_admin()) and status = 'draft');

create index lisany_releases_published_idx
  on public.lisany_releases (platform, version_code desc)
  where status = 'published';

-- ---------------------------------------------------------------- policy
create table public.lisany_update_policy (
  platform                   text primary key check (platform = 'android_apk'),
  min_supported_version_code integer not null default 0 check (min_supported_version_code >= 0),
  -- Məcburi yeniləmə ekranındakı izah (boşdursa standart mətn).
  message                    text check (message is null or length(message) <= 500),
  updated_at                 timestamptz not null default now()
);
alter table public.lisany_update_policy enable row level security;

create function public.lisany_update_policy_touch()
returns trigger
language plpgsql
set search_path = public, pg_temp
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;
revoke execute on function public.lisany_update_policy_touch() from public, anon, authenticated;

create trigger lisany_update_policy_touch
  before update on public.lisany_update_policy
  for each row execute function public.lisany_update_policy_touch();

create policy lisany_update_policy_read on public.lisany_update_policy
  for select to anon, authenticated
  using (true);
create policy lisany_update_policy_admin_update on public.lisany_update_policy
  for update to authenticated
  using ((select public.is_lisany_admin()))
  with check ((select public.is_lisany_admin()));

insert into public.lisany_update_policy (platform) values ('android_apk');

-- Lazımsız hüquqları geri al: anon yalnız oxuyur, admin yazısı RLS ilə authenticated-dən keçir.
revoke all on public.lisany_admins, public.lisany_releases, public.lisany_update_policy from anon;
grant select on public.lisany_releases, public.lisany_update_policy to anon;
revoke insert, update, delete, truncate, references, trigger on public.lisany_admins from authenticated;
revoke insert, update, delete, truncate, references, trigger on public.lisany_update_policy from authenticated;
grant update on public.lisany_update_policy to authenticated;
revoke truncate, references, trigger on public.lisany_releases from authenticated;

-- ---------------------------------------------------------------- storage
-- 250 MB. Self-host-da storage-ın ümumi FILE_SIZE_LIMIT-i (docker env) də ≥ bu qədər olmalıdır,
-- yoxsa bucket həddi işləmir. Supabase Cloud pulsuz planında fayl həddi 50 MB-dır — APK sığmır.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('lisany-apk', 'lisany-apk', true, 262144000, array['application/vnd.android.package-archive'])
on conflict (id) do update
  set public = excluded.public,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

create policy lisany_apk_admin_read on storage.objects
  for select to authenticated
  using (bucket_id = 'lisany-apk' and (select public.is_lisany_admin()));
create policy lisany_apk_admin_insert on storage.objects
  for insert to authenticated
  with check (bucket_id = 'lisany-apk' and (select public.is_lisany_admin()));
create policy lisany_apk_admin_update on storage.objects
  for update to authenticated
  using (bucket_id = 'lisany-apk' and (select public.is_lisany_admin()))
  with check (bucket_id = 'lisany-apk' and (select public.is_lisany_admin()));
create policy lisany_apk_admin_delete on storage.objects
  for delete to authenticated
  using (bucket_id = 'lisany-apk' and (select public.is_lisany_admin()));
