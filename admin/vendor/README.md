# admin/vendor

Admin panelinin üçüncü tərəf kodu — CDN-dən yox, öz domenindən gəlir (Caddyfile-dakı CSP `script-src 'self'`).

| Fayl | Mənbə | SHA-256 | Lisenziya |
|---|---|---|---|
| `supabase-2.119.2.js` | npm `@supabase/supabase-js@2.119.2`, `dist/umd/supabase.js` (dəyişdirilməyib) | `8816af04d9915dbba1882d6f84f0b402dc40268063a63d9c66d24f52f371c263` | MIT, `supabase-js.LICENSE` |

UMD paketidir: `window.supabase` qlobalını qurur, `index.html` onu `app.js`-dən əvvəl yükləyir.
Yeniləmək: npm paketinin `dist/umd/supabase.js`-ini götür, SHA-256-nı paketin `integrity`-si ilə
yoxlanmış tarball-dakı faylla müqayisə et, fayl adındakı versiyanı və bu cədvəli dəyiş.
