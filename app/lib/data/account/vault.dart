/// Uçdan-uca şifrələmə: serverə gedən irəliləyiş, səhvlər və gündəlik fəaliyyət telefonda
/// şifrələnir, server yalnız şifrəli mətni saxlayır.
///
/// Açarlar:
/// - **Məlumat açarı** (32 bayt, təsadüfi) — irəliləyiş AES-256-GCM ilə bununla şifrələnir.
///   Serverdə yalnız **paroldan** törəyən açarla (Argon2id) bağlanmış halda durur ([wrapDataKey]).
///   Yeni telefonda giriş açarı ilə daxil olandan sonra parol bir dəfə soruşulur.
///   Bərpa (kod + parol) da parolu tələb etdiyi üçün ayrıca kod bağlaması lazım deyil.
/// - **X25519 açar cütü** — müəllim modu: şagird müəllimə görünən nüsxəni müəllimin açıq açarı ilə
///   şifrələyir ([sealFor]), server oxuya bilmir. Gizli açar serverdə məlumat açarı ilə şifrəlidir.
///
/// Telefonda açarlar Keychain / Android Keystore-dadır ([KeyStore]).
library;

import 'dart:convert';
import 'dart:isolate';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Açar uyğun gəlmədi (səhv parol / zədələnmiş məlumat).
class VaultException implements Exception {
  final String code;
  const VaultException(this.code);

  /// Parol səhvdir (bağlanmış açar açılmadı).
  static const wrongPassword = 'wrong_password';

  /// Şifrəli mətn açılmadı (başqa açar / zədə).
  static const corrupt = 'corrupt';

  @override
  String toString() => 'VaultException($code)';
}

/// Argon2id parametrləri — serverdə bağlamanın yanında saxlanır ki, sonra dəyişsə köhnələr açılsın.
class KdfParams {
  final int memoryKiB, iterations, parallelism;
  const KdfParams({
    this.memoryKiB = 19456, // OWASP: m=19 MiB, t=2, p=1
    this.iterations = 2,
    this.parallelism = 1,
  });

  /// Testlər üçün sürətli (təhlükəsiz deyil).
  static const fast = KdfParams(memoryKiB: 64, iterations: 1);

  /// Serverdən gələn bağlamada qəbul edilən yuxarı hədd: m=1 GiB və ya t=1000 yazılmış bağlama
  /// telefonu yaddaşsız qoyar / dəqiqələrlə dondurar (server və ya araya girən onu dəyişə bilər).
  static const maxMemoryKiB = 65536, maxIterations = 6, maxParallelism = 4;

  /// Bağlamadakı `m/t/p`. Tip səhvdirsə və ya həddən kənardırsa [VaultException.corrupt].
  factory KdfParams.fromWrap(Map<String, Object?> w) {
    final m = w['m'], t = w['t'], p = w['p'];
    if (m is! int || t is! int || p is! int) {
      throw const VaultException(VaultException.corrupt);
    }
    // Argon2: p ≥ 1, t ≥ 1, m ≥ 8·p KiB.
    if (p < 1 || p > maxParallelism) {
      throw const VaultException(VaultException.corrupt);
    }
    if (t < 1 || t > maxIterations) {
      throw const VaultException(VaultException.corrupt);
    }
    if (m < 8 * p || m > maxMemoryKiB) {
      throw const VaultException(VaultException.corrupt);
    }
    return KdfParams(memoryKiB: m, iterations: t, parallelism: p);
  }
}

/// Hesabın açarları (telefonun yaddaşında).
class AccountKeys {
  final SecretKey dataKey;
  final SimpleKeyPair exchange;
  final List<int> publicKey;
  const AccountKeys(this.dataKey, this.exchange, this.publicKey);

  String get publicKeyB64 => base64Encode(publicKey);
}

final _aes = AesGcm.with256bits();
final _x25519 = X25519();
final _hkdf = Hkdf(hmac: Hmac.sha256(), outputLength: 32);

const _v = 1; // format versiyası (ilk bayt)

/// `base64(v ‖ nonce(12) ‖ şifrəli ‖ mac(16))`. [aad] — kontekst (məs. istifadəçi id-si),
/// başqa yerə köçürülmüş şifrəli mətn açılmasın.
Future<String> seal(SecretKey key, List<int> plain, {String aad = ''}) async {
  final box = await _aes.encrypt(plain, secretKey: key, aad: utf8.encode(aad));
  return base64Encode([_v, ...box.concatenation()]);
}

