import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app_state.dart';
import '../update/update_source.dart' show updateApiUrl, updateApiKey;
import 'account_api.dart';
import 'classroom.dart';
import 'progress_sync.dart';
import 'recovery_code.dart' as rc;
import 'vault.dart';

enum SyncStatus {
  idle,
  syncing,
  offline,
  error,

  /// Bu telefonda şifrələmə açarı yoxdur — parol yazılana qədər sinxron dayanıb.
  locked,
}

/// İstəyə bağlı hesab: giriş giriş açarı (passkey) ilədir, sessiyanı Supabase Auth cihazda
/// saxlayır; irəliləyiş serverlə birləşdirilir.
///
/// Uçdan-uca şifrə (`vault.dart`): serverə yalnız şifrəli irəliləyiş + reytinq rəqəmləri gedir.
/// Açar telefonda saxlanır; yeni telefonda giriş açarı ilə daxil olanda parol bir dəfə soruşulur
/// ([needsUnlock] → [unlock]). Qeydiyyat və bərpa parolu onsuz da bildiyi üçün soruşmur.
///
/// Sinxron həmişə eyni addımlardır: serverdəkini oxu → yerli ilə birləşdir ([mergeProgress]) →
/// fərq varsa tətbiq et / göndər. Göndərəndə başqa cihaz araya yazıbsa ([ProgressConflict]),
/// yenidən birləşdirib təkrar göndərir. Birləşmə birlik olduğu üçün heç bir cihazın qazancı itmir.
class AccountService extends ChangeNotifier with WidgetsBindingObserver {
  AccountService({
    required this._api,
    required this._state,
    this.debounce = const Duration(seconds: 4),
    DateTime Function()? clock,
    KeyStore? keyStore,
    this.kdf = const KdfParams(),
  }) : _clock = clock ?? DateTime.now,
       _keyStore = keyStore ?? const SecureKeyStore();

  final AccountApi? _api;
  final AppState _state;
  final Duration debounce;
  final DateTime Function() _clock;
  final KeyStore _keyStore;

  /// Parol açarının Argon2id parametrləri (testdə sürətli).
  final KdfParams kdf;

  AccountKeys? _keys;

  /// Daxil olunub, amma bu telefonda şifrələmə açarı yoxdur: parol lazımdır ([unlock]).
  bool get needsUnlock => signedIn && status == SyncStatus.locked;

  /// Bu telefondakı açarlar (müəllim nüsxələrini açmaq üçün).
  AccountKeys? get keys => _keys;

  /// Müəllimə gedən son nüsxələr: sinif id → [viewKey] (dəyişməyibsə göndərilmir).
  final Map<String, String> _pushed = {};
  List<JoinedClass>? _joined;
  DateTime? _joinedAt;

  /// Qoşulduğum siniflər — son yükləmədən (ev tapşırıqlarını göstərmək üçün). Sinxronla
  /// yenilənir ([_pushToTeachers], ən çox 30 dəqiqədən bir); boşdur = sinif yoxdur / hələ yüklənməyib.
  List<JoinedClass> get joinedClasses => _joined ?? _lastJoined;
  List<JoinedClass> _lastJoined = const [];

  static const _kActive = 'account.active';
  static const _kRev = 'account.rev';
  static const _kSynced = 'account.synced';
  static const _kProfile = 'account.profile';

  SharedPreferences? _prefs;
  Timer? _timer;
  StreamSubscription<void>? _lostSub;

  /// Gedən sinxron / açma / giriş bölməsi ([_exclusive]) — biri bitmədən o biri başlamır.
  Future<void>? _busy;

  /// Sinxron gedərkən yenisi istəndi: bitəndən sonra bir dəfə də işləyir.
  bool _again = false;
  String? _syncedKey; // son sinxronlanan irəliləyişin [progressKey]-i
  int _rev = 0;

  /// Backend klienti qurula bilmədi ([init]-də `_a.init()` yıxıldı).
  bool _initFailed = false;

  /// Backend qoşulmayıbsa (UPDATE_API_URL boş) və ya [init] onu qura bilmədisə false — UI hesabı
  /// təklif etmir. Yıxılmış klientlə qeydiyyat/giriş düymələri işləməz, ona görə görünməməlidir.
  bool get supported => _api != null && !_initFailed;

  bool signedIn = false;
  AccountProfile profile = const AccountProfile();
  SyncStatus status = SyncStatus.idle;
  DateTime? lastSynced;

