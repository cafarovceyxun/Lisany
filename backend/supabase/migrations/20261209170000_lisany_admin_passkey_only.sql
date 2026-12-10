-- Admin hüququ yalnız giriş açarı (passkey) ilə açılmış sessiyaya (2026-12-09).
-- Parol oğurlansa belə onunla açılan sessiya admin deyil: bütün yazma RLS-i və storage siyasətləri
-- is_lisany_admin()-dən keçir. JWT-dəki `amr` sessiyanın giriş üsuludur; GoTrue refresh-də də saxlayır.
-- Qeyd: parolla girmiş sessiya özünə YENİ açar bağlaya bilir (GoTrue API-si, RLS deyil) — ona görə bu
-- miqrasiyadan sonra admin parolu da bağlanır (create_admin.sh --lock), bax backend/README.md.
-- Bərpa (açarlar itib): create_admin.sh <email> ilə müvəqqəti parol → panelə parolla gir → açar əlavə et →
-- açarla gir → create_admin.sh --lock <email>. Bu funksiyanı söndürmək lazım deyil.
create or replace function public.is_lisany_admin()
returns boolean
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select exists (select 1 from public.lisany_admins where user_id = auth.uid())
     and coalesce((auth.jwt() -> 'amr') @> '[{"method": "passkey"}]'::jsonb, false);
$$;
revoke execute on function public.is_lisany_admin() from public, anon;
grant execute on function public.is_lisany_admin() to authenticated;
