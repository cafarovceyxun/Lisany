/// Yeniləmənin məlumat modelləri və qərar məntiqi (təmiz Dart — testlənir).
///
/// Backend: `backend/supabase/migrations/*_lisany_releases.sql` — `lisany_releases` (hər build bir
/// sətir) və `lisany_update_policy` (məcburi yeniləmə həddi); kanallar `*_lisany_store_channels.sql`.
library;

/// Build-in haradan gəldiyi. APK özü endirib quraşdırır, mağaza build-i istifadəçini mağazaya göndərir.
enum UpdateChannel {
  /// Play-dən kənar APK (`tool/release_android.sh`).
  apk('android_apk'),

  /// Google Play build-i (`--dart-define=LISANY_CHANNEL=play`).
  play('android_play'),

  /// App Store build-i (iOS).
  appStore('ios');

  /// `lisany_releases.platform` / `lisany_update_policy.platform`.
  final String platform;
  const UpdateChannel(this.platform);

  bool get isStore => this != apk;

  /// Mağaza düyməsinin adı.
  String get storeName => switch (this) {
    apk => '',
    play => 'Google Play',
    appStore => 'App Store',
  };

  /// «… yenilə» düyməsi üçün yerlik hal: «Google Play-də», «App Store-da».
  String get storeIn => switch (this) {
    apk => '',
    play => 'Google Play-də',
    appStore => 'App Store-da',
  };
}

/// `lisany_releases`-in dərc olunmuş bir sətri.
class ReleaseInfo {
  final int versionCode;
  final String versionName;

  /// `lisany-apk` bucket-indəki yol, məs. `android/lisany-7.apk`. Mağaza kanalında boşdur.
  final String apkPath;

  /// Mağaza kanalında 0 (faylı mağaza verir).
  final int size;
  final String sha256;
  final int minSdk;
  final List<String> notes;
  final int rolloutPercent;
  final DateTime? publishedAt;

  const ReleaseInfo({
    required this.versionCode,
    required this.versionName,
    this.apkPath = '',
    this.size = 0,
    this.sha256 = '',
    this.minSdk = 24,
    this.notes = const [],
    this.rolloutPercent = 100,
    this.publishedAt,
  });

  factory ReleaseInfo.fromJson(Map<String, dynamic> j) => ReleaseInfo(
    versionCode: (j['version_code'] as num).toInt(),
    versionName: j['version_name'] as String,
    apkPath: j['apk_path'] as String? ?? '',
    size: (j['apk_size'] as num?)?.toInt() ?? 0,
    sha256: (j['apk_sha256'] as String? ?? '').toLowerCase(),
    minSdk: (j['min_sdk'] as num?)?.toInt() ?? 24,
    notes: [
      for (final n in (j['release_notes'] as List?) ?? const [])
        if (n is String && n.trim().isNotEmpty) n.trim(),
    ],
    rolloutPercent: ((j['rollout_percent'] as num?)?.toInt() ?? 100).clamp(
      0,
      100,
    ),
    publishedAt: DateTime.tryParse(j['published_at'] as String? ?? ''),
  );

  Map<String, dynamic> toJson() => {
    'version_code': versionCode,
    'version_name': versionName,
    'apk_path': apkPath,
    'apk_size': size,
    'apk_sha256': sha256,
    'min_sdk': minSdk,
    'release_notes': notes,
    'rollout_percent': rolloutPercent,
    'published_at': publishedAt?.toIso8601String(),
  };
}

/// `lisany_update_policy` sətri.
class UpdatePolicy {
  /// Bundan kiçik versionCode-lu build-lər işləməyə davam etməməlidir.
  final int minSupportedVersionCode;

  /// Məcburi yeniləmə ekranındakı izah (boşdursa standart mətn).
  final String? message;

  /// Mağaza kanalında app-ın mağaza səhifəsi (https). Boşdursa yeniləmə təklif olunmur.
  final String? storeUrl;

  const UpdatePolicy({
    this.minSupportedVersionCode = 0,
    this.message,
    this.storeUrl,
  });

  factory UpdatePolicy.fromJson(Map<String, dynamic> j) => UpdatePolicy(
    minSupportedVersionCode:
        (j['min_supported_version_code'] as num?)?.toInt() ?? 0,
    message: _trimmed(j['message']),
    storeUrl: switch (_trimmed(j['store_url'])) {
      final u? when u.startsWith('https://') => u,
      _ => null,
    },
  );