  /// Sessiya istifadəçi istəmədən bitdi (hesab başqa cihazdan silinib və s.) — bu cihaz çıxarıldı.
  bool sessionRevoked = false;

  /// Menecerdə görünən giriş açarı adı.
  String get passkeyLabel =>
      profile.username == null ? 'Lisany' : '@${profile.username}';

  Future<void> init() async {
    final p = _prefs = await SharedPreferences.getInstance();
    if (!supported) return;
    try {
      await _a.init();
    } catch (_) {
      // Backend-i qura bilmədik (yaddaş xətası və s.) — app hesabsız işləsin, UI hesabı təklif etməsin.
      _initFailed = true;
      return;
    }
    final wasActive = p.getBool(_kActive) ?? false;
    signedIn = _a.hasSession;
    if (wasActive && !signedIn) {
      // Sessiya açılışda bərpa olunmadı (ləğv olunub / hesab silinib).
      sessionRevoked = true;
      await _clearLocal();
    }
    _rev = p.getInt(_kRev) ?? 0;
    _syncedKey = p.getString(_kSynced);
    final prof = p.getString(_kProfile);
    if (signedIn && prof != null) {
      try {
        profile = AccountProfile.fromJson(
          (jsonDecode(prof) as Map).cast<String, Object?>(),
        );
      } catch (_) {}
    }
    _lostSub = _a.sessionLost.listen((_) => unawaited(_onSessionLost()));
    _state.addListener(_onStateChanged);
    WidgetsBinding.instance.addObserver(this);
    if (signedIn) unawaited(sync());
  }

  AccountApi get _a => _api!;

  // ---------------------------------------------------------------- giriş / çıxış

  /// Yeni hesab. Bu cihazın irəliləyişi hesaba yazılır. Bərpa kodunu qaytarır.
  ///
  /// Ad seçilibsə dərhal qoyulur; ad alınmasa (tutulub və s.) hesab yenə də yaranır,
  /// xəta [usernameError]-a yazılır — adı sonra profildə seçmək olar.
  Future<String> signup({
    required String password,
    String? username,
    String? code,
  }) async {
    code ??= rc.newRecoveryCode();
    await _a.signUp(code, password);
    usernameError = null;
    await _signedIn(password: password);
    if (username != null && username.isNotEmpty) {
      try {
        await updateProfile(
          username: username,
          share: profile.shareProgress,
          leaderboard: profile.inLeaderboard,
        );
      } on AccountException catch (e) {
        usernameError = e;
      }
    }
    return code;
  }

  /// Qeydiyyatda ad qoyula bilmədisə səbəbi.
  AccountException? usernameError;

  /// Giriş açarı ilə daxil ol (menecer açarı özü təklif edir).
  Future<void> signInWithPasskey() async {
    await _a.signInWithPasskey();
    await _signedIn();
  }

  /// Giriş açarı itib: bərpa kodu + parol. Sonra [registerPasskey] ilə yenisini yarat.
  Future<void> recover(String code, String password) async {
    await _a.signInWithRecovery(code, password);
    await _signedIn(password: password);
  }

  Future<void> registerPasskey() => _a.registerPasskey(passkeyLabel);
  Future<List<PasskeyInfo>> passkeys() => _a.passkeys();
  Future<void> deletePasskey(String id) => _a.deletePasskey(id);

  /// [password] məlumdursa (qeydiyyat, bərpa) açarlar dərhal qurulur/açılır.
  Future<void> _signedIn({String? password}) async {
    signedIn = true;
    sessionRevoked = false;
    _syncedKey = null;
    _keys = null;
    final p = _prefs ??= await SharedPreferences.getInstance();
    await p.setBool(_kActive, true);
    notifyListeners();
    try {
      var snap = await _a.me();
      profile = snap.profile;
      _rev = snap.rev;
      await _persist();
      await _exclusive(() async {
        snap = await _ensureKeys(snap, password);
        if (_keys != null) await _syncWith(snap);
      });
      unawaited(_drainAgain());
    } on AccountException catch (e) {
      if (e.code == 'no_account') {
        // Bu Auth istifadəçisi app hesabı deyil (məs. admin e-poçtu).
        await logout();
        rethrow;
      }
      // Daxil olunub, sinxron sonra təkrarlanır (qeydiyyatda bərpa kodu itməsin).
      await _fail(e);
    }
  }

