import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'update_models.dart';
import 'update_platform.dart';
import 'update_source.dart';

enum UpdatePhase {
  /// Hələ yoxlanmayıb (və ya yoxlama sakit uğursuz oldu).
  idle,
  checking,
  upToDate,
  available,
  downloading,
  verifying,

  /// Fayl endirilib və yoxlanıb — quraşdırmağa hazırdır.
  ready,

  /// Android "naməlum tətbiqləri quraşdır" icazəsi lazımdır.
  needsPermission,

  /// Sistemin quraşdırma pəncərəsi açıqdır.
  installing,
  failed,
}

/// Tətbiqdaxili yeniləmənin vəziyyəti və axını.
///
/// APK kanalı: yoxla → (təklif / məcburi) → endir (Range ilə davam) → yoxla (SHA-256, ölçü, paket,
/// versiya, imza) → icazə → PackageInstaller.
/// Mağaza kanalı (Google Play / App Store): yoxla → (təklif / məcburi) → mağaza səhifəsini aç.
/// Serverdən oxunan sonuncu cavab keşdə saxlanır, ona görə məcburi yeniləmə internetsiz açılışda
/// da qüvvədədir.
class AppUpdater extends ChangeNotifier with WidgetsBindingObserver {
  AppUpdater({
    required this._platform,
    required this._source,
    DateTime Function()? now,
    Random? random,
  }) : _now = now ?? DateTime.now,
       _random = random ?? Random();

  static const checkInterval = Duration(hours: 6);
  static const _kBucket = 'update.rolloutBucket';
  static const _kSkipped = 'update.skippedVersion';
  static const _kLastCheck = 'update.lastCheckMs';
  static const _kCache = 'update.snapshot';
  static final _fileRe = RegExp(r'^lisany-(\d+)\.apk(\.part)?$');

  final UpdatePlatform _platform;
  final UpdateSource? _source;
  final DateTime Function() _now;
  final Random _random;

  SharedPreferences? _prefs;
  AppVersion? _version;
  UpdateSnapshot? _snapshot;
  int _bucket = 0;
  int? _skipped;
  bool _ignoreSkip = false;
  DateTime? _lastCheck;
  Directory? _dir;
  String? _verifiedPath;
  CancelToken? _cancel;
  StreamSubscription<InstallEvent>? _sub;
  Timer? _installWatch;
  Future<void>? _init;

  UpdateDecision _decision = UpdateDecision.none;
  UpdatePhase _phase = UpdatePhase.idle;
  int _received = 0;
  int _total = 0;
  UpdateError? _error;

  /// Android/iOS + backend ünvanı verilib. Deyilsə UI yeniləmə barədə heç nə göstərmir.
  bool get supported => _source != null && _version != null;
  AppVersion? get version => _version;
  UpdateChannel get channel => _version?.channel ?? UpdateChannel.apk;

  /// Yeniləməni mağaza verir — endirmə/quraşdırma yoxdur, yalnız mağaza səhifəsi.
  bool get isStore => channel.isStore;
  UpdateDecision get decision => _decision;
  ReleaseInfo? get release => _decision.release;
  bool get isRequired => _decision.kind == UpdateKind.required;
  bool get hasUpdate => _decision.kind != UpdateKind.none;
  UpdatePhase get phase => _phase;
  int get received => _received;
  int get total => _total;
  double? get progress => _total > 0 ? _received / _total : null;
  UpdateError? get error => _error;
  String? get policyMessage => _snapshot?.policy.message;
  DateTime? get lastCheck => _lastCheck;

  bool get busy => const {
    UpdatePhase.checking,
    UpdatePhase.downloading,
    UpdatePhase.verifying,
    UpdatePhase.installing,
  }.contains(_phase);

  /// Lokal vəziyyəti yükləyir (şəbəkəsiz, sürətli). Təkrar çağırış eyni Future-u qaytarır.
  /// Uğursuz cəhd keşdə qalmır — növbəti çağırış yenidən sınayır.
  Future<void> init() =>
      _init ??= _doInit().catchError((Object e, StackTrace s) {
        _init = null;
        Error.throwWithStackTrace(e, s);
      });

