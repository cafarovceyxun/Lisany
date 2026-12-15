// Admin paneli: lisany_releases / lisany_update_policy / lisany-apk bucket-i, istifadəçi moderasiyası (hidden).
// Kanallar: android_apk (APK faylı bucket-ə yüklənir, app özü quraşdırır), android_play və ios
// (faylı mağaza verir — yalnız versiya qeyd olunur, app mağaza səhifəsini açır).
// Admin yoxlaması serverdədir (RLS); burada yalnız UI-ı uyğunlaşdırırıq.
// RLS bloklayanda PostgREST xəta yox, boş nəticə qaytarır — hər yazı .select() ilə gedir və
// qayıdan sətir sayı yoxlanır (CLAUDE.md, Supabase tələləri).
import { inspectApk } from './apk.js';
import { passkeyApi, passkeyError, passkeySupported, sessionMethods } from './passkey.js';

// supabase-js 2.119.2 admin/vendor/-dadır (UMD, index.html-də app.js-dən əvvəl yüklənir): CDN-dən
// versiyasız `@2` gətirmək hər yeni buraxılışı yoxlamadan admin sessiyasına buraxırdı. CSP: script-src 'self'.
const { createClient } = window.supabase;

// Serverdə (lisany-web) panel API ilə eyni domendədir — url boşdursa səhifənin öz ünvanı.
const cfg = window.LISANY_ADMIN && { ...window.LISANY_ADMIN, url: window.LISANY_ADMIN.url || location.origin };
const $ = (id) => document.getElementById(id);
const BUCKET = 'lisany-apk';
const STORES = { android_play: 'Google Play', ios: 'App Store' };
const STORE_IN = { android_play: 'Google Play-də', ios: 'App Store-da' };

let platform = 'android_apk';
const isStore = () => platform !== 'android_apk';

let sb;
let pk;
let releases = [];
let apk = null; // { file, info }

function show(id, on = true) { $(id).classList.toggle('hidden', !on); }

function msg(id, text, kind = 'err') {
  const el = $(id);
  el.replaceChildren();
  if (!text) return;
  const d = document.createElement('div');
  d.className = `msg ${kind}`;
  d.textContent = text;
  el.append(d);
}

/** Səhifədaxili təsdiq (index.html → #ask). window.confirm-i brauzer susdura bilir — onda düymə səssizcə dayanırdı. */
function ask(question) {
  const d = $('ask');
  $('ask-text').textContent = question;
  d.returnValue = '';
  return new Promise((resolve) => {
    d.addEventListener('close', () => resolve(d.returnValue === 'yes'), { once: true });
    d.showModal();
    $('ask-yes').focus();
  });
}

function el(tag, props = {}, ...kids) {
  const e = document.createElement(tag);
  Object.assign(e, props);
  e.append(...kids.filter((k) => k != null));
  return e;
}

const mb = (n) => `${(n / 1048576).toFixed(1)} MB`;
const date = (s) => (s ? new Date(s).toLocaleString('az-AZ', { dateStyle: 'short', timeStyle: 'short' }) : '—');
const short = (h) => (h ? `${h.slice(0, 8)}…${h.slice(-6)}` : '—');

/** Dərc olunmuş ən yeni sətrin imza açarı — yenisi onunla eyni olmalıdır. */
function publishedSigner() {
  return releases.find((r) => r.status !== 'draft' && r.signer_sha256)?.signer_sha256 ?? null;
}

// ---------------------------------------------------------------- auth

async function start() {
  if (!cfg?.anonKey || cfg.anonKey.includes('AÇAR')) {
    show('config-missing');
    return;
  }
  sb = createClient(cfg.url, cfg.anonKey);
  pk = passkeyApi(cfg.url, cfg.anonKey);
  if (!passkeySupported()) {
    $('passkey-login').disabled = true;
    msg('login-msg', 'Bu brauzer giriş açarını (WebAuthn) dəstəkləmir.', 'warn');
  }
  const { data } = await sb.auth.getSession();
  if (data.session) await afterLogin(data.session);
  else show('login');
}

