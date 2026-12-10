// Supabase passkey API-si hələ `@experimental`-dır (beta) — bilərəkdən işlədirik.
// ignore_for_file: experimental_member_use
import 'dart:async';
import 'dart:io';

import 'package:passkeys/authenticator.dart';
import 'package:passkeys/types.dart' as pk;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../update/update_source.dart' show backendBaseUri;
import 'recovery_code.dart';

/// Server xəta kodları (`lisany_accounts` miqrasiyasındakı `{"error": ...}`) + klient xətaları.
class AccountException implements Exception {
  final String code;

  const AccountException(this.code);

  /// Klient tərəfi: internet yoxdur / server cavab vermir.
  static const network = 'network';

  /// Gözlənilməz HTTP cavabı.
  static const server = 'server';

  /// Bu telefonda şifrələmə açarı yoxdur — əvvəl parolla açmaq lazımdır.
  static const locked = 'locked';

  @override
  String toString() => 'AccountException($code)';
}

/// Serverdəki hesab məlumatı (irəliləyişsiz).
class AccountProfile {
  final String? username;
  final bool shareProgress;
  final bool inLeaderboard;

  /// Moderasiya ilə gizlədilib: reytinqdə və axtarışda görünmür.
  final bool hidden;

  const AccountProfile({
    this.username,
    this.shareProgress = false,
    this.inLeaderboard = true,
    this.hidden = false,
  });

  factory AccountProfile.fromJson(Map<String, Object?> j) => AccountProfile(
    username: j['username'] as String?,
    shareProgress: j['share_progress'] == true,
    inLeaderboard: j['in_leaderboard'] != false,
    hidden: j['hidden'] == true,
  );

  Map<String, Object?> toJson() => {
    'username': username,
    'share_progress': shareProgress,
    'in_leaderboard': inLeaderboard,
    'hidden': hidden,
  };
}

/// `lisany_me` cavabındakı `account`.
class AccountSnapshot {
  final AccountProfile profile;

  /// Köhnə (şifrəsiz) irəliləyiş — yalnız uçdan-uca şifrədən əvvəlki hesablarda, ilk şifrəli
  /// yazıda server onu boşaldır.
  final Map<String, Object?> progress;
  final int rev;

  /// Şifrəli irəliləyiş (`vault.dart`). null = hələ yazılmayıb.
  final String? progressEnc;

  /// Parolla bağlanmış məlumat açarı; null = açarlar hələ qurulmayıb.
  final Map<String, Object?>? keyWrap;
  final String? publicKey, privateEnc;

  const AccountSnapshot(
    this.profile,
    this.progress,
    this.rev, {
    this.progressEnc,
    this.keyWrap,
    this.publicKey,
    this.privateEnc,
  });

  factory AccountSnapshot.fromJson(Map<String, Object?> j) => AccountSnapshot(
    AccountProfile.fromJson(j),
    j['progress'] is Map
        ? (j['progress'] as Map).cast<String, Object?>()
        : const {},
    j['rev'] is int ? j['rev'] as int : 0,
    progressEnc: j['progress_enc'] as String?,
    keyWrap: j['key_wrap'] is Map
        ? (j['key_wrap'] as Map).cast<String, Object?>()
        : null,
    publicKey: j['public_key'] as String?,
    privateEnc: j['private_enc'] as String?,
  );
}

/// Başqasına görünən xülasə (reytinq, dostlar, profil).
class PublicSummary {
  final String username;
  final int lessonsDone, crowns, xp, streak;
  final int? rank;
  const PublicSummary({
    required this.username,
    this.lessonsDone = 0,
    this.crowns = 0,
    this.xp = 0,
    this.streak = 0,
    this.rank,
  });

  factory PublicSummary.fromJson(Map<String, Object?> j) => PublicSummary(
    username: j['username'] as String? ?? '',
    lessonsDone: _i(j['lessons_done']),
    crowns: _i(j['crowns']),
    xp: _i(j['xp']),
    streak: _i(j['streak']),
    rank: j['rank'] is int ? j['rank'] as int : null,
  );
}

class PublicProfile {
  final PublicSummary summary;

  /// Dərs nömrəsi → keçilmiş səviyyə (1..5).
  final Map<int, int> lessonLevels;
  final bool isMe, isFriend, requestSent, requestReceived;
  const PublicProfile(
    this.summary,
    this.lessonLevels, {
    this.isMe = false,
    this.isFriend = false,
    this.requestSent = false,
    this.requestReceived = false,
  });

