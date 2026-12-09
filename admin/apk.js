// APK-nı brauzerdə oxuyur: SHA-256, AndroidManifest (paket, versionCode/Name, minSdk) və imza
// sertifikatı (APK Signature Scheme v2/v3). Admin əl ilə nömrə yazmasın, səhv/debug açarla
// imzalanmış APK dərc olunmasın deyə. Node-da da işləyir (test: admin/apk.test.mjs).

const EOCD_SIG = 0x06054b50;
const CEN_SIG = 0x02014b50;
const LOC_SIG = 0x04034b50;

export async function inspectApk(buffer) {
  const bytes = new Uint8Array(buffer);
  const dv = new DataView(buffer);
  const sha256 = hex(await crypto.subtle.digest('SHA-256', buffer));
  const zip = readCentralDirectory(dv);
  const entry = zip.entries.get('AndroidManifest.xml');
  if (!entry) throw new Error('AndroidManifest.xml tapılmadı — bu APK deyil');
  const manifest = parseAxml(await readEntry(bytes, dv, entry));
  const cert = readSignerCert(bytes, dv, zip.cdOffset);
  return {
    size: buffer.byteLength,
    sha256,
    packageName: manifest.package,
    versionCode: manifest.versionCode,
    versionName: manifest.versionName,
    minSdk: manifest.minSdk,
    signerSha256: cert ? hex(await crypto.subtle.digest('SHA-256', cert)) : null,
    debugSigned: cert ? containsAscii(cert, 'Android Debug') : false,
    signatureScheme: cert ? cert.scheme : null,
  };
}

// ---------------------------------------------------------------- zip

function readCentralDirectory(dv) {
  const len = dv.byteLength;
  let eocd = -1;
  for (let i = len - 22; i >= Math.max(0, len - 22 - 0xffff); i--) {
    if (dv.getUint32(i, true) === EOCD_SIG) { eocd = i; break; }
  }
  if (eocd < 0) throw new Error('ZIP strukturu tapılmadı');
  const count = dv.getUint16(eocd + 10, true);
  const cdOffset = dv.getUint32(eocd + 16, true);
  const entries = new Map();
  let p = cdOffset;
  const dec = new TextDecoder();
  for (let i = 0; i < count; i++) {
    if (dv.getUint32(p, true) !== CEN_SIG) throw new Error('ZIP mərkəzi kataloqu pozuqdur');
    const method = dv.getUint16(p + 10, true);
    const compSize = dv.getUint32(p + 20, true);
    const nameLen = dv.getUint16(p + 28, true);
    const extraLen = dv.getUint16(p + 30, true);
    const commentLen = dv.getUint16(p + 32, true);
    const localOffset = dv.getUint32(p + 42, true);
    const name = dec.decode(new Uint8Array(dv.buffer, p + 46, nameLen));
    entries.set(name, { method, compSize, localOffset });
    p += 46 + nameLen + extraLen + commentLen;
  }
  return { entries, cdOffset };
}

async function readEntry(bytes, dv, e) {
  const p = e.localOffset;
  if (dv.getUint32(p, true) !== LOC_SIG) throw new Error('ZIP lokal başlığı pozuqdur');
  const start = p + 30 + dv.getUint16(p + 26, true) + dv.getUint16(p + 28, true);
  const data = bytes.subarray(start, start + e.compSize);
  if (e.method === 0) return data.slice().buffer;
  if (e.method !== 8) throw new Error(`naməlum sıxma üsulu ${e.method}`);
  const stream = new Blob([data]).stream().pipeThrough(new DecompressionStream('deflate-raw'));
  return await new Response(stream).arrayBuffer();
}

// ---------------------------------------------------------------- binary XML (AXML)

const ATTR = { versionCode: 0x0101021b, versionName: 0x0101021c, minSdkVersion: 0x0101020c };