  Future<void> _doInit() async {
    if (_source == null) return;
    _version = await _platform.appInfo();
    if (_version == null) return;
    final p = _prefs = await SharedPreferences.getInstance();
    var bucket = p.getInt(_kBucket);
    if (bucket == null || bucket < 0 || bucket > 99) {
      bucket = _random.nextInt(100);
      await p.setInt(_kBucket, bucket);
    }
    _bucket = bucket;
    _skipped = p.getInt(_kSkipped);
    final last = p.getInt(_kLastCheck);
    _lastCheck = last == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(last);
    final cached = p.getString(_kCache);
    if (cached != null) {
      try {
        _snapshot = UpdateSnapshot.fromJson(
          (jsonDecode(cached) as Map).cast<String, dynamic>(),
        );
      } catch (_) {
        await p.remove(_kCache); // köhnə format — növbəti yoxlama əvəz edəcək
      }
    }
    WidgetsBinding.instance.addObserver(this);
    if (!isStore) {
      _sub = _platform.installEvents.listen(_onInstallEvent);
      _dir = await _platform.updatesDir();
      await _cleanup();
    }
    _recompute();
    if (hasUpdate) {
      _phase = await _downloaded(release!)
          ? UpdatePhase.ready
          : UpdatePhase.available;
    }
    notifyListeners();
  }

  /// Açılışda: son uğurlu yoxlamadan [checkInterval] keçibsə.
  Future<void> checkIfStale() async {
    await init();
    final last = _lastCheck;
    final age = last == null ? null : _now().difference(last);
    // Saat geri çəkilibsə (mənfi fərq) yenə yoxla.
    if (age == null || age.isNegative || age >= checkInterval) {
      await check();
    }
  }

  /// [manual]: istifadəçi özü "yoxla" dedi — "ötür"-ü nəzərə alma, xətanı göstər.
  Future<void> check({bool manual = false}) async {
    await init();
    if (!supported || busy) return;
    if (manual) _ignoreSkip = true;
    final before = _phase;
    _set(UpdatePhase.checking);
    try {
      final snap = await _source!.fetch(
        sdkInt: _version!.sdkInt,
        channel: channel,
      );
      _snapshot = snap;
      _lastCheck = _now();
      await _prefs?.setString(_kCache, jsonEncode(snap.toJson()));
      await _prefs?.setInt(_kLastCheck, _lastCheck!.millisecondsSinceEpoch);
      _error = null;
      _recompute();
      if (!hasUpdate) {
        _set(UpdatePhase.upToDate);
      } else if (await _downloaded(release!)) {
        _set(UpdatePhase.ready);
      } else {
        _set(UpdatePhase.available);
      }
    } on UpdateException catch (e) {
      _error = e.kind;
      if (hasUpdate) {
        // Keşdəki buraxılış hələ də keçərlidir.
        _set(before == UpdatePhase.ready ? before : UpdatePhase.available);
      } else {
        _set(manual ? UpdatePhase.failed : UpdatePhase.idle);
      }
    }
  }

  Future<void> download() async {
    final r = release;
    if (r == null || busy || isStore) return;
    final dest = _file(r);
    if (!await dest.exists()) {
      _cancel = CancelToken();
      _received = 0;
      _total = r.size;
      _error = null;
      _set(UpdatePhase.downloading);
      var lastPct = -1;
      try {
        await _source!.download(
          r,
          dest,
          cancel: _cancel!,
          onProgress: (got, total) {
            _received = got;
            _total = total;
            final pct = total > 0 ? got * 100 ~/ total : 0;
            if (pct != lastPct) {
              lastPct = pct;
              notifyListeners();
            }
          },
        );
      } on UpdateException catch (e) {
        if (_cancel?.isCancelled ?? false) {
          _set(UpdatePhase.available);
        } else {
          _error = e.kind;
          _set(UpdatePhase.failed);
        }
        return;
      } finally {
        _cancel = null;
      }
    }
    await _verify(dest, r);
  }

  /// Endirməni dayandırır; yarımçıq fayl qalır, növbəti dəfə davam edir.
  void cancelDownload() => _cancel?.cancel();

  Future<bool> _verify(File f, ReleaseInfo r) async {
    _set(UpdatePhase.verifying);
    try {
      final i = await _platform.inspect(f.path);
      UpdateError? problem;
      if (i.size != r.size || i.sha256.toLowerCase() != r.sha256) {
        problem = UpdateError.corrupt;
      } else if (!i.valid ||
          i.packageName != _version!.packageName ||
          i.versionCode != r.versionCode) {
        problem = UpdateError.wrongPackage;
      } else if (!i.sameSigner) {
        problem = UpdateError.wrongSigner;
      }
      if (problem != null) {
        await _delete(f);
        _error = problem;
        _set(UpdatePhase.failed);
        return false;
      }
      _verifiedPath = f.path;
      _error = null;
      _set(UpdatePhase.ready);
      return true;
    } catch (_) {
      _error = UpdateError.storage;
      _set(UpdatePhase.failed);
      return false;
    }
  }