  static String? _trimmed(Object? v) =>
      v is String && v.trim().isNotEmpty ? v.trim() : null;

  Map<String, dynamic> toJson() => {
    'min_supported_version_code': minSupportedVersionCode,
    'message': message,
    'store_url': storeUrl,
  };
}

/// Serverdən bir dəfəlik oxunuş — keşdə də bu formada saxlanır.
class UpdateSnapshot {
  final List<ReleaseInfo> releases;
  final UpdatePolicy policy;
  const UpdateSnapshot(this.releases, this.policy);

  factory UpdateSnapshot.fromJson(Map<String, dynamic> j) => UpdateSnapshot(
    [
      for (final r in (j['releases'] as List? ?? const []))
        ReleaseInfo.fromJson((r as Map).cast<String, dynamic>()),
    ],
    UpdatePolicy.fromJson(
      (j['policy'] as Map? ?? const {}).cast<String, dynamic>(),
    ),
  );

  Map<String, dynamic> toJson() => {
    'releases': [for (final r in releases) r.toJson()],
    'policy': policy.toJson(),
  };
}

enum UpdateKind {
  /// Bu build təzədir və ya bilmirik.
  none,

  /// Yeni versiya var — istifadəçi təxirə sala bilər.
  optional,

  /// Bu build `min_supported_version_code`-dan aşağıdır — bloklayan ekran.
  required,
}

class UpdateDecision {
  final UpdateKind kind;
  final ReleaseInfo? release;
  const UpdateDecision(this.kind, [this.release]);
  static const none = UpdateDecision(UpdateKind.none);
}

/// Hansı versiyanın təklif olunacağı.
///
/// - [rolloutBucket] 0–99, quraşdırmaya bağlı sabit təsadüfi ədəd. Sətrin `rollout_percent`-i
///   ondan böyükdürsə bu cihaz həmin buraxılışı alır — mərhələli paylama. Yeni buraxılış hələ
///   bu cihaza çatmayıbsa, ondan əvvəlki (tam paylanmış) buraxılış təklif olunur.
/// - Məcburi yeniləmə rollout-a və "ötür"-ə baxmır. Həddə çatan dərc olunmuş versiya yoxdursa
///   (admin səhvi) heç nə tələb olunmur — istifadəçini çıxışsız ekranda qoymuruq.
/// - [skippedVersionCode]: istifadəçi "bu versiyanı ötür" deyib; yalnız [ignoreSkip] olmadıqda.
/// - Mağaza kanalında ([UpdateChannel.isStore]) fayl/minSdk yoxlanmır (mağaza özü bilir), amma
///   `store_url` yoxdursa heç nə təklif olunmur — düymə heç yerə aparmazdı.
UpdateDecision decideUpdate({
  required int currentVersionCode,
  required int sdkInt,
  required UpdateSnapshot snapshot,
  required int rolloutBucket,
  UpdateChannel channel = UpdateChannel.apk,
  int? skippedVersionCode,
  bool ignoreSkip = false,
}) {
  if (currentVersionCode <= 0) return UpdateDecision.none;
  final store = channel.isStore;
  if (store && snapshot.policy.storeUrl == null) return UpdateDecision.none;
  final newer =
      snapshot.releases
          .where(
            (r) =>
                r.versionCode > currentVersionCode &&
                (store || (r.minSdk <= sdkInt && r.size > 0)),
          )
          .toList()
        ..sort((a, b) => b.versionCode.compareTo(a.versionCode));
  if (newer.isEmpty) return UpdateDecision.none;

  final minSupported = snapshot.policy.minSupportedVersionCode;
  if (currentVersionCode < minSupported) {
    final target = newer.where((r) => r.versionCode >= minSupported);
    if (target.isNotEmpty) {
      return UpdateDecision(UpdateKind.required, target.first);
    }
  }

  final eligible = newer.where((r) => rolloutBucket < r.rolloutPercent);
  if (eligible.isEmpty) return UpdateDecision.none;
  final pick = eligible.first;
  if (!ignoreSkip && skippedVersionCode == pick.versionCode) {
    return UpdateDecision.none;
  }
  return UpdateDecision(UpdateKind.optional, pick);
}

/// 129 MB → "129 MB", 850 KB → "0.8 MB".
String formatMb(int bytes) {
  final mb = bytes / (1024 * 1024);
  return mb >= 10 ? '${mb.round()} MB' : '${mb.toStringAsFixed(1)} MB';
}