$('login-form').addEventListener('submit', async (e) => {
  e.preventDefault();
  msg('login-msg', '');
  const { data, error } = await sb.auth.signInWithPassword({
    email: $('email').value.trim(),
    password: $('password').value,
  });
  $('password').value = '';
  if (error) return msg('login-msg', `Giriş alınmadı: ${error.message}`);
  await afterLogin(data.session);
});

$('passkey-login').addEventListener('click', async () => {
  msg('login-msg', '');
  $('passkey-login').disabled = true;
  try {
    const res = await pk.signIn();
    const { data, error } = await sb.auth.setSession({ access_token: res.access_token, refresh_token: res.refresh_token });
    if (error) throw error;
    await afterLogin(data.session);
  } catch (e) {
    msg('login-msg', `Açarla giriş alınmadı: ${passkeyError(e)}`);
  } finally {
    $('passkey-login').disabled = false;
  }
});

$('signout').addEventListener('click', async () => {
  await sb.auth.signOut();
  location.reload();
});

async function afterLogin(session) {
  show('login', false);
  const methods = sessionMethods(session.access_token);
  const viaPasskey = methods.includes('passkey');
  show('signout');
  // App hesabının açarı da eyni domenə (RP ID) bağlıdır — brauzer onu da təklif edir. Belə girişdə app hesabının
  // açarlarını buradan idarə etmə (səhvən silinə bilər), sadəcə nə baş verdiyini de.
  if (session.user.email?.endsWith('@lisany.invalid')) {
    $('who').textContent = 'Lisany app hesabı';
    show('app-account');
    return;
  }
  $('who').textContent = `${session.user.email} · ${viaPasskey ? 'giriş açarı' : methods.join(', ') || '?'}`;
  show('passkeys');
  loadPasskeys();
  // Qapı serverdədir: is_lisany_admin() admin siyahısını (və bağlanandan sonra açarla girişi) yoxlayır.
  // Cədvəlin özü yox, funksiya soruşulur — panel serverin hökmünü göstərsin.
  const [{ data: isAdmin, error }, { data: listed }] = await Promise.all([
    sb.rpc('is_lisany_admin'),
    sb.from('lisany_admins').select('user_id').eq('user_id', session.user.id),
  ]);
  if (error || !isAdmin) {
    show(listed?.length && !viaPasskey ? 'need-passkey' : 'not-admin');
    return;
  }
  show('app');
  await Promise.all([selectPlatform(platform), loadUsers()]);
}

// ---------------------------------------------------------------- giriş açarları

async function token() {
  const { data: { session } } = await sb.auth.getSession();
  return session?.access_token;
}

async function loadPasskeys() {
  const tb = $('passkey-list');
  let list;
  try {
    list = await pk.list(await token());
  } catch (e) {
    return msg('passkey-msg', `Açarlar yüklənmədi: ${e.message}`);
  }
  tb.replaceChildren();
  if (!list.length) {
    tb.append(el('tr', {}, el('td', { colSpan: 4, className: 'muted', textContent: 'Hələ açar yoxdur.' })));
    return;
  }
  for (const p of list) {
    const del = el('button', { className: 'danger', textContent: 'Sil' });
    del.onclick = async () => {
      if (list.length === 1 && !await ask('Bu SON açardır. Silsən, panelə yalnız parolla (o da bağlıdırsa — SSH ilə) girə bilərsən. Davam?')) return;
      if (list.length > 1 && !await ask(`«${p.friendly_name ?? p.id}» açarı silinsin?`)) return;
      try {
        await pk.remove(await token(), p.id);
        msg('passkey-msg', 'Açar silindi.', 'ok');
      } catch (e) {
        msg('passkey-msg', `Silinmədi: ${e.message}`);
      }
      loadPasskeys();
    };
    tb.append(el('tr', {},
      el('td', { textContent: p.friendly_name ?? '—' }),
      el('td', { className: 'small', textContent: date(p.created_at) }),
      el('td', { className: 'small', textContent: date(p.last_used_at) }),
      el('td', {}, del)));
  }
}