  Future<void> install() async {
    final r = release;
    if (r == null || busy || isStore) return;
    final f = _file(r);
    if (!await f.exists()) return download();
    if (_verifiedPath != f.path && !await _verify(f, r)) return;
    if (!await _platform.canInstall()) {
      _set(UpdatePhase.needsPermission);
      return;
    }
    _set(UpdatePhase.installing);
    try {
      await _platform.install(f.path);
    } catch (e) {
      _error = UpdateError.installFailed;
      _set(UpdatePhase.failed);
    }
  }

  Future<void> openInstallSettings() => _platform.openInstallSettings();

  /// Mağaza kanalı: app-ın mağaza səhifəsini açır. Açılmadısa false (UI xəbər verir).
  Future<bool> openStore() async {
    final url = _snapshot?.policy.storeUrl;
    if (!isStore || url == null) return false;
    return _platform.openUrl(url);
  }

  /// "Bu versiyanı ötür" — yalnız könüllü yeniləmə üçün.
  Future<void> skip() async {
    final r = release;
    if (r == null || isRequired) return;
    _skipped = r.versionCode;
    _ignoreSkip = false;
    await _prefs?.setInt(_kSkipped, r.versionCode);
    _recompute();
    _set(UpdatePhase.idle);
  }

  void _onInstallEvent(InstallEvent e) {
    _installWatch?.cancel();
    switch (e.status) {
      case 'pendingUserAction':
      case 'success':
        break; // uğurda proses dəyişdirilir
      case 'aborted':
        _set(UpdatePhase.ready);
      default:
        _error = UpdateError.installFailed;
        _set(UpdatePhase.failed);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    if (_phase == UpdatePhase.needsPermission) {
      _platform.canInstall().then((ok) {
        if (ok && _phase == UpdatePhase.needsPermission) {
          _set(UpdatePhase.ready);
          install();
        }
      });
    } else if (_phase == UpdatePhase.installing) {
      // Təsdiq pəncərəsi nəticəsiz bağlandısa düymə geri qayıtsın.
      _installWatch?.cancel();
      _installWatch = Timer(const Duration(seconds: 3), () {
        if (_phase == UpdatePhase.installing) _set(UpdatePhase.ready);
      });
    }
  }

  void _recompute() {
    final v = _version;
    final s = _snapshot;
    _decision = v == null || s == null
        ? UpdateDecision.none
        : decideUpdate(
            currentVersionCode: v.versionCode,
            sdkInt: v.sdkInt,
            snapshot: s,
            rolloutBucket: _bucket,
            channel: v.channel,
            skippedVersionCode: _skipped,
            ignoreSkip: _ignoreSkip,
          );
  }

  Future<bool> _downloaded(ReleaseInfo r) async =>
      !isStore && await _file(r).exists();

  File _file(ReleaseInfo r) =>
      File('${_dir!.path}/lisany-${r.versionCode}.apk');

  /// Artıq quraşdırılmış (və ya köhnə) versiyaların faylları yer tutmasın.
  Future<void> _cleanup() async {
    final dir = _dir;
    if (dir == null) return;
    try {
      await for (final e in dir.list()) {
        final m = _fileRe.firstMatch(e.uri.pathSegments.last);
        if (e is File &&
            m != null &&
            int.parse(m.group(1)!) <= _version!.versionCode) {
          await _delete(e);
        }
      }
    } catch (_) {}
  }

  Future<void> _delete(File f) async {
    try {
      if (await f.exists()) await f.delete();
    } catch (_) {}
  }

  void _set(UpdatePhase p) {
    _phase = p;
    notifyListeners();
  }

  @override
  void dispose() {
    _installWatch?.cancel();
    _sub?.cancel();
    if (_version != null) WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}

/// App-ın yeganə nüsxəsi. Testlər saxta platforma/mənbə ilə əvəz edə bilər.
AppUpdater appUpdater = AppUpdater(
  platform: MethodChannelUpdatePlatform(),
  source: SupabaseUpdateSource.create(updateApiUrl, updateApiKey),
);
