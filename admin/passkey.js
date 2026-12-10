// Giriş açarı (passkey, WebAuthn) — GoTrue-nun beta `/auth/v1/passkeys` API-si (app hesabları da onu işlədir).
// supabase-js-də bu API hələ yoxdur, ona görə birbaşa fetch: server seçimləri JSON-da verir (ikili sahələr
// base64url), brauzer `navigator.credentials` ilə imzalayır, cavab yenə JSON-la qayıdır.
// Admin hüququ burada YOX, serverdə yoxlanır (is_lisany_admin, RLS) — bu fayl yalnız mərasimi aparır.

const b64uToBuf = (s) => {
  const b = atob(s.replace(/-/g, '+').replace(/_/g, '/') + '==='.slice((s.length + 3) % 4));
  return Uint8Array.from(b, (c) => c.charCodeAt(0)).buffer;
};
const bufToB64u = (buf) => {
  let s = '';
  for (const x of new Uint8Array(buf)) s += String.fromCharCode(x);
  return btoa(s).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
};
const withIds = (list) => list?.map((c) => ({ ...c, id: b64uToBuf(c.id) }));

function creationOptions(o) {
  if (PublicKeyCredential.parseCreationOptionsFromJSON) return PublicKeyCredential.parseCreationOptionsFromJSON(o);
  return { ...o, challenge: b64uToBuf(o.challenge), user: { ...o.user, id: b64uToBuf(o.user.id) },
    excludeCredentials: withIds(o.excludeCredentials) };
}

function requestOptions(o) {
  if (PublicKeyCredential.parseRequestOptionsFromJSON) return PublicKeyCredential.parseRequestOptionsFromJSON(o);
  return { ...o, challenge: b64uToBuf(o.challenge), allowCredentials: withIds(o.allowCredentials) };
}

/** W3C RegistrationResponseJSON / AuthenticationResponseJSON. */
function credentialJson(c) {
  if (typeof c.toJSON === 'function') return c.toJSON();
  const r = c.response;
  const response = { clientDataJSON: bufToB64u(r.clientDataJSON) };
  if (r.attestationObject) {
    response.attestationObject = bufToB64u(r.attestationObject);
    response.transports = r.getTransports?.() ?? [];
  } else {
    response.authenticatorData = bufToB64u(r.authenticatorData);
    response.signature = bufToB64u(r.signature);
    if (r.userHandle) response.userHandle = bufToB64u(r.userHandle);
  }
  return { id: c.id, rawId: bufToB64u(c.rawId), type: c.type, authenticatorAttachment: c.authenticatorAttachment ?? undefined,
    clientExtensionResults: c.getClientExtensionResults?.() ?? {}, response };
}

export const passkeySupported = () => !!window.PublicKeyCredential && !!navigator.credentials;

/** Brauzerin/serverin xətasını admin üçün anlaşıqlı mətnə çevirir. */
export function passkeyError(e) {
  if (e?.name === 'NotAllowedError') return 'ləğv edildi və ya vaxt bitdi';
  if (e?.name === 'InvalidStateError') return 'bu cihazdakı açar artıq bu hesaba bağlıdır';
  if (e?.name === 'SecurityError') return 'domen uyğun deyil (panel lisany.cafarovceyxun.com-da açılmalıdır)';
  return e?.message || String(e);
}

export function passkeyApi(baseUrl, anonKey) {
  const url = `${baseUrl}/auth/v1/passkeys`;

  async function call(path, { method = 'POST', token, body } = {}) {
    const res = await fetch(url + path, {
      method,
      headers: { apikey: anonKey, Authorization: `Bearer ${token ?? anonKey}`, 'Content-Type': 'application/json' },
      body: body === undefined ? undefined : JSON.stringify(body),
    });
    const text = await res.text();
    const data = text ? JSON.parse(text) : null;
    if (!res.ok) {
      throw new Error(data?.msg || data?.message || data?.error_description || data?.error_code || `HTTP ${res.status}`);
    }
    return data;
  }

  return {
    /** Açarla giriş: sessiya qaytarır ({access_token, refresh_token, user, …}). */
    async signIn() {
      const { challenge_id, options } = await call('/authentication/options', { body: {} });
      const cred = await navigator.credentials.get({ publicKey: requestOptions(options) });
      return call('/authentication/verify', { body: { challenge_id, credential: credentialJson(cred) } });
    },

    /** Daxil olmuş istifadəçiyə yeni açar bağlayır. */
    async register(token) {
      const { challenge_id, options } = await call('/registration/options', { token, body: {} });
      // GoTrue bəzən user.name vermir — mərasim adsız açar yaratmasın (app-dakı fallback ilə eyni).
      if (options.user && !options.user.name) options.user.name = 'Lisany admin';
      if (options.user && !options.user.displayName) options.user.displayName = options.user.name;
      const cred = await navigator.credentials.create({ publicKey: creationOptions(options) });
      return call('/registration/verify', { token, body: { challenge_id, credential: credentialJson(cred) } });
    },

    list: (token) => call('', { method: 'GET', token }),
    remove: (token, id) => call(`/${encodeURIComponent(id)}`, { method: 'DELETE', token }),
  };
}

/** JWT-dəki giriş üsulları (amr) — yalnız göstərmək üçün; qapı serverdədir. */
export function sessionMethods(accessToken) {
  try {
    const p = JSON.parse(new TextDecoder().decode(b64uToBuf(accessToken.split('.')[1])));
    return (p.amr ?? []).map((a) => a.method);
  } catch {
    return [];
  }
}
