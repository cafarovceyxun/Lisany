// admin/config.js kimi köçür (git-ə düşmür). Hər iki dəyər publishable/public-dir — APK-nın içində də var.
// Admin hüququ serverdə yoxlanır (lisany_admins + RLS); bu fayl heç nəyi qorumur.
window.LISANY_ADMIN = {
  // Boş qoy: panel serverdə (lisany-web) API ilə eyni domendən açılır. Lokal açanda backend domenini yaz.
  url: '',
  anonKey: 'PUBLISHABLE_VƏ_YA_ANON_AÇAR',
  // Bu app-ın paket adı — başqa paketin APK-sı yüklənməsin.
  packageName: 'com.cafarovceyxun.lisany',
};