  factory PublicProfile.fromJson(Map<String, Object?> j) => PublicProfile(
    PublicSummary.fromJson(j),
    {
      if (j['lesson_levels'] is Map)
        for (final e in (j['lesson_levels'] as Map).entries)
          if (int.tryParse('${e.key}') case final n? when e.value is int)
            n: e.value as int,
    },
    isMe: j['is_me'] == true,
    isFriend: j['is_friend'] == true,
    requestSent: j['request_sent'] == true,
    requestReceived: j['request_received'] == true,
  );
}

class Leaderboard {
  final List<PublicSummary> top;

  /// Özüm (reytinqdəyəmsə).
  final PublicSummary? me;
  const Leaderboard(this.top, this.me);
}

class FriendsList {
  final List<PublicSummary> friends;
  final List<String> incoming, outgoing;
  const FriendsList(this.friends, this.incoming, this.outgoing);
}

int _i(Object? v) => v is int ? v : 0;

/// Hesaba bağlı giriş açarı (passkey) — serverdəki siyahıdan.
class PasskeyInfo {
  final String id;

  /// Server açarı yaradan menecerdən özü qoyur (məs. "Bitwarden").
  final String? name;
  final DateTime createdAt;
  final DateTime? lastUsedAt;
  const PasskeyInfo(this.id, this.name, this.createdAt, [this.lastUsedAt]);
}

/// Server irəliləyişi başqa cihazdan yenilənib: bunu birləşdir və yenidən göndər.
class ProgressConflict implements Exception {
  /// Köhnə şifrəsiz irəliləyiş (varsa).
  final Map<String, Object?> progress;
  final int rev;

  /// Serverdəki şifrəli irəliləyiş.
  final String? progressEnc;
  const ProgressConflict(this.progress, this.rev, [this.progressEnc]);
}

/// Hesab: Supabase Auth sessiyası + `lisany_*` RPC-ləri. Testdə saxtası qoyulur.
///
/// Giriş giriş açarı ilədir (Bitwarden / Google Parol Meneceri avtomatik təklif edir). Hesabın
/// e-poçtu bərpa kodundan törəyən gizli ünvandır ([recoveryEmail]) — kod + parol bərpa yoludur.
abstract class AccountApi {
  /// Backend-ə qoşulur, cihazda saxlanan sessiyanı bərpa edir.
  Future<void> init();
  bool get hasSession;

  /// Sessiya istifadəçi istəmədən bitdi (hesab silinib, sessiya ləğv olunub).
  Stream<void> get sessionLost;

  /// Daxil olmuş istifadəçinin id-si (açarlar və şifrə konteksti üçün).
  String? get userId;

  /// Yeni hesab: e-poçt = [recoveryEmail]([recoveryCode]). Uğurda sessiya açılır.
  Future<void> signUp(String recoveryCode, String password);
  Future<void> signInWithPasskey();

  /// Bərpa: kod + parol ilə daxil olur (sonra yeni giriş açarı yaratmaq olar).
  Future<void> signInWithRecovery(String recoveryCode, String password);

  /// Daxil olmuş hesaba bu cihazın menecerində giriş açarı yaradır.
  /// [label] — menecerdə görünən ad (`@ad` və ya `Lisany`).
  Future<void> registerPasskey(String label);
  Future<List<PasskeyInfo>> passkeys();
  Future<void> deletePasskey(String id);
  Future<void> signOut();

  Future<AccountSnapshot> me();

  /// Şifrəli irəliləyiş + açıq xülasə (reytinq rəqəmləri). Yeni `rev` qaytarır.
  /// Server başqa versiyadadırsa [ProgressConflict] atır.
  Future<int> saveProgress(
    String progressEnc,
    Map<String, Object?> summary,
    int rev,
  );

  /// Uçdan-uca açarları ilk dəfə qoyur (server parolu yoxlayır). Artıq varsa `keys_exist`.
  Future<void> setKeys({
    required String password,
    required Map<String, Object?> keyWrap,
    required String publicKey,
    required String privateEnc,
  });
  Future<AccountProfile> updateProfile({
    required String? username,
    required bool share,
    required bool leaderboard,
  });