$('passkey-add').addEventListener('click', async () => {
  msg('passkey-msg', '');
  $('passkey-add').disabled = true;
  try {
    const p = await pk.register(await token());
    msg('passkey-msg', `Açar əlavə olundu (${p.friendly_name ?? 'adsız'}). İndi çıxıb «Giriş açarı ilə daxil ol» ilə yoxla.`, 'ok');
  } catch (e) {
    msg('passkey-msg', `Açar əlavə olunmadı: ${passkeyError(e)}`);
  } finally {
    $('passkey-add').disabled = false;
  }
  loadPasskeys();
});

// ---------------------------------------------------------------- kanal

async function selectPlatform(p) {
  platform = p;
  for (const b of $('tabs').querySelectorAll('button')) b.classList.toggle('on', b.dataset.platform === p);
  show('apk-new', !isStore());
  show('store-new', isStore());
  show('releases-help-apk', !isStore());
  show('releases-help-store', isStore());
  show('store-url-wrap', isStore());
  if (isStore()) $('store-name').textContent = STORE_IN[p];
  for (const id of ['releases-msg', 'policy-msg', 'store-msg', 'upload-msg']) msg(id, '');
  releases = [];
  renderReleases();
  await Promise.all([loadReleases(), loadPolicy()]);
}

$('tabs').addEventListener('click', (e) => {
  const p = e.target.closest('button')?.dataset.platform;
  if (p && p !== platform) selectPlatform(p);
});

// ---------------------------------------------------------------- releases

async function loadReleases() {
  msg('releases-msg', '');
  const asked = platform;
  const { data, error } = await sb
    .from('lisany_releases')
    .select('*')
    .eq('platform', asked)
    .order('version_code', { ascending: false });
  if (asked !== platform) return; // bu arada başqa sekməyə keçilib
  if (error) return msg('releases-msg', `Siyahı yüklənmədi: ${error.message}`);
  releases = data;
  renderReleases();
}

function renderReleases() {
  const tb = $('releases');
  tb.replaceChildren();
  if (!releases.length) {
    tb.append(el('tr', {}, el('td', { colSpan: 7, className: 'muted', textContent: 'Hələ buraxılış yoxdur.' })));
    return;
  }
  const signer = publishedSigner();
  for (const r of releases) {
    const actions = el('div', { className: 'row' });
    const store = r.platform !== 'android_apk';
    const rollout = el('input', { type: 'number', min: 0, max: 100, value: r.rollout_percent, className: 'rollout' });
    const rolloutCell = store
      ? el('span', { className: 'muted small', textContent: 'mağaza' })
      : el('div', { className: 'row' }, rollout, '%');
    if (!store && r.status === 'published') {
      const save = el('button', { className: 'ghost', textContent: 'Saxla' });
      save.onclick = () => setRollout(r, Number(rollout.value));
      rolloutCell.append(save);
    }
    const download = store ? null : el('a', {
      href: `${cfg.url}/storage/v1/object/public/${BUCKET}/${r.apk_path}`,
      textContent: 'APK', className: 'small', style: 'color:var(--muted)',
    });

    if (r.status === 'draft') {
      const pub = el('button', { textContent: 'Dərc et' });
      pub.onclick = () => (store ? publishStore(r) : publish(r, Number(rollout.value)));
      const del = el('button', { className: 'danger', textContent: 'Sil' });
      del.onclick = () => removeDraft(r);
      actions.append(pub, del);
    } else if (r.status === 'published') {
      const halt = el('button', { className: 'danger', textContent: 'Dayandır' });
      halt.onclick = () => setStatus(r, 'halted',
        `${r.version_name} (${r.version_code}) geri çəkilsin? Hələ yeniləməyən cihazlar onu daha görməyəcək.`);
      actions.append(halt);
    } else {
      const again = el('button', { className: 'ghost', textContent: 'Yenidən dərc et' });
      again.onclick = () => setStatus(r, 'published', `${r.version_name} yenidən dərc olunsun?`);
      actions.append(again);
    }
    if (download) actions.append(download);

    const notes = el('ul', { className: 'notes' }, ...(r.release_notes ?? []).map((n) => el('li', { textContent: n })));
    const signerNote = r.signer_sha256 && signer && r.signer_sha256 !== signer
      ? el('div', { className: 'small', style: 'color:var(--danger)', textContent: 'Fərqli imza açarı!' })
      : null;
    tb.append(
      el('tr', {},
        el('td', { className: 'mono', textContent: r.version_code }),
        el('td', {}, el('b', { textContent: r.version_name }), notes, signerNote,
          store ? null : el('div', { className: 'mono muted', textContent: `sha ${short(r.apk_sha256)} · açar ${short(r.signer_sha256)}` })),
        el('td', {}, el('span', { className: `badge ${r.status}`, textContent: {
          draft: 'qaralama', published: 'dərc olunub', halted: 'dayandırılıb' }[r.status] })),
        el('td', {}, rolloutCell),
        el('td', { textContent: store ? '—' : mb(r.apk_size) }),
        el('td', { className: 'small', textContent: date(r.published_at ?? r.created_at) }),
        el('td', {}, actions),
      ),
    );
  }
}