  /// Cihazdan çıx: irəliləyiş telefonda qalır, hesab serverdə qalır.
  Future<void> logout() async {
    await _clearLocal();
    notifyListeners();
    await _a.signOut();
  }

  Future<void> _clearLocal() async {
    _timer?.cancel();
    signedIn = false;
    _keys = null;
    _pushed.clear();
    _joined = null;
    _lastJoined = const [];
    try {
      await forgetKeys(_keyStore);
    } catch (_) {}
    profile = const AccountProfile();
    _rev = 0;
    _syncedKey = null;
    status = SyncStatus.idle;
    lastSynced = null;
    final p = _prefs ??= await SharedPreferences.getInstance();
    for (final k in [_kActive, _kRev, _kSynced, _kProfile]) {
      await p.remove(k);
    }
  }

  Future<void> _onSessionLost() async {
    if (!signedIn) return;
    sessionRevoked = true;
    await _clearLocal();
    notifyListeners();
  }

  Future<void> deleteAccount(String password) async {
    await _a.deleteAccount(password);
    await _clearLocal();
    notifyListeners();
  }

  // ---------------------------------------------------------------- hesab ayarları

  Future<void> updateProfile({
    required String? username,
    required bool share,
    required bool leaderboard,
  }) async {
    profile = await _a.updateProfile(
      username: username,
      share: share,
      leaderboard: leaderboard,
    );
    await _persist();
    notifyListeners();
  }

  /// Parol dəyişəndə məlumat açarı yeni parolla yenidən bağlanır (eyni sorğuda).
  ///
  /// Açar hələ yüklənməyibsə (açılışdakı sinxron bitməyib, oflayn idi) əvvəl köhnə parolla açılır —
  /// yoxsa `keyWrap: null` gedir və server `bad_keys` ilə rədd edir.
  Future<void> changePassword(String oldPassword, String newPassword) async {
    if (_keys == null) await unlock(oldPassword);
    final k = _keys;
    await _a.changePassword(
      oldPassword,
      newPassword,
      k == null ? null : await wrapDataKey(k, newPassword, params: kdf),
    );
  }

  Future<String> newRecoveryCode(String password) =>
      _a.newRecoveryCode(password);

  // ---------------------------------------------------------------- paylaşma

  Future<Leaderboard> leaderboard() => _a.leaderboard();
  Future<FriendsList> friends() => _a.friends();
  Future<PublicProfile> publicProfile(String username) => _a.profile(username);
  Future<bool> addFriend(String username) => _a.addFriend(username);
  Future<void> removeFriend(String username) => _a.removeFriend(username);

  // ---------------------------------------------------------------- müəllim modu

  /// Siniflər və şagird razılığı (`classroom.dart`).
  Classroom get classroom => Classroom(_a.rpc, () => _keys);