  /// [keyWrap] — məlumat açarı yeni parolla bağlanmış (açarlar qurulubsa məcburidir).
  Future<void> changePassword(
    String oldPassword,
    String newPassword,
    Map<String, Object?>? keyWrap,
  );

  /// Köhnə kod ölür, yenisini qaytarır.
  Future<String> newRecoveryCode(String password);
  Future<void> deleteAccount(String password);

  Future<PublicProfile> profile(String username);
  Future<Leaderboard> leaderboard();
  Future<FriendsList> friends();

  /// true = artıq dostsunuz (qarşı tərəf də göndərmişdi), false = sorğu göndərildi.
  Future<bool> addFriend(String username);
  Future<void> removeFriend(String username);

  /// Başqa `lisany_*` RPC-ləri (müəllim modu — `classroom.dart`). `{"error": kod}` →
  /// [AccountException].
  Future<Map<String, Object?>> rpc(String fn, [Map<String, Object?>? args]);
}

/// Menecerdə görünən adı dəyişir. GoTrue `user.name`-ə hesabın e-poçtunu qoyur, bizdə o gizli
/// `r-…@lisany.invalid` ünvanıdır — Bitwarden-də onu göstərmək həm çirkin, həm də lazımsızdır.
/// `user.id` dəyişmir (server açarı ona görə tanıyır).
class _LabeledAuthenticator implements pk.PasskeyAuthenticatorInterface {
  _LabeledAuthenticator(this._inner, this._label);
  final pk.PasskeyAuthenticatorInterface _inner;
  final String _label;

  @override
  Future<pk.RegisterResponseType> register(pk.RegisterRequestType r) =>
      _inner.register(
        pk.RegisterRequestType(
          challenge: r.challenge,
          relyingParty: r.relyingParty,
          user: pk.UserType(displayName: _label, name: _label, id: r.user.id),
          excludeCredentials: r.excludeCredentials,
          authSelectionType: r.authSelectionType,
          pubKeyCredParams: r.pubKeyCredParams,
          timeout: r.timeout,
          attestation: r.attestation,
          prf: r.prf,
          mediation: r.mediation,
        ),
      );

  @override
  Future<pk.AuthenticateResponseType> authenticate(
    pk.AuthenticateRequestType r,
  ) => _inner.authenticate(r);

  @override
  Future<void> signalUnknownCredential(
    pk.SignalUnknownCredentialRequestType r,
  ) => _inner.signalUnknownCredential(r);

  @override
  Future<void> signalAllAcceptedCredentials(
    pk.SignalAllAcceptedCredentialsRequestType r,
  ) => _inner.signalAllAcceptedCredentials(r);
}

class SupabaseAccountApi implements AccountApi {
  SupabaseAccountApi._(this._url, this._anonKey);
  final String _url, _anonKey;
  final _authenticator = PasskeyAuthenticator();
  final _lost = StreamController<void>.broadcast();
  bool _signingOut = false;

  /// URL/açar boşdursa və ya HTTPS deyilsə null — hesab sistemi söndürülür, UI onu təklif etmir.
  static SupabaseAccountApi? create(String url, String key) {
    final u = backendBaseUri(url);
    if (u == null || key.isEmpty) return null;
    final s = u.toString();
    return SupabaseAccountApi._(
      s.endsWith('/') ? s.substring(0, s.length - 1) : s,
      key,
    );
  }

  SupabaseClient get _c => Supabase.instance.client;
  GoTrueClient get _auth => _c.auth;

  @override
  Future<void> init() async {
    await Supabase.initialize(
      url: _url,
      publishableKey: _anonKey,
      authOptions: const FlutterAuthClientOptions(detectSessionInUri: false),
    );
    _auth.onAuthStateChange.listen((s) {
      if (s.event == AuthChangeEvent.signedOut && !_signingOut) {
        _lost.add(null);
      }
    }, onError: (_) {});
  }

  @override
  bool get hasSession => _auth.currentSession != null;

  @override
  Stream<void> get sessionLost => _lost.stream;

  @override
  String? get userId => _auth.currentUser?.id;