async function update(r, patch) {
  const { data, error } = await sb.from('lisany_releases').update(patch).eq('id', r.id).select();
  if (error) return msg('releases-msg', `Alınmadı: ${error.message}`), false;
  if (!data?.length) return msg('releases-msg', 'Server heç nə dəyişmədi (RLS — admin deyilsən?)'), false;
  await loadReleases();
  return true;
}

async function publish(r, rollout) {
  if (!(rollout >= 0 && rollout <= 100)) return msg('releases-msg', 'Paylama 0–100 arası olmalıdır.');
  const signer = publishedSigner();
  if (signer && r.signer_sha256 && r.signer_sha256 !== signer) {
    return msg('releases-msg', 'Bu APK əvvəlki buraxılışlardan fərqli açarla imzalanıb — cihazlar onu quraşdıra bilməz.');
  }
  const head = await fetch(`${cfg.url}/storage/v1/object/public/${BUCKET}/${r.apk_path}`, { method: 'HEAD' });
  if (!head.ok) return msg('releases-msg', `APK faylı bucket-də tapılmadı (HTTP ${head.status}).`);
  if (!await ask(`${r.version_name} (${r.version_code}) cihazların ${rollout}%-nə dərc olunsun?`)) return;
  if (await update(r, { status: 'published', rollout_percent: rollout })) {
    msg('releases-msg', `${r.version_name} dərc olundu.`, 'ok');
  }
}

async function publishStore(r) {
  const name = STORES[r.platform];
  if (!await ask(`${r.version_name} (build ${r.version_code}) ${name}-da artıq istifadəçilərə açıqdır?\n\n` +
    `Dərc edəndən sonra köhnə versiyadakı hər kəs «${STORE_IN[r.platform]} yenilə» görəcək.`)) return;
  if (await update(r, { status: 'published', rollout_percent: 100 })) {
    msg('releases-msg', `${r.version_name} dərc olundu.`, 'ok');
  }
}

async function setStatus(r, status, question) {
  if (!await ask(question)) return;
  if (await update(r, { status })) msg('releases-msg', 'Yadda saxlandı.', 'ok');
}

async function setRollout(r, v) {
  if (!(Number.isInteger(v) && v >= 0 && v <= 100)) return msg('releases-msg', 'Paylama 0–100 arası tam ədəd olmalıdır.');
  if (await update(r, { rollout_percent: v })) msg('releases-msg', `Paylama: ${v}%.`, 'ok');
}