  /// Sinfə qoşulur (razılıq): ilk nüsxə müəllimin açarı ilə şifrələnib dərhal gedir.
  /// [showName] — sinif yoldaşlarına da görün (sinif lövhəsi). Qaytarır: bu ikinci razılıq
  /// yazıldımı (qoşulma uğurlu olub, amma bu addım alınmayıbsa false — lövhədə yenidən açılır).
  Future<bool> joinClass(
    String code,
    ClassPreview p, {
    bool showName = false,
  }) async {
    final key = p.teacherKey;
    if (key == null) throw const AccountException('teacher_no_key');
    await classroom.join(code, key, _state.exportProgress());
    await refreshClasses();
    if (!showName) return true;
    try {
      await classroom.showMe(p.id, true);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Qoşulduğum sinifləri (və ev tapşırıqlarını) indi yenidən yüklə. Alınmasa növbəti sinxron edir.
  Future<void> refreshClasses() async {
    try {
      _joined = _lastJoined = await classroom.myClasses();
      _joinedAt = _clock();
      notifyListeners();
    } catch (_) {
      _joined = null;
    }
  }

  Future<void> leaveClass(String id) async {
    await classroom.leave(id);
    _pushed.remove(id);
    _joined = null;
    _lastJoined = [
      for (final c in _lastJoined)
        if (c.id != id) c,
    ];
    notifyListeners();
  }

  /// Sinxrondan sonra: qoşulduğum siniflərin müəllimlərinə yenilənmiş nüsxə (dəyişibsə).
  Future<void> _pushToTeachers(Map<String, Object?> progress) async {
    try {
      final now = _clock();
      if (_joined == null ||
          _joinedAt == null ||
          now.difference(_joinedAt!) > const Duration(minutes: 30)) {
        _joined = _lastJoined = await classroom.myClasses();
        _joinedAt = now;
        notifyListeners();
      }
      final view = teacherView(progress);
      final k = viewKey(view);
      for (final c in _joined!) {
        if (_pushed[c.id] == k) continue;
        await classroom.push(c, view);
        _pushed[c.id] = k;
      }
    } catch (_) {
      // Növbəti sinxronda yenidən cəhd olunur.
    }
  }

  // ---------------------------------------------------------------- şifrə açarları

  /// Açarları hazırlayır: telefonda varsa götürür; yoxdursa [password] ilə serverdəkini açır
  /// və ya (ilk dəfə) yaradır. Parol yoxdursa status [SyncStatus.locked] olur.
  Future<AccountSnapshot> _ensureKeys(
    AccountSnapshot snap,
    String? password,
  ) async {
    final uid = _a.userId;
    if (uid == null) throw const AccountException('session');
    var k = _keys ?? await loadKeys(_keyStore, uid);
    // Başqa telefon açarları ilk dəfə qurubsa, buradakı köhnədir.
    if (k != null &&
        snap.publicKey != null &&
        k.publicKeyB64 != snap.publicKey) {
      k = null;
    }
    if (k == null && password != null) {
      if (snap.keyWrap != null && snap.privateEnc != null) {
        k = await _unwrap(snap, password);
      } else {
        final fresh = await newAccountKeys();
        try {
          await _a.setKeys(
            password: password,
            keyWrap: await wrapDataKey(fresh, password, params: kdf),
            publicKey: fresh.publicKeyB64,
            privateEnc: await sealPrivateKey(fresh),
          );
          k = fresh;
        } on AccountException catch (e) {
          if (e.code != 'keys_exist') rethrow;
          // Başqa telefon eyni anda qurdu — onunkunu aç.
          snap = await _a.me();
          k = await _unwrap(snap, password);
        }
      }
      await storeKeys(_keyStore, uid, k);
    }
    _keys = k;
    if (k == null) {
      status = SyncStatus.locked;
      notifyListeners();
    }
    return snap;
  }

  Future<AccountKeys> _unwrap(AccountSnapshot snap, String password) async {
    try {
      final dk = await unwrapDataKey(snap.keyWrap!, password);
      return await keysFrom(dk, snap.privateEnc!);
    } on VaultException {
      throw const AccountException('bad_password');
    }
  }

  /// Yeni telefonda: parolla şifrələmə açarını açır və sinxronu başladır.
  ///
  /// Gedən sinxronu gözləyir ([_exclusive]): əvvəl bayrağı yoxlamadan öz sinxronunu başladırdı və
  /// iki sinxron eyni anda gedirdi — birinin `finally`-si kilidi o biri bitmədən açırdı (audit 1.3).
  Future<void> unlock(String password) async {
    try {
      await _exclusive(() async {
        final snap = await _ensureKeys(await _a.me(), password);
        if (_keys == null) throw const AccountException('bad_password');
        status = SyncStatus.idle;
        notifyListeners();
        await _syncWith(snap);
      });
    } finally {
      unawaited(_drainAgain());
    }
  }

  /// Serverdəki irəliləyiş (şifrəsi açılmış). Açılmırsa [VaultException] — üstünə yazmırıq.
  Future<Map<String, Object?>> _remote(
    String? enc,
    Map<String, Object?> legacy,
  ) async {
    if (enc == null) return legacy;
    final v = await openJson(_keys!.dataKey, enc, aad: _a.userId ?? '');
    return v is Map ? v.cast<String, Object?>() : const {};
  }

  // ---------------------------------------------------------------- sinxron

  void _onStateChanged() {
    if (!signedIn) return;
    // Ürək bərpası kimi sinxronlanmayan dəyişikliklər göndərmə yaratmır.
    if (progressKey(_state.exportProgress()) == _syncedKey) return;
    _timer?.cancel();
    _timer = Timer(debounce, () => unawaited(sync()));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!signedIn) return;
    if (state == AppLifecycleState.resumed) {
      final last = lastSynced;
      if (last == null || _clock().difference(last).inMinutes >= 1) {
        unawaited(sync());
      }
    } else if (state == AppLifecycleState.paused && _timer?.isActive == true) {
      // Fonda keçəndə gözləyən dəyişikliyi dərhal göndər.
      _timer!.cancel();
      unawaited(sync());
    }
  }

  /// Serverlə birləşdirir. Xətalar [status]-a yazılır, atılmır. Başqa sinxron/açma gedirsə, o
  /// bitəndən sonra bir dəfə də işləyir.
  Future<void> sync() async {
    if (!signedIn) return;
    if (_busy != null) {
      _again = true;
      return;
    }
    _timer?.cancel();
    await _exclusive(() async {
      try {
        var snap = await _a.me();
        profile = snap.profile;
        snap = await _ensureKeys(snap, null);
        if (_keys != null) await _syncWith(snap);
      } on AccountException catch (e) {
        await _fail(e);
      }
    });
    await _drainAgain();
  }

  /// [body]-ni tək işlədir: gedən bölmə ([_busy]) bitənə qədər gözləyir.
  Future<T> _exclusive<T>(Future<T> Function() body) async {
    for (var running = _busy; running != null; running = _busy) {
      await running;
    }
    final done = Completer<void>();
    _busy = done.future;
    try {
      return await body();
    } finally {
      _busy = null;
      done.complete();
    }
  }

  /// Bölmə gedərkən istənmiş sinxron.
  Future<void> _drainAgain() async {
    if (!_again) return;
    _again = false;
    await sync();
  }

  Future<void> _syncWith(AccountSnapshot snap) async {
    var serverRev = snap.rev;
    var enc = snap.progressEnc;
    var legacy = snap.progress;
    status = SyncStatus.syncing;
    notifyListeners();
    try {
      for (var attempt = 0; attempt < 4; attempt++) {
        final Map<String, Object?> server;
        try {
          server = await _remote(enc, legacy);
        } on VaultException {
          // Serverdəki açılmadı — onu heç vaxt üstündən yazmırıq.
          status = SyncStatus.error;
          notifyListeners();
          return;
        }
        final local = _state.exportProgress();
        final merged = mergeProgress(local, server);
        final mk = progressKey(merged);
        if (mk != progressKey(local)) _state.importProgress(merged);
        // Köhnə açıq irəliləyiş hələ serverdədirsə, şifrəli yazı onu silir.
        if (mk != progressKey(server) || enc == null) {
          try {
            serverRev = await _a.saveProgress(
              await sealJson(_keys!.dataKey, merged, aad: _a.userId ?? ''),
              progressSummary(merged),
              serverRev,
            );
          } on ProgressConflict catch (c) {
            enc = c.progressEnc;
            legacy = c.progress;
            serverRev = c.rev;
            continue;
          } on AccountException catch (e) {
            if (e.code != 'rate_limited') rethrow;
            // Server istifadəçi üzrə ~2 s-də bir yazı qəbul edir (başqa cihaz indicə yazıb). Xəta deyil:
            // birləşmə artıq telefondadır, yazı [debounce]-dan sonra təkrarlanır.
            status = SyncStatus.idle;
            notifyListeners();
            _timer?.cancel();
            _timer = Timer(debounce, () => unawaited(sync()));
            return;
          }
        }
        unawaited(_pushToTeachers(merged));
        _rev = serverRev;
        _syncedKey = mk;
        status = SyncStatus.idle;
        lastSynced = _clock();
        await _persist();
        notifyListeners();
        return;
      }
      status = SyncStatus.error;
      notifyListeners();
    } on AccountException catch (e) {
      await _fail(e);
    }
  }

  Future<void> _fail(AccountException e) async {
    if (e.code == 'session' || e.code == 'no_account') {
      // Hesab başqa cihazdan silinib və ya sessiya ləğv olunub.
      sessionRevoked = true;
      await _clearLocal();
      notifyListeners();
      unawaited(_a.signOut());
      return;
    }
    status = e.code == AccountException.network
        ? SyncStatus.offline
        : SyncStatus.error;
    notifyListeners();
  }

  Future<void> _persist() async {
    if (!signedIn) return;
    final p = _prefs ??= await SharedPreferences.getInstance();
    await p.setInt(_kRev, _rev);
    _syncedKey == null
        ? await p.remove(_kSynced)
        : await p.setString(_kSynced, _syncedKey!);
    await p.setString(_kProfile, jsonEncode(profile.toJson()));
  }

  @override
  void dispose() {
    _timer?.cancel();
    unawaited(_lostSub?.cancel());
    _state.removeListener(_onStateChanged);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}

/// Hesab da yeniləmə ilə eyni backend-dədir (`UPDATE_API_URL`). Testlər saxtası ilə əvəzləyir.
AccountService accountService = AccountService(
  api: SupabaseAccountApi.create(updateApiUrl, updateApiKey),
  state: appState,
);

/// Server/klient xəta kodunun mətni.
String accountErrorText(Object e) {
  if (e is! AccountException) return 'Gözlənilməz xəta oldu.';
  return switch (e.code) {
    AccountException.network => 'İnternet yoxdur və ya server cavab vermir.',
    'bad_credentials' => 'Bərpa kodu və ya parol səhvdir.',
    'weak_password' => 'Parol ən azı 8 simvol olmalıdır.',
    'long_password' => 'Parol çox uzundur.',
    'bad_username' =>
      'Ad 3–20 simvol olmalıdır: kiçik latın hərfi, rəqəm, _ və nöqtə.',
    'reserved_username' => 'Bu ad ayrılıb, başqasını seç.',
    'username_taken' => 'Bu ad artıq tutulub.',
    'rate_limited' => 'Çox cəhd oldu. Bir az sonra yenidən yoxla.',
    'need_username' => 'Dost əlavə etmək üçün əvvəl özünə ad seç.',
    'not_found' => 'Belə istifadəçi tapılmadı və ya irəliləyişini gizlədib.',
    'friend_not_found' =>
      'Belə istifadəçi tapılmadı və ya irəliləyişini gizlədib. Gizli profili ad ilə əlavə etmək '
          'olmur: qoy o səni əlavə etsin, sorğunu burada qəbul edərsən.',
    'in_class' =>
      'Sinifdə ad lazımdır: müəllim şagirdini, şagird müəllimini adla tanıyır, ona görə adı silmək '
          'olmur. Adı dəyişə bilərsən; silmək üçün əvvəl sinifdən ayrıl (müəllimsənsə, siniflərini sil).',
    'self' => 'Özünü dost kimi əlavə edə bilməzsən.',
    'limit' => 'Dost sayı həddə çatıb (200).',
    'signup_closed' => 'Qeydiyyat hazırda bağlıdır.',
    'no_account' => 'Bu giriş Lisany hesabı deyil.',
    'admin_account' => 'Admin hesabı app-dan silinmir.',
    'session' => 'Sessiya bitib. Yenidən daxil ol.',
    'bad_password' => 'Parol səhvdir.',
    AccountException.locked =>
      'İrəliləyiş şifrəlidir: əvvəl Hesab ekranında parolunu yaz.',
    'passkey_cancelled' => 'Giriş açarı ləğv edildi.',
    'passkey_none' =>
      'Bu cihazda Lisany giriş açarı tapılmadı. Bərpa kodu ilə daxil ol.',
    'passkey_unknown' =>
      'Bu giriş açarı artıq hesaba bağlı deyil. Bərpa kodu ilə daxil ol.',
    'passkey_exists' => 'Bu menecerdə artıq bu hesabın giriş açarı var.',
    'passkey_unsupported' =>
      'Bu cihaz giriş açarını dəstəkləmir. Bərpa kodu ilə daxil ol.',
    'passkey_no_provider' =>
      'Giriş açarını saxlamaq üçün parol meneceri yoxdur. '
          '${isApplePlatform ? 'Ayarlar → Ümumi → Avtomatik doldurma və parollar-da Parollar və ya Bitwarden-i aç.' : 'Google hesabı və ya Bitwarden-i (Ayarlar → Parollar) qoş.'}',
    'passkey_domain' =>
      'App giriş açarı üçün serverə bağlana bilmədi (domen təsdiqi).',
    'passkey_failed' => 'Giriş açarı alınmadı. Yenidən yoxla.',
    _ => 'Serverdə xəta oldu. Bir az sonra yenidən yoxla.',
  };
}

/// Giriş açarını saxlayan sistem meneceri platformaya görə fərqlidir: iOS-da Apple Parollar (iCloud
/// Açar Zənciri), Android-də Google Parol Meneceri. Mətnlərdə Android adını iOS istifadəçisinə
/// göstərmə — App Store başqa platformanın adını çəkən mətni rədd edə bilər (2.3.10).
bool get isApplePlatform => defaultTargetPlatform == TargetPlatform.iOS;

/// «Apple Parollar» / «Google Parol Meneceri».
String get systemPasswordManager =>
    isApplePlatform ? 'Apple Parollar' : 'Google Parol Meneceri';
