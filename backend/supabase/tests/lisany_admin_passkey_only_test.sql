-- Admin yalnız passkey sessiyası ilə (20261209170000_lisany_admin_passkey_only.sql). Tranzaksiyada, sonda rollback:
--   (echo 'begin;'; cat tests/lisany_admin_passkey_only_test.sql; echo 'rollback;') | psql ...
do $$
declare
  uid uuid := gen_random_uuid();
  vid uuid := gen_random_uuid(); -- moderasiya olunan app hesabı
  ok boolean;
  n int;
begin
  insert into auth.users (id, email, aud, role) values (uid, 'passkey-test@example.invalid', 'authenticated', 'authenticated');
  insert into public.lisany_admins (user_id) values (uid);
  insert into auth.users (id, email, aud, role) values (vid, 'moder-test@example.invalid', 'authenticated', 'authenticated');
  insert into public.lisany_accounts (user_id, username) values (vid, 'moder_test');
  perform set_config('role', 'authenticated', true);

  -- 1. Parol sessiyası: admin siyahısındadır, amma admin deyil.
  perform set_config('request.jwt.claims', json_build_object('sub', uid, 'role', 'authenticated',
    'amr', json_build_array(json_build_object('method', 'password', 'timestamp', 1)))::text, true);
  if public.is_lisany_admin() then raise exception 'FAIL: parol sessiyası admin sayıldı'; end if;
  update public.lisany_update_policy set message = 'x' where platform = 'android_apk';
  get diagnostics n = row_count;
  if n <> 0 then raise exception 'FAIL: parol sessiyası siyasəti dəyişdi'; end if;
  update public.lisany_accounts set hidden = true where user_id = vid;
  get diagnostics n = row_count;
  if n <> 0 then raise exception 'FAIL: parol sessiyası hesabı gizlətdi'; end if;

  -- 2. amr yoxdur / null — admin deyil (NULL-da keçməsin).
  perform set_config('request.jwt.claims', json_build_object('sub', uid, 'role', 'authenticated')::text, true);
  if public.is_lisany_admin() is distinct from false then raise exception 'FAIL: amr-siz sessiya'; end if;

  -- 3. Passkey sessiyası — admin.
  perform set_config('request.jwt.claims', json_build_object('sub', uid, 'role', 'authenticated',
    'amr', json_build_array(json_build_object('method', 'passkey', 'timestamp', 1)))::text, true);
  if not public.is_lisany_admin() then raise exception 'FAIL: passkey sessiyası admin sayılmadı'; end if;
  update public.lisany_update_policy set message = message where platform = 'android_apk';
  get diagnostics n = row_count;
  if n <> 1 then raise exception 'FAIL: passkey sessiyası siyasəti dəyişə bilmədi'; end if;
  -- Moderasiya (admin panelinin «İstifadəçilər» bölməsi): açıq sütunları görür, yalnız hidden-i dəyişir.
  if (select username from public.lisany_accounts where user_id = vid) is distinct from 'moder_test' then
    raise exception 'FAIL: admin hesabı görmədi';
  end if;
  update public.lisany_accounts set hidden = true where user_id = vid;
  get diagnostics n = row_count;
  if n <> 1 then raise exception 'FAIL: admin hesabı gizlədə bilmədi'; end if;
  begin
    update public.lisany_accounts set username = 'renamed' where user_id = vid;
    raise exception 'FAIL: admin istifadəçi adını dəyişdi';
  exception when insufficient_privilege then null;
  end;
  begin
    perform progress_enc from public.lisany_accounts where user_id = vid;
    raise exception 'FAIL: admin şifrəli irəliləyişi oxudu';
  exception when insufficient_privilege then null;
  end;

  -- 4. Passkey sessiyası, amma admin siyahısında deyil.
  perform set_config('request.jwt.claims', json_build_object('sub', gen_random_uuid(), 'role', 'authenticated',
    'amr', json_build_array(json_build_object('method', 'passkey', 'timestamp', 1)))::text, true);
  if public.is_lisany_admin() then raise exception 'FAIL: siyahıda olmayan admin sayıldı'; end if;
  if exists (select 1 from public.lisany_accounts where user_id = vid) then
    raise exception 'FAIL: admin olmayan hesabları gördü';
  end if;

  perform set_config('role', 'postgres', true);
  raise notice 'lisany_admin_passkey_only: hamısı keçdi';
end $$;