async function removeDraft(r) {
  const what = r.apk_path ? ' və APK faylı' : '';
  if (!await ask(`Qaralama ${r.version_name} (${r.version_code})${what} silinsin?`)) return;
  // Mağaza (android_play / ios) qaralamasında fayl yoxdur, apk_path null-dur — storage-a toxunmuruq.
  if (r.apk_path) {
    const { error: se } = await sb.storage.from(BUCKET).remove([r.apk_path]);
    if (se) return msg('releases-msg', `Fayl silinmədi: ${se.message}`);
  }
  const { data, error } = await sb.from('lisany_releases').delete().eq('id', r.id).select();
  if (error || !data?.length) return msg('releases-msg', `Sətir silinmədi: ${error?.message ?? 'RLS'}`);
  await loadReleases();
}

$('refresh').onclick = () => Promise.all([loadReleases(), loadPolicy()]);

// ---------------------------------------------------------------- yeni mağaza versiyası

$('store-create').addEventListener('click', async () => {
  msg('store-msg', '');
  const name = $('store-version-name').value.trim();
  const code = Number($('store-version-code').value);
  const notes = $('store-notes').value.split('\n').map((s) => s.trim()).filter(Boolean);
  const maxCode = Math.max(0, ...releases.map((r) => r.version_code));
  if (!/^\d+(\.\d+){0,3}$/.test(name)) return msg('store-msg', 'Versiya 1.2.0 formasında olmalıdır.');
  if (!Number.isInteger(code) || code <= 0) return msg('store-msg', 'Build nömrəsi müsbət tam ədəd olmalıdır.');
  if (code <= maxCode) {
    return msg('store-msg', `Build ${code} artıq var və ya köhnədir (ən böyük: ${maxCode}). pubspec.yaml-da +nömrəni artır.`);
  }
  $('store-create').disabled = true;
  try {
    const { data, error } = await sb.from('lisany_releases').insert({
      platform,
      version_code: code,
      version_name: name,
      release_notes: notes,
      status: 'draft',
    }).select();
    if (error) return msg('store-msg', `Alınmadı: ${error.message}`);
    if (!data?.length) return msg('store-msg', 'Server sətri yazmadı (RLS — admin deyilsən?)');
    msg('store-msg', `${name} (build ${code}) qaralama kimi yaradıldı. Mağazada buraxandan sonra dərc et.`, 'ok');
    $('store-version-name').value = '';
    $('store-version-code').value = '';
    $('store-notes').value = '';
    await loadReleases();
  } finally {
    $('store-create').disabled = false;
  }
});

// ---------------------------------------------------------------- yeni APK

$('apk').addEventListener('change', async () => {
  apk = null;
  show('apk-form', false);
  msg('upload-msg', '');
  $('apk-facts').replaceChildren();
  const file = $('apk').files[0];
  if (!file) return;
  msg('upload-msg', 'APK oxunur…', 'warn');
  let info;
  try {
    info = await inspectApk(await file.arrayBuffer());
  } catch (e) {
    return msg('upload-msg', `APK oxunmadı: ${e.message}`);
  }
  msg('upload-msg', '');
  const facts = el('div', { className: 'facts' });
  for (const [k, v] of [
    ['Paket', info.packageName],
    ['Versiya', `${info.versionName} (versionCode ${info.versionCode})`],
    ['minSdk', info.minSdk],
    ['Ölçü', mb(info.size)],
    ['SHA-256', info.sha256],
    ['İmza açarı', `${info.signerSha256 ?? 'tapılmadı'} (${info.signatureScheme ?? '—'})`],
  ]) facts.append(el('div', { textContent: k }), el('div', { className: k.includes('SHA') || k.includes('açar') ? 'mono' : '', textContent: String(v) }));
  $('apk-facts').append(facts);

  const maxCode = Math.max(0, ...releases.map((r) => r.version_code));
  const signer = publishedSigner();
  const problem =
    info.packageName !== cfg.packageName ? `Paket adı ${cfg.packageName} deyil — bu başqa app-ın APK-sıdır.`
    : !Number.isInteger(info.versionCode) ? 'versionCode oxunmadı.'
    : info.versionCode <= maxCode ? `versionCode ${info.versionCode} artıq var və ya köhnədir (ən böyük: ${maxCode}). pubspec.yaml-da +nömrəni artır.`
    : !info.signerSha256 ? 'APK v2/v3 imzası tapılmadı.'
    : info.debugSigned ? 'APK DEBUG açarı ilə imzalanıb. android/key.properties ilə release açarı qoş.'
    : signer && info.signerSha256 !== signer ? 'İmza açarı əvvəlki buraxılışlardan fərqlidir — cihazlar yeniləməni rədd edəcək.'
    : null;
  if (problem) return msg('upload-msg', problem);
  apk = { file, info };
  show('apk-form');
});