Future<List<int>> open(SecretKey key, String sealed, {String aad = ''}) async {
  try {
    final b = base64Decode(sealed);
    if (b.isEmpty || b[0] != _v) {
      throw const VaultException(VaultException.corrupt);
    }
    final box = SecretBox.fromConcatenation(
      b.sublist(1),
      nonceLength: 12,
      macLength: 16,
    );
    return await _aes.decrypt(box, secretKey: key, aad: utf8.encode(aad));
  } on VaultException {
    rethrow;
  } catch (_) {
    throw const VaultException(VaultException.corrupt);
  }
}

Future<String> sealJson(SecretKey key, Object? v, {String aad = ''}) =>
    seal(key, utf8.encode(jsonEncode(v)), aad: aad);

Future<Object?> openJson(
  SecretKey key,
  String sealed, {
  String aad = '',
}) async => jsonDecode(utf8.decode(await open(key, sealed, aad: aad)));

List<int> _random(int n) => SecretKeyData.random(length: n).bytes;

/// Argon2id saf Dart-dadır və m=19 MiB-da yüz millisaniyələrlə CPU tutur — ayrı isolate-da
/// işləyir ki, UI (parol dialoqu, yüklənmə göstəricisi) donmasın.
Future<SecretKey> _passwordKey(
  String password,
  List<int> salt,
  KdfParams p,
) async {
  final m = p.memoryKiB, t = p.iterations, par = p.parallelism;
  final bytes = await Isolate.run(() async {
    final key = await Argon2id(
      memory: m,
      iterations: t,
      parallelism: par,
      hashLength: 32,
    ).deriveKeyFromPassword(password: password, nonce: salt);
    return key.extractBytes();
  });
  return SecretKeyData(bytes);
}

/// Yeni hesab açarları.
Future<AccountKeys> newAccountKeys() async {
  final pair = await _x25519.newKeyPair();
  final pub = (await pair.extractPublicKey()).bytes;
  return AccountKeys(SecretKeyData(_random(32)), pair, pub);
}

/// Məlumat açarını parolla bağlayır → serverdə saxlanan JSON.
Future<Map<String, Object?>> wrapDataKey(
  AccountKeys k,
  String password, {
  KdfParams params = const KdfParams(),
}) async {
  final salt = _random(16);
  final kek = await _passwordKey(password, salt, params);
  return {
    'v': _v,
    'kdf': 'argon2id',
    'm': params.memoryKiB,
    't': params.iterations,
    'p': params.parallelism,
    'salt': base64Encode(salt),
    'key': await seal(kek, await k.dataKey.extractBytes(), aad: 'dk'),
  };
}

/// Bağlanmış məlumat açarını parolla açır. Parol səhvdirsə [VaultException.wrongPassword].
/// `m/t/p` həddən kənardırsa ([KdfParams.fromWrap]) Argon2id işə düşmədən [VaultException.corrupt].
Future<SecretKey> unwrapDataKey(Map<String, Object?> w, String password) async {
  final p = KdfParams.fromWrap(w);
  try {
    final kek = await _passwordKey(
      password,
      base64Decode(w['salt'] as String),
      p,
    );
    return SecretKeyData(await open(kek, w['key'] as String, aad: 'dk'));
  } catch (_) {
    throw const VaultException(VaultException.wrongPassword);
  }
}

/// Gizli X25519 açarı məlumat açarı ilə şifrələnir (serverdə saxlanır).
Future<String> sealPrivateKey(AccountKeys k) async =>
    seal(k.dataKey, await k.exchange.extractPrivateKeyBytes(), aad: 'xsk');

Future<AccountKeys> keysFrom(SecretKey dataKey, String privateSealed) async {
  final seed = await open(dataKey, privateSealed, aad: 'xsk');
  final pair = await _x25519.newKeyPairFromSeed(seed);
  return AccountKeys(dataKey, pair, (await pair.extractPublicKey()).bytes);
}

// ---------------------------------------------------------------- möhürlü qutu (müəllim)