  /// Bütün xətaları [AccountException]-a çevirir.
  Future<T> _guard<T>(Future<T> Function() f) async {
    try {
      return await f().timeout(const Duration(seconds: 30));
    } on AccountException {
      rethrow;
    } on ProgressConflict {
      rethrow;
    } on pk.AuthenticatorException catch (e) {
      throw AccountException(_passkeyCode(e));
    } on AuthException catch (e) {
      throw AccountException(_authCode(e));
    } on PostgrestException catch (e) {
      throw AccountException(
        e.code == 'PGRST301' || e.code == '401' ? 'session' : 'server',
      );
    } on SocketException {
      throw const AccountException(AccountException.network);
    } on HttpException {
      throw const AccountException(AccountException.network);
    } on TimeoutException {
      throw const AccountException(AccountException.network);
    } on HandshakeException {
      throw const AccountException(AccountException.network);
    } on FormatException {
      throw const AccountException(AccountException.server);
    } catch (e) {
      // http paketinin ClientException-ı və s. (birbaşa import etmirik)
      if ('${e.runtimeType}'.contains('ClientException')) {
        throw const AccountException(AccountException.network);
      }
      throw const AccountException(AccountException.server);
    }
  }

  static String _passkeyCode(pk.AuthenticatorException e) => switch (e) {
    pk.PasskeyAuthCancelledException() => 'passkey_cancelled',
    pk.NoCredentialsAvailableException() ||
    pk.CredentialNotAuthenticatedException() => 'passkey_none',
    pk.DomainNotAssociatedException() => 'passkey_domain',
    pk.ExcludeCredentialsCanNotBeRegisteredException() => 'passkey_exists',
    pk.DeviceNotSupportedException() ||
    pk.PasskeyUnsupportedException() => 'passkey_unsupported',
    pk.NoCreateOptionException() ||
    pk.MissingGoogleSignInException() ||
    pk.SyncAccountNotAvailableException() => 'passkey_no_provider',
    pk.TimeoutException() => 'passkey_cancelled',
    _ => 'passkey_failed',
  };

  static String _authCode(AuthException e) {
    if (e is AuthRetryableFetchException) return AccountException.network;
    if (e is AuthSessionMissingException) return 'session';
    // before_user_created hook-unun mesajları (miqrasiyadakı lisany_before_user_created)
    if (e.message.contains('signup_closed')) return 'signup_closed';
    if (e.statusCode == '429' || e.message.contains('rate_limited')) {
      return 'rate_limited';
    }
    return switch (e.code) {
      'invalid_credentials' => 'bad_credentials',
      'weak_password' => 'weak_password',
      'user_already_exists' || 'email_exists' => 'exists',
      'over_request_rate_limit' => 'rate_limited',
      'session_not_found' || 'refresh_token_not_found' => 'session',
      'webauthn_credential_not_found' ||
      'passkey_not_found' ||
      'credential_not_found' => 'passkey_unknown',
      _ => 'server',
    };
  }

  /// RPC: `{"error": ...}` → [AccountException] (`conflict` istisnadır, onu çağıran oxuyur).
  Future<Map<String, Object?>> _rpc(String fn, [Map<String, Object?>? args]) =>
      _guard(() async {
        final r = await _c.rpc<dynamic>(fn, params: args);
        if (r is! Map) throw const AccountException(AccountException.server);
        final m = r.cast<String, Object?>();
        final err = m['error'];
        if (err is String && err != 'conflict') throw AccountException(err);
        return m;
      });

  static Map<String, Object?> _map(Object? v) => v is Map
      ? v.cast<String, Object?>()
      : throw const AccountException(AccountException.server);

  static String _str(Object? v) =>
      v is String ? v : throw const AccountException(AccountException.server);

  @override
  Future<void> signUp(String recoveryCode, String password) => _guard(() async {
    final r = await _auth.signUp(
      email: recoveryEmail(recoveryCode),
      password: password,
    );
    // Server e-poçt təsdiqini tələb edirsə (autoconfirm söndürülüb) sessiya gəlmir.
    if (r.session == null) {
      throw const AccountException(AccountException.server);
    }
  });

  @override
  Future<void> signInWithPasskey() =>
      _guard(() => _auth.signInWithPasskey(_authenticator));

  @override
  Future<void> signInWithRecovery(String recoveryCode, String password) =>
      _guard(
        () => _auth.signInWithPassword(
          email: recoveryEmail(recoveryCode),
          password: password,
        ),
      );

  @override
  Future<void> registerPasskey(String label) => _guard(
    () => _auth.registerPasskey(
      _LabeledAuthenticator(_authenticator, label),
      friendlyName: label,
    ),
  );