$('upload').addEventListener('click', async () => {
  if (!apk) return;
  const { file, info } = apk;
  const path = `android/lisany-${info.versionCode}.apk`;
  const notes = $('notes').value.split('\n').map((s) => s.trim()).filter(Boolean);
  $('upload').disabled = true;
  $('apk').disabled = true;
  show('upload-progress');
  msg('upload-msg', '');
  try {
    // x-upsert yarımçıq cəhdin faylını əvəz etmək üçündür; dərc olunmuş APK-nın üstünə yazmasın.
    // Siyahı yüklənməyibsə və ya başqa sekmədə eyni nömrə yüklənibsə, `releases` köhnədir — serverdən yoxla.
    const { data: dup, error: dupErr } = await sb.from('lisany_releases').select('version_code')
      .eq('platform', 'android_apk').gte('version_code', info.versionCode).limit(1);
    if (dupErr) throw new Error(`buraxılışlar yoxlanmadı: ${dupErr.message}`);
    if (dup.length) throw new Error(`versionCode ${info.versionCode} artıq var və ya köhnədir (serverdə ${dup[0].version_code}).`);
    const { data: { session } } = await sb.auth.getSession();
    await xhrUpload(`${cfg.url}/storage/v1/object/${BUCKET}/${path}`, file, session.access_token,
      (p) => { $('upload-progress').value = p; });
    const { data, error } = await sb.from('lisany_releases').insert({
      platform: 'android_apk',
      version_code: info.versionCode,
      version_name: info.versionName,
      apk_path: path,
      apk_size: info.size,
      apk_sha256: info.sha256,
      signer_sha256: info.signerSha256,
      min_sdk: info.minSdk ?? 24,
      release_notes: notes,
      status: 'draft',
    }).select();
    if (error) throw new Error(error.message);
    if (!data?.length) throw new Error('server sətri yazmadı (RLS)');
    msg('upload-msg', `${info.versionName} (${info.versionCode}) qaralama kimi yaradıldı. Aşağıdan dərc et.`, 'ok');
    $('apk').value = '';
    $('notes').value = '';
    apk = null;
    show('apk-form', false);
    $('apk-facts').replaceChildren();
    await loadReleases();
  } catch (e) {
    msg('upload-msg', `Yükləmə alınmadı: ${e.message}`);
  } finally {
    $('upload').disabled = false;
    $('apk').disabled = false;
    show('upload-progress', false);
  }
});