/// [recipientPublicKey]-ə (base64) şifrələyir: müvəqqəti X25519 + HKDF-SHA256 + AES-256-GCM.
/// Format: `base64(v ‖ müvəqqəti açıq açar(32) ‖ nonce ‖ şifrəli ‖ mac)`.
Future<String> sealFor(String recipientPublicKey, Object? json) async {
  final rpk = base64Decode(recipientPublicKey);
  final eph = await _x25519.newKeyPair();
  final ephPub = (await eph.extractPublicKey()).bytes;
  final key = await _boxKey(eph, rpk, ephPub, rpk);
  final inner = base64Decode(
    await seal(key, utf8.encode(jsonEncode(json)), aad: 'box'),
  );
  return base64Encode([_v, ...ephPub, ...inner.sublist(1)]);
}

/// [sealFor]-un tərsi, alıcının açar cütü ilə.
Future<Object?> openSealed(AccountKeys mine, String sealed) async {
  try {
    final b = base64Decode(sealed);
    if (b.length < 1 + 32 + 28 || b[0] != _v) {
      throw const VaultException(VaultException.corrupt);
    }
    final ephPub = b.sublist(1, 33);
    final key = await _boxKey(mine.exchange, ephPub, ephPub, mine.publicKey);
    final inner = base64Encode([_v, ...b.sublist(33)]);
    return jsonDecode(utf8.decode(await open(key, inner, aad: 'box')));
  } on VaultException {
    rethrow;
  } catch (_) {
    throw const VaultException(VaultException.corrupt);
  }
}

/// Ortaq sirr X25519([mine], [other]) → açar. Göndərən: mine = müvəqqəti cüt, other = alıcı;
/// alan: mine = alıcının cütü, other = müvəqqəti açar. Salt = müvəqqəti ‖ alıcının açıq açarı.
Future<SecretKey> _boxKey(
  SimpleKeyPair mine,
  List<int> other,
  List<int> ephPub,
  List<int> recipientPub,
) async {
  final shared = await _x25519.sharedSecretKey(
    keyPair: mine,
    remotePublicKey: SimplePublicKey(other, type: KeyPairType.x25519),
  );
  return _hkdf.deriveKey(
    secretKey: shared,
    nonce: [...ephPub, ...recipientPub],
    info: utf8.encode('lisany-teacher-v1'),
  );
}

// ---------------------------------------------------------------- telefonda saxlama

/// Açarların telefondakı yeri. Testdə yaddaşdakı saxtası işlənir.
abstract class KeyStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class SecureKeyStore implements KeyStore {
  const SecureKeyStore();
  static const _s = FlutterSecureStorage();

  @override
  Future<String?> read(String key) => _s.read(key: key);
  @override
  Future<void> write(String key, String value) =>
      _s.write(key: key, value: value);
  @override
  Future<void> delete(String key) => _s.delete(key: key);
}

class MemoryKeyStore implements KeyStore {
  final data = <String, String>{};
  @override
  Future<String?> read(String key) async => data[key];
  @override
  Future<void> write(String key, String value) async => data[key] = value;
  @override
  Future<void> delete(String key) async => data.remove(key);
}

const _kData = 'lisany.e2e.dk';
const _kExchange = 'lisany.e2e.xsk';
const _kUser = 'lisany.e2e.user';

/// Telefonda saxlanan açarlar (yalnız [userId] üçün; başqa hesabdırsa null).
Future<AccountKeys?> loadKeys(KeyStore s, String userId) async {
  try {
    if (await s.read(_kUser) != userId) return null;
    final dk = await s.read(_kData), xs = await s.read(_kExchange);
    if (dk == null || xs == null) return null;
    final pair = await _x25519.newKeyPairFromSeed(base64Decode(xs));
    return AccountKeys(
      SecretKeyData(base64Decode(dk)),
      pair,
      (await pair.extractPublicKey()).bytes,
    );
  } catch (_) {
    return null;
  }
}

Future<void> storeKeys(KeyStore s, String userId, AccountKeys k) async {
  await s.write(_kUser, userId);
  await s.write(_kData, base64Encode(await k.dataKey.extractBytes()));
  await s.write(
    _kExchange,
    base64Encode(await k.exchange.extractPrivateKeyBytes()),
  );
}

Future<void> forgetKeys(KeyStore s) async {
  for (final k in [_kUser, _kData, _kExchange]) {
    await s.delete(k);
  }
}
