-- Lisany — yeniləmə kanalları: APK (özü yenilənir) + Google Play + App Store.
--
-- Əvvəl `lisany_releases`/`lisany_update_policy` yalnız `android_apk` idi. Mağaza build-ləri də eyni
-- cədvəldən versiyanı oxuyur, amma faylı mağaza verir — app istifadəçini mağaza səhifəsinə göndərir:
--   android_apk  — APK bucket-dədir, app özü endirib quraşdırır (apk_* sütunları məcburidir)
--   android_play — Google Play build-i (`--dart-define=LISANY_CHANNEL=play`), apk_* boşdur
--   ios          — App Store build-i, version_code = CFBundleVersion (pubspec-dəki +N), apk_* boşdur
-- Mağaza sətrini admin mağaza yeniləməni istifadəçilərə buraxandan SONRA dərc edir — yoxsa app
-- hələ mağazada olmayan versiyanı təklif edər. Mərhələli paylamanı mağaza özü edir (rollout 100).
-- `store_url` (policy) boşdursa app mağaza kanalında yeniləmə təklif etmir (düymə işləməz).

alter table public.lisany_releases drop constraint lisany_releases_platform_check;
alter table public.lisany_releases add constraint lisany_releases_platform_check
  check (platform in ('android_apk', 'android_play', 'ios'));

alter table public.lisany_releases alter column apk_path drop not null;
alter table public.lisany_releases alter column apk_size drop not null;
alter table public.lisany_releases alter column apk_sha256 drop not null;

-- NULL-da keçməsin deyə case … else false (CLAUDE.md, Supabase tələləri).
alter table public.lisany_releases add constraint lisany_releases_apk_fields check (
  case when platform = 'android_apk'
         then apk_path is not null and apk_size is not null and apk_sha256 is not null
       when platform in ('android_play', 'ios')
         then apk_path is null and apk_size is null and apk_sha256 is null and signer_sha256 is null
       else false end
);

alter table public.lisany_update_policy drop constraint lisany_update_policy_platform_check;
alter table public.lisany_update_policy add constraint lisany_update_policy_platform_check
  check (platform in ('android_apk', 'android_play', 'ios'));

alter table public.lisany_update_policy add column store_url text
  check (store_url is null or store_url ~ '^https://[^\s]+$');

insert into public.lisany_update_policy (platform, store_url) values
  ('android_play', 'https://play.google.com/store/apps/details?id=com.cafarovceyxun.lisany'),
  -- App Store id-si App Store Connect-də app yaranandan sonra məlum olur — admin panelində yazılır.
  ('ios', null)
on conflict (platform) do nothing;