/** supabase-js yükləmə irəliləyişi vermir — 130 MB üçün XHR. */
function xhrUpload(url, file, token, onProgress) {
  return new Promise((resolve, reject) => {
    const x = new XMLHttpRequest();
    x.open('POST', url);
    x.setRequestHeader('Authorization', `Bearer ${token}`);
    x.setRequestHeader('apikey', cfg.anonKey);
    x.setRequestHeader('Content-Type', 'application/vnd.android.package-archive');
    x.setRequestHeader('x-upsert', 'true'); // yarımçıq qalmış əvvəlki cəhdin faylını əvəz etsin
    x.setRequestHeader('cache-control', 'max-age=604800'); // fayl adı versiyalıdır, dəyişmir
    x.upload.onprogress = (e) => e.lengthComputable && onProgress(e.loaded / e.total);
    x.onload = () => (x.status >= 200 && x.status < 300 ? resolve() : reject(new Error(`HTTP ${x.status}: ${x.responseText.slice(0, 300)}`)));
    x.onerror = () => reject(new Error('şəbəkə xətası'));
    x.send(file);
  });
}

// ---------------------------------------------------------------- policy

async function loadPolicy() {
  const asked = platform;
  const { data, error } = await sb.from('lisany_update_policy').select('*').eq('platform', asked).maybeSingle();
  if (asked !== platform) return; // bu arada başqa sekməyə keçilib
  if (error || !data) return msg('policy-msg', `Siyasət yüklənmədi: ${error?.message ?? 'sətir yoxdur (miqrasiya tətbiq olunub?)'}`);
  $('min-code').value = data.min_supported_version_code;
  $('policy-message').value = data.message ?? '';
  $('store-url').value = data.store_url ?? '';
  $('policy-updated').textContent = `son dəyişiklik: ${date(data.updated_at)}`;
}

$('save-policy').addEventListener('click', async () => {
  msg('policy-msg', '');
  const min = Number($('min-code').value);
  if (!Number.isInteger(min) || min < 0) return msg('policy-msg', 'Tam ədəd ≥ 0 olmalıdır.');
  const target = releases.find((r) => r.status === 'published' && r.version_code >= min);
  if (min > 0) {
    if (!target) {
      return msg('policy-msg',
        `versionCode ≥ ${min} olan dərc olunmuş buraxılış yoxdur — app bloklamayacaq. Əvvəl həmin versiyanı dərc et.`);
    }
    if (!await ask(`versionCode < ${min} olan BÜTÜN quraşdırmalar bloklanacaq və ${target.version_name}-ə yenilənməyə məcbur olacaq. Davam?`)) return;
  }
  const message = $('policy-message').value.trim() || null;
  const patch = { min_supported_version_code: min, message };
  if (isStore()) {
    const url = $('store-url').value.trim() || null;
    if (url && !/^https:\/\/\S+$/.test(url)) return msg('policy-msg', 'Mağaza linki https:// ilə başlamalı və boşluqsuz olmalıdır.');
    if (!url && (min > 0 || releases.some((r) => r.status === 'published'))) {
      if (!await ask('Mağaza linki boşdur — app bu kanalda heç bir yeniləmə (məcburi də) göstərməyəcək. Davam?')) return;
    }
    patch.store_url = url;
  }
  const { data, error } = await sb.from('lisany_update_policy')
    .update(patch)
    .eq('platform', platform)
    .select();
  if (error) return msg('policy-msg', `Alınmadı: ${error.message}`);
  if (!data?.length) return msg('policy-msg', 'Server heç nə dəyişmədi (RLS — admin deyilsən?)');
  msg('policy-msg', 'Yadda saxlandı.', 'ok');
  await loadPolicy();
});

// ---------------------------------------------------------------- istifadəçilər (moderasiya)
// Admin lisany_accounts-dan yalnız açıq sütunları oxuya bilir (sütun GRANT-ı) və yalnız `hidden`-i dəyişir —
// select('*') icazə xətası verir, ona görə sütunlar adla sadalanır. PostgREST 1000 sətirdə səssizcə kəsir:
// siyahı USERS_PAGE-lik səhifələrlədir.

const USERS_PAGE = 50;
const USER_COLS = 'user_id, username, share_progress, in_leaderboard, hidden, lessons_done, crowns, xp, created_at';
let users = [];
let usersQuery = 0; // köhnə sorğunun cavabı yenisinin üstünə yazılmasın