  @override
  Future<List<PasskeyInfo>> passkeys() => _guard(
    () async => [
      for (final p in await _auth.passkey.list())
        PasskeyInfo(p.id, p.friendlyName, p.createdAt, p.lastUsedAt),
    ],
  );

  @override
  Future<void> deletePasskey(String id) =>
      _guard(() => _auth.passkey.delete(passkeyId: id));

  @override
  Future<void> signOut() async {
    _signingOut = true;
    try {
      await _auth.signOut().timeout(const Duration(seconds: 10));
    } catch (_) {
      // Oflayn və ya hesab artıq silinib: sessiya cihazdan onsuz da silinir.
    } finally {
      _signingOut = false;
    }
  }

  @override
  Future<AccountSnapshot> me() async =>
      AccountSnapshot.fromJson(_map((await _rpc('lisany_me'))['account']));

  @override
  Future<int> saveProgress(
    String progressEnc,
    Map<String, Object?> summary,
    int rev,
  ) async {
    final r = await _rpc('lisany_save_progress', {
      'p_progress_enc': progressEnc,
      'p_summary': summary,
      'p_base_rev': rev,
    });
    if (r['error'] == 'conflict') {
      throw ProgressConflict(
        r['progress'] is Map ? _map(r['progress']) : const {},
        r['rev'] as int? ?? 0,
        r['progress_enc'] as String?,
      );
    }
    return r['rev'] as int? ??
        (throw const AccountException(AccountException.server));
  }

  @override
  Future<AccountProfile> updateProfile({
    required String? username,
    required bool share,
    required bool leaderboard,
  }) async => AccountProfile.fromJson(
    _map(
      (await _rpc('lisany_update_profile', {
        'p_username': username,
        'p_share': share,
        'p_leaderboard': leaderboard,
      }))['account'],
    ),
  );

  @override
  Future<void> setKeys({
    required String password,
    required Map<String, Object?> keyWrap,
    required String publicKey,
    required String privateEnc,
  }) => _rpc('lisany_set_keys', {
    'p_password': password,
    'p_key_wrap': keyWrap,
    'p_public_key': publicKey,
    'p_private_enc': privateEnc,
  });

  @override
  Future<void> changePassword(
    String oldPassword,
    String newPassword,
    Map<String, Object?>? keyWrap,
  ) => _rpc('lisany_change_password', {
    'p_old': oldPassword,
    'p_new': newPassword,
    'p_key_wrap': keyWrap,
  });

  @override
  Future<String> newRecoveryCode(String password) async => _str(
    (await _rpc('lisany_new_recovery_code', {
      'p_password': password,
    }))['recovery_code'],
  );

  @override
  Future<void> deleteAccount(String password) async {
    await _rpc('lisany_delete_account', {'p_password': password});
    await signOut();
  }

  @override
  Future<PublicProfile> profile(String username) async =>
      PublicProfile.fromJson(
        await _rpc('lisany_profile', {'p_username': username}),
      );

  @override
  Future<Leaderboard> leaderboard() async {
    final r = await _rpc('lisany_leaderboard', {'p_limit': 100});
    return Leaderboard([
      if (r['top'] is List)
        for (final e in r['top'] as List)
          if (e is Map) PublicSummary.fromJson(e.cast<String, Object?>()),
    ], r['me'] is Map ? PublicSummary.fromJson(_map(r['me'])) : null);
  }

  @override
  Future<FriendsList> friends() async {
    final r = await _rpc('lisany_friends');
    List<String> names(Object? v) => [
      if (v is List)
        for (final e in v)
          if (e is String) e,
    ];
    return FriendsList(
      [
        if (r['friends'] is List)
          for (final e in r['friends'] as List)
            if (e is Map) PublicSummary.fromJson(e.cast<String, Object?>()),
      ],
      names(r['incoming']),
      names(r['outgoing']),
    );
  }

  @override
  Future<bool> addFriend(String username) async =>
      (await _rpc('lisany_friend_add', {'p_username': username}))['status'] ==
      'friends';

  @override
  Future<void> removeFriend(String username) =>
      _rpc('lisany_friend_remove', {'p_username': username});

  @override
  Future<Map<String, Object?>> rpc(String fn, [Map<String, Object?>? args]) =>
      _rpc(fn, args);
}
