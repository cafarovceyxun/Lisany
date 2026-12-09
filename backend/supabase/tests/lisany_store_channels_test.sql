-- Mağaza kanalları (20261209150000_lisany_store_channels.sql). Tranzaksiya içində işlət, sonda rollback:
--   (echo 'begin;'; cat tests/lisany_store_channels_test.sql; echo 'rollback;') | psql ...
-- Miqrasiya hələ tətbiq olunmayıbsa, əvvəl onu da eyni tranzaksiyaya qoş.
do $$
declare
  ok boolean;
begin
  -- 1. Mağaza sətri apk_* olmadan yazılır.
  insert into public.lisany_releases (platform, version_code, version_name, status)
  values ('ios', 900001, '9.0.0', 'published');
  insert into public.lisany_releases (platform, version_code, version_name, status)
  values ('android_play', 900001, '9.0.0', 'draft');

  -- 2. Mağaza sətrinə apk_* yazmaq olmaz.
  begin
    insert into public.lisany_releases (platform, version_code, version_name, apk_path, apk_size, apk_sha256)
    values ('ios', 900002, '9.0.1', 'android/x.apk', 1, repeat('a', 64));
    raise exception 'FAIL: ios sətrinə apk_path yazıldı';
  exception when check_violation then null;
  end;

  -- 3. APK sətri apk_* olmadan yazılmır (NULL-da keçməsin).
  begin
    insert into public.lisany_releases (platform, version_code, version_name)
    values ('android_apk', 900003, '9.0.2');
    raise exception 'FAIL: apk sətri faylsız yazıldı';
  exception when check_violation then null;
  end;

  -- 4. Naməlum platforma.
  begin
    insert into public.lisany_releases (platform, version_code, version_name)
    values ('windows', 900004, '9.0.3');
    raise exception 'FAIL: naməlum platforma qəbul olundu';
  exception when check_violation then null;
  end;

  -- 5. Siyasət sətirləri: üç platforma, Play linki hazırdır, iOS boşdur.
  select count(*) = 3 into ok from public.lisany_update_policy
   where platform in ('android_apk', 'android_play', 'ios');
  if not ok then raise exception 'FAIL: policy sətirləri 3 deyil'; end if;
  select store_url like 'https://play.google.com/%' into ok from public.lisany_update_policy where platform = 'android_play';
  if not coalesce(ok, false) then raise exception 'FAIL: Play linki yoxdur'; end if;

  -- 6. store_url yalnız https.
  begin
    update public.lisany_update_policy set store_url = 'http://x.test' where platform = 'ios';
    raise exception 'FAIL: http store_url qəbul olundu';
  exception when check_violation then null;
  end;
  begin
    update public.lisany_update_policy set store_url = 'https://a b' where platform = 'ios';
    raise exception 'FAIL: boşluqlu store_url qəbul olundu';
  exception when check_violation then null;
  end;

  raise notice 'lisany_store_channels: OK';
end $$;

-- 7. anon yalnız dərc olunmuşu görür (RLS) və store_url-i oxuya bilir.
set local role anon;
do $$
declare n int; u text;
begin
  select count(*) into n from public.lisany_releases where version_code = 900001;
  if n <> 1 then raise exception 'FAIL: anon % sətir gördü (1 gözlənirdi)', n; end if;
  select store_url into u from public.lisany_update_policy where platform = 'android_play';
  if u is null then raise exception 'FAIL: anon store_url-i oxumadı'; end if;
  begin
    update public.lisany_update_policy set store_url = 'https://evil.test' where platform = 'ios';
    raise exception 'FAIL: anon siyasəti dəyişdi';
  exception when insufficient_privilege then null;
  end;
  raise notice 'lisany_store_channels (anon): OK';
end $$;
reset role;