/** Axtarış mətni → ilike nümunəsi. Ad yalnız [a-z0-9_.]-dır; `_` ilike-da joker olduğu üçün qaçırılır. */
function userPattern(q) {
  const clean = q.toLowerCase().replace(/[^a-z0-9_.]/g, '');
  return clean ? `%${clean.replace(/_/g, '\\_')}%` : null;
}

async function loadUsers(more = false) {
  msg('users-msg', '');
  const id = ++usersQuery;
  const from = more ? users.length : 0;
  let q = sb.from('lisany_accounts').select(USER_COLS).not('username', 'is', null);
  const pattern = userPattern($('users-q').value);
  if (pattern) q = q.ilike('username', pattern);
  if ($('users-hidden').checked) q = q.eq('hidden', true);
  const { data, error } = await q
    .order('created_at', { ascending: false })
    .order('user_id')
    .range(from, from + USERS_PAGE - 1);
  if (id !== usersQuery) return;
  if (error) return msg('users-msg', `Siyahı yüklənmədi: ${error.message}`);
  users = more ? [...users, ...data] : data;
  show('users-more', data.length === USERS_PAGE);
  $('users-count').textContent = users.length ? `${users.length} hesab göstərilir` : '';
  renderUsers();
}

function renderUsers() {
  const tb = $('users-list');
  tb.replaceChildren();
  if (!users.length) {
    tb.append(el('tr', {}, el('td', { colSpan: 7, className: 'muted', textContent: 'Heç kim tapılmadı.' })));
    return;
  }
  for (const u of users) {
    const btn = u.hidden
      ? el('button', { className: 'ghost', textContent: 'Göstər' })
      : el('button', { className: 'danger', textContent: 'Gizlət' });
    btn.onclick = () => setHidden(u, !u.hidden, btn);
    const shares = !u.share_progress ? 'yox' : u.in_leaderboard ? 'profil + reytinq' : 'yalnız profil';
    tb.append(
      el('tr', {},
        el('td', {}, el('b', { textContent: `@${u.username}` }),
          u.hidden ? el('span', { className: 'badge halted', style: 'margin-left:8px', textContent: 'gizli' }) : null),
        el('td', { textContent: u.lessons_done }),
        el('td', { textContent: u.crowns }),
        el('td', { textContent: u.xp }),
        el('td', { className: 'small muted', textContent: shares }),
        el('td', { className: 'small', textContent: date(u.created_at) }),
        el('td', {}, btn),
      ),
    );
  }
}

async function setHidden(u, hidden, btn) {
  const question = hidden
    ? `@${u.username} reytinqdən, açıq profildən və sinif lövhəsindən gizlədilsin?`
    : `@${u.username} yenidən görünsün?`;
  if (!await ask(question)) return;
  btn.disabled = true;
  msg('users-msg', '');
  const { data, error } = await sb.from('lisany_accounts')
    .update({ hidden })
    .eq('user_id', u.user_id)
    .select('user_id, hidden');
  btn.disabled = false;
  if (error) return msg('users-msg', `Alınmadı: ${error.message}`);
  if (!data?.length) return msg('users-msg', 'Server heç nə dəyişmədi (RLS — admin deyilsən?)');
  u.hidden = data[0].hidden;
  renderUsers();
  msg('users-msg', hidden ? `@${u.username} gizlədildi.` : `@${u.username} yenidən görünür.`, 'ok');
}

let usersTimer;
$('users-q').addEventListener('input', () => {
  clearTimeout(usersTimer);
  usersTimer = setTimeout(() => loadUsers(), 300);
});
$('users-hidden').addEventListener('change', () => loadUsers());
$('users-refresh').addEventListener('click', () => loadUsers());
$('users-more').addEventListener('click', () => loadUsers(true));

start();
