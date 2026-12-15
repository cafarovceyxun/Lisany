// Hesabı tətbiqsiz silmək (/delete-account): bərpa kodu + parol → giriş → təsdiq → lisany_delete_account.
// Token və parol yalnız yaddaşdadır, heç yerə yazılmır. Server kodu dəyişməyib — app-ın işlətdiyi API-dir.
'use strict';
(() => {
  const $ = (id) => document.getElementById(id);
  const cfg = window.LISANY_ADMIN || {};
  let token = null;
  let password = null;

  const TEXT = {
    bad_code: 'Bərpa kodu 24 simvol olmalıdır.\nThe recovery code must have 24 characters.',
    bad_credentials: 'Bərpa kodu və ya parol səhvdir.\nWrong recovery code or password.',
    rate_limited: 'Çox cəhd oldu. Bir az sonra yenidən yoxla.\nToo many attempts. Try again later.',
    admin_account: 'Bu, admin hesabıdır, buradan silinmir.\nThis is an admin account and cannot be deleted here.',
    no_account: 'Hesab tapılmadı.\nAccount not found.',
    network: 'Serverə qoşulmaq olmadı. İnterneti yoxla.\nCould not reach the server.',
    server: 'Xəta baş verdi. Bir az sonra yenidən yoxla və ya bizə yaz.\nSomething went wrong. Try again later or contact us.',
    deleted: 'Hesab silindi.\nYour account has been deleted.',
  };

  function show(code, kind = 'error') {
    $('msg').textContent = code ? TEXT[code] || TEXT.server : '';
    $('msg').className = kind;
  }

  // ⚠️ recovery_code.dart (normalizeCode, recoveryEmail) və SQL lisany_norm_code ilə eyni olmalıdır.
  const normalize = (s) =>
    s.toUpperCase().replace(/[^0-9A-Z]/g, '').replace(/O/g, '0').replace(/[IL]/g, '1');

  async function recoveryEmail(code) {
    const h = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(code));
    const hex = [...new Uint8Array(h)].map((b) => b.toString(16).padStart(2, '0')).join('');
    return `r-${hex.slice(0, 32)}@lisany.invalid`;
  }

  async function post(path, body) {
    let res;
    try {
      res = await fetch(path, {
        method: 'POST',
        headers: {
          apikey: cfg.anonKey || '',
          Authorization: `Bearer ${token || cfg.anonKey || ''}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify(body),
      });
    } catch {
      throw new Error('network');
    }
    const data = await res.json().catch(() => null);
    if (res.status === 429) throw new Error('rate_limited');
    if (!res.ok) {
      throw new Error(data?.error_code === 'invalid_credentials' ? 'bad_credentials' : 'server');
    }
    if (data?.error) throw new Error(data.error);
    return data;
  }

  function reset() {
    token = null;
    password = null;
    $('password').value = '';
    $('confirm').hidden = true;
    $('login').hidden = false;
  }

  // Sorğu gedəndə düymələr söndürülür (iki dəfə basılmasın).
  async function run(action) {
    const buttons = document.querySelectorAll('button');
    buttons.forEach((b) => (b.disabled = true));
    show(null);
    try {
      await action();
    } catch (e) {
      show(e.message);
    } finally {
      buttons.forEach((b) => (b.disabled = false));
    }
  }

  $('login').addEventListener('submit', (ev) => {
    ev.preventDefault();
    run(async () => {
      const code = normalize($('code').value);
      if (code.length !== 24) throw new Error('bad_code');
      const pw = $('password').value;
      token = null;
      const session = await post('/auth/v1/token?grant_type=password', {
        email: await recoveryEmail(code),
        password: pw,
      });
      if (!session?.access_token) throw new Error('server');
      token = session.access_token;
      password = pw;
      const { account } = await post('/rest/v1/rpc/lisany_me', {});
      $('who').textContent = account?.username
        ? `@${account.username}`
        : 'Adsız hesab / Account without a username';
      $('login').hidden = true;
      $('confirm').hidden = false;
      $('cancel').focus();
    });
  });

  $('delete').addEventListener('click', () =>
    run(async () => {
      const r = await post('/rest/v1/rpc/lisany_delete_account', { p_password: password });
      if (r?.ok !== true) throw new Error('server');
      reset();
      $('login').reset();
      $('login').hidden = true;
      show('deleted', 'ok');
    }),
  );

  $('cancel').addEventListener('click', () =>
    run(async () => {
      // Açılan sessiya serverdə qalmasın; çıxış alınmasa da forma sıfırlanır.
      await post('/auth/v1/logout?scope=local', {}).catch(() => {});
      reset();
      $('code').focus();
    }),
  );
})();