function parseAxml(buf) {
  const dv = new DataView(buf);
  let strings = [];
  let resIds = [];
  const out = { package: null, versionCode: null, versionName: null, minSdk: null };
  let p = 8; // fayl başlığı
  while (p + 8 <= dv.byteLength) {
    const type = dv.getUint16(p, true);
    const headerSize = dv.getUint16(p + 2, true);
    const size = dv.getUint32(p + 4, true);
    if (size < 8) break;
    if (type === 0x0001) strings = readStringPool(dv, p);
    else if (type === 0x0180) {
      resIds = [];
      for (let i = p + headerSize; i < p + size; i += 4) resIds.push(dv.getUint32(i, true));
    } else if (type === 0x0102) {
      const tag = strings[dv.getUint32(p + 20, true)];
      const attrStart = dv.getUint16(p + 24, true);
      const attrSize = dv.getUint16(p + 26, true);
      const attrCount = dv.getUint16(p + 28, true);
      for (let i = 0; i < attrCount; i++) {
        const a = p + 16 + attrStart + i * attrSize;
        const nameIdx = dv.getUint32(a + 4, true);
        const raw = dv.getUint32(a + 8, true);
        const dataType = dv.getUint8(a + 15);
        const data = dv.getUint32(a + 16, true);
        const name = strings[nameIdx];
        const rid = resIds[nameIdx];
        const str = raw !== 0xffffffff ? strings[raw] : dataType === 0x03 ? strings[data] : null;
        const num = dataType >= 0x10 && dataType <= 0x1f ? data : str != null ? Number(str) : null;
        if (tag === 'manifest') {
          if (name === 'package') out.package = str;
          if (name === 'versionCode' || rid === ATTR.versionCode) out.versionCode = num;
          if (name === 'versionName' || rid === ATTR.versionName) out.versionName = str;
        } else if (tag === 'uses-sdk' && (name === 'minSdkVersion' || rid === ATTR.minSdkVersion)) {
          out.minSdk = num;
        }
      }
    }
    p += size;
  }
  return out;
}

function readStringPool(dv, p) {
  const count = dv.getUint32(p + 8, true);
  const utf8 = (dv.getUint32(p + 16, true) & (1 << 8)) !== 0;
  const stringsStart = p + dv.getUint32(p + 20, true);
  const out = [];
  const u8 = new TextDecoder('utf-8');
  const u16 = new TextDecoder('utf-16le');
  for (let i = 0; i < count; i++) {
    let s = stringsStart + dv.getUint32(p + 28 + i * 4, true);
    if (utf8) {
      s += dv.getUint8(s) & 0x80 ? 2 : 1; // utf-16 uzunluğu (lazım deyil)
      let n = dv.getUint8(s);
      if (n & 0x80) { n = ((n & 0x7f) << 8) | dv.getUint8(s + 1); s += 2; } else s += 1;
      out.push(u8.decode(new Uint8Array(dv.buffer, s, n)));
    } else {
      let n = dv.getUint16(s, true);
      if (n & 0x8000) { n = ((n & 0x7fff) << 16) | dv.getUint16(s + 2, true); s += 4; } else s += 2;
      out.push(u16.decode(new Uint8Array(dv.buffer, s, n * 2)));
    }
  }
  return out;
}

// ---------------------------------------------------------------- APK Signing Block

const MAGIC = 'APK Sig Block 42';
const V2 = 0x7109871a;
const V3 = 0xf05368c0;

/** Birinci imzaçının birinci sertifikatı (DER), yoxdursa null (yalnız v1 — müasir build-də olmur). */
function readSignerCert(bytes, dv, cdOffset) {
  const magicAt = cdOffset - 16;
  if (magicAt < 8 || new TextDecoder().decode(bytes.subarray(magicAt, cdOffset)) !== MAGIC) return null;
  const blockSize = Number(dv.getBigUint64(cdOffset - 24, true));
  const start = cdOffset - blockSize - 8;
  let p = start + 8;
  const end = cdOffset - 24;
  const blocks = new Map();
  while (p < end) {
    const len = Number(dv.getBigUint64(p, true));
    const id = dv.getUint32(p + 8, true);
    blocks.set(id, [p + 12, p + 8 + len]);
    p += 8 + len;
  }
  for (const [id, scheme] of [[V2, 'v2'], [V3, 'v3']]) {
    const b = blocks.get(id);
    if (!b) continue;
    // signers (len-prefixed seq) → signer (len) → signed data (len) → digests (len), certificates (len) → cert (len)
    let q = b[0];
    q += 4; // signers sequence length
    q += 4; // first signer length
    q += 4; // signed data length
    const digestsLen = dv.getUint32(q, true);
    q += 4 + digestsLen;
    q += 4; // certificates sequence length
    const certLen = dv.getUint32(q, true);
    const cert = bytes.slice(q + 4, q + 4 + certLen).buffer;
    cert.scheme = scheme;
    return cert;
  }
  return null;
}

// ---------------------------------------------------------------- köməkçilər

function hex(buf) {
  return [...new Uint8Array(buf)].map((b) => b.toString(16).padStart(2, '0')).join('');
}

function containsAscii(buf, text) {
  const hay = new Uint8Array(buf);
  const needle = new TextEncoder().encode(text);
  outer: for (let i = 0; i + needle.length <= hay.length; i++) {
    for (let j = 0; j < needle.length; j++) if (hay[i + j] !== needle[j]) continue outer;
    return true;
  }
  return false;
}
