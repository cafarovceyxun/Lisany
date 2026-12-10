import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:lisany/data/update/app_updater.dart';
import 'package:lisany/data/update/update_models.dart';
import 'package:lisany/data/update/update_platform.dart';
import 'package:lisany/data/update/update_source.dart';
import 'package:lisany/theme.dart';
import 'package:lisany/widgets/common.dart';
import 'package:lisany/widgets/update_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _sha = 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';

ReleaseInfo rel(
  int code, {
  int rollout = 100,
  int minSdk = 24,
  int size = 10,
  List<String> notes = const [],
}) => ReleaseInfo(
  versionCode: code,
  versionName: '1.0.$code',
  apkPath: 'android/lisany-$code.apk',
  size: size,
  sha256: _sha,
  minSdk: minSdk,
  rolloutPercent: rollout,
  notes: notes,
);

UpdateSnapshot snap(List<ReleaseInfo> r, {int min = 0, String? store}) =>
    UpdateSnapshot(
      r,
      UpdatePolicy(minSupportedVersionCode: min, storeUrl: store),
    );

/// Mağaza sətri: faylı yoxdur (apk_* null).
ReleaseInfo storeRel(int code, {List<String> notes = const []}) =>
    ReleaseInfo(versionCode: code, versionName: '1.0.$code', notes: notes);

const _appStoreUrl = 'https://apps.apple.com/app/id123';

class FakePlatform implements UpdatePlatform {
  FakePlatform(
    this.dir, {
    this.versionCode = 5,
    this.channel = UpdateChannel.apk,
  });
  final Directory dir;
  int versionCode;
  UpdateChannel channel;
  final opened = <String>[];
  bool openResult = true;
  bool canInstallValue = true;
  String? installedPath;
  int installCalls = 0;
  ApkInspection Function(String path)? inspectOverride;
  final events = StreamController<InstallEvent>.broadcast();

  /// Verilibsə növbəti `appInfo` bir dəfə bu xətanı atır.
  Object? appInfoError;

  @override
  Future<AppVersion?> appInfo() async {
    final err = appInfoError;
    if (err != null) {
      appInfoError = null;
      throw err;
    }
    return _appInfo();
  }

  AppVersion _appInfo() => AppVersion(
    packageName: 'com.cafarovceyxun.lisany',
    versionCode: versionCode,
    versionName: '1.0.$versionCode',
    sdkInt: channel == UpdateChannel.appStore ? 0 : 34,
    channel: channel,
  );
  @override
  Future<bool> openUrl(String url) async {
    opened.add(url);
    return openResult;
  }

  @override
  Future<bool> canInstall() async => canInstallValue;
  @override
  Future<void> openInstallSettings() async {}
  @override
  Future<ApkInspection> inspect(String path) async {
    if (inspectOverride != null) return inspectOverride!(path);
    final code = int.parse(RegExp(r'lisany-(\d+)').firstMatch(path)!.group(1)!);
    return ApkInspection(
      sha256: _sha,
      size: await File(path).length(),
      valid: true,
      packageName: 'com.cafarovceyxun.lisany',
      versionCode: code,
      sameSigner: true,
    );
  }

  @override
  Future<void> install(String path) async {
    installCalls++;
    installedPath = path;
  }

  @override
  Stream<InstallEvent> get installEvents => events.stream;
  @override
  Future<Directory> updatesDir() async => dir;
}

class FakeSource implements UpdateSource {
  FakeSource(this.snapshot);
  UpdateSnapshot snapshot;
  bool fail = false;
  int fetches = 0;
  UpdateChannel? lastChannel;
  @override
  Future<UpdateSnapshot> fetch({
    required int sdkInt,
    required UpdateChannel channel,
  }) async {
    fetches++;
    lastChannel = channel;
    if (fail) throw const UpdateException(UpdateError.network);
    return snapshot;
  }

  @override
  Future<void> download(
    ReleaseInfo release,
    File dest, {
    required void Function(int, int) onProgress,
    required CancelToken cancel,
  }) async {
    if (fail) throw const UpdateException(UpdateError.network);
    await dest.writeAsBytes(List.filled(release.size, 7));
    onProgress(release.size, release.size);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('decideUpdate', () {
    UpdateDecision d(
      UpdateSnapshot s, {
      int current = 5,
      int bucket = 50,
      int? skipped,
      bool ignoreSkip = false,
      int sdk = 34,
      UpdateChannel channel = UpdateChannel.apk,
    }) => decideUpdate(
      currentVersionCode: current,
      sdkInt: sdk,
      snapshot: s,
      rolloutBucket: bucket,
      channel: channel,
      skippedVersionCode: skipped,
      ignoreSkip: ignoreSkip,
    );

    test('yeni versiya yoxdursa heç nə', () {
      expect(d(snap([rel(5), rel(4)])).kind, UpdateKind.none);
      expect(d(snap([])).kind, UpdateKind.none);
    });

    test('ən yeni uyğun versiya təklif olunur', () {
      final r = d(snap([rel(6), rel(8), rel(7)]));
      expect(r.kind, UpdateKind.optional);
      expect(r.release!.versionCode, 8);
    });

    test('mərhələli paylama: cihaz çatmayıbsa əvvəlki versiya', () {
      final s = snap([rel(8, rollout: 20), rel(7)]);
      expect(d(s, bucket: 19).release!.versionCode, 8);
      expect(d(s, bucket: 20).release!.versionCode, 7);
      expect(d(snap([rel(8, rollout: 0)])).kind, UpdateKind.none);
    });

    test('minSdk-i uyğun gəlməyən build seçilmir', () {
      final r = d(snap([rel(8, minSdk: 35), rel(7)]), sdk: 34);
      expect(r.release!.versionCode, 7);
    });

    test('ötürülən versiya göstərilmir, əl ilə yoxlamada göstərilir', () {
      final s = snap([rel(8)]);
      expect(d(s, skipped: 8).kind, UpdateKind.none);
      expect(d(s, skipped: 8, ignoreSkip: true).kind, UpdateKind.optional);
      expect(d(snap([rel(9)]), skipped: 8).kind, UpdateKind.optional);
    });

    test('məcburi yeniləmə rollout-a və ötürməyə baxmır', () {
      final r = d(snap([rel(8, rollout: 0)], min: 7), bucket: 99, skipped: 8);
      expect(r.kind, UpdateKind.required);
      expect(r.release!.versionCode, 8);
    });

    test('həddə çatan versiya dərc olunmayıbsa bloklamır', () {
      final r = d(snap([rel(6)], min: 9));
      expect(r.kind, UpdateKind.optional);
      expect(r.release!.versionCode, 6);
    });

    test('naməlum versiya (0) heç vaxt köhnə sayılmır', () {
      expect(d(snap([rel(8)], min: 9), current: 0).kind, UpdateKind.none);
    });

    test('mağaza: faylsız sətir təklif olunur, minSdk-yə baxılmır', () {
      final s = snap([storeRel(8)], store: _appStoreUrl);
      final r = d(s, sdk: 0, channel: UpdateChannel.appStore);
      expect(r.kind, UpdateKind.optional);
      expect(r.release!.versionCode, 8);
      // APK kanalı eyni faylsız sətri seçmir.
      expect(d(s).kind, UpdateKind.none);
    });

    test('mağaza: link yoxdursa heç nə təklif olunmur (məcburi də)', () {
      final s = snap([storeRel(8)], min: 8);
      expect(d(s, channel: UpdateChannel.play).kind, UpdateKind.none);
    });

    test('mağaza: məcburi yeniləmə', () {
      final s = snap([storeRel(8)], min: 7, store: _appStoreUrl);
      expect(d(s, channel: UpdateChannel.appStore).kind, UpdateKind.required);
    });

    test('kanal: iOS App Store, Android define=play Play, qalanı APK', () {
      expect(channelFor(ios: true, define: 'play'), UpdateChannel.appStore);
      expect(channelFor(ios: false, define: 'play'), UpdateChannel.play);
      expect(channelFor(ios: false, define: ''), UpdateChannel.apk);
      expect(UpdateChannel.play.platform, 'android_play');
      expect(UpdateChannel.appStore.platform, 'ios');
    });

    test('store_url yalnız https', () {
      expect(
        UpdatePolicy.fromJson({'store_url': 'http://x.test'}).storeUrl,
        isNull,
      );
      expect(UpdatePolicy.fromJson({'store_url': ' '}).storeUrl, isNull);
      expect(
        UpdatePolicy.fromJson({'store_url': _appStoreUrl}).storeUrl,
        _appStoreUrl,
      );
    });

    test('mağaza sətri JSON-dan (apk_* null)', () {
      final r = ReleaseInfo.fromJson({
        'version_code': 9,
        'version_name': '1.1.0',
        'apk_path': null,
        'apk_size': null,
        'apk_sha256': null,
        'min_sdk': 24,
        'release_notes': ['X'],
        'rollout_percent': 100,
        'published_at': null,
      });
      expect(r.size, 0);
      expect(r.apkPath, '');
    });

    test('JSON gediş-qayıdış', () {
      final s = UpdateSnapshot([
        rel(8, notes: ['Yeni dərslər']),
      ], const UpdatePolicy(minSupportedVersionCode: 3, message: 'X'));
      final back = UpdateSnapshot.fromJson(
        jsonDecode(jsonEncode(s.toJson())) as Map<String, dynamic>,
      );
      expect(back.releases.single.notes, ['Yeni dərslər']);
      expect(back.policy.minSupportedVersionCode, 3);
      expect(back.policy.message, 'X');
    });
  });

  group('AppUpdater (mağaza)', () {
    late Directory tmp;
    late FakePlatform platform;
    late FakeSource source;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      tmp = await Directory.systemTemp.createTemp('upd');
      platform = FakePlatform(tmp, channel: UpdateChannel.appStore);
      source = FakeSource(snap([storeRel(6)], store: _appStoreUrl));
    });
    tearDown(() => tmp.delete(recursive: true));

    test('yoxla → mağazanı aç; endirmə/quraşdırma yoxdur', () async {
      final u = AppUpdater(platform: platform, source: source);
      await u.check();
      expect(source.lastChannel, UpdateChannel.appStore);
      expect(u.isStore, isTrue);
      expect(u.phase, UpdatePhase.available);
      await u.download();
      await u.install();
      expect(u.phase, UpdatePhase.available);
      expect(platform.installCalls, 0);
      expect(await u.openStore(), isTrue);
      expect(platform.opened, [_appStoreUrl]);
    });

    test('APK kanalında mağaza açılmır', () async {
      platform.channel = UpdateChannel.apk;
      final u = AppUpdater(platform: platform, source: source);
      await u.check();
      expect(await u.openStore(), isFalse);
      expect(platform.opened, isEmpty);
    });
  });

  group('AppUpdater', () {
    late Directory tmp;
    late FakePlatform platform;
    late FakeSource source;
    AppUpdater make() =>
        AppUpdater(platform: platform, source: source, random: Random(1));

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      tmp = await Directory.systemTemp.createTemp('upd');
      platform = FakePlatform(tmp);
      source = FakeSource(
        snap([
          rel(6, notes: ['Yeni']),
        ]),
      );
    });
    tearDown(() => tmp.delete(recursive: true));

    test('uğursuz init keşdə qalmır, təkrar çağırış yenidən sınayır', () async {
      platform.appInfoError = StateError('kanal hazır deyil');
      final u = make();
      await expectLater(u.init(), throwsStateError);
      expect(u.supported, isFalse);
      await u.init();
      expect(u.supported, isTrue);
      expect(u.version?.versionCode, 5);
    });

    test('backend yoxdursa söndürülür', () async {
      final u = AppUpdater(platform: platform, source: null);
      await u.init();
      expect(u.supported, isFalse);
      await u.check();
      expect(u.phase, UpdatePhase.idle);
    });

    test('yoxla → endir → yoxla → quraşdır', () async {
      final u = make();
      await u.check();
      expect(u.phase, UpdatePhase.available);
      expect(u.release!.versionCode, 6);
      await u.download();
      expect(u.phase, UpdatePhase.ready);
      await u.install();
      expect(u.phase, UpdatePhase.installing);
      expect(platform.installedPath, endsWith('lisany-6.apk'));
      platform.events.add(const InstallEvent('aborted'));
      await Future<void>.delayed(Duration.zero);
      expect(u.phase, UpdatePhase.ready);
    });

    test('SHA uyğun gəlmirsə fayl silinir', () async {
      platform.inspectOverride = (p) => ApkInspection(
        sha256: 'b' * 64,
        size: 10,
        valid: true,
        packageName: 'com.cafarovceyxun.lisany',
        versionCode: 6,
        sameSigner: true,
      );
      final u = make();
      await u.check();
      await u.download();
      expect(u.phase, UpdatePhase.failed);
      expect(u.error, UpdateError.corrupt);
      expect(File('${tmp.path}/lisany-6.apk').existsSync(), isFalse);
    });

    test('başqa açarla imzalanmış APK quraşdırılmır', () async {
      platform.inspectOverride = (p) => ApkInspection(
        sha256: _sha,
        size: 10,
        valid: true,
        packageName: 'com.cafarovceyxun.lisany',
        versionCode: 6,
        sameSigner: false,
      );
      final u = make();
      await u.check();
      await u.download();
      expect(u.error, UpdateError.wrongSigner);
      await u.install();
      expect(platform.installCalls, 0);
    });

    test('versionCode cədvəldəkindən fərqlidirsə rədd edilir', () async {
      platform.inspectOverride = (p) => ApkInspection(
        sha256: _sha,
        size: 10,
        valid: true,
        packageName: 'com.cafarovceyxun.lisany',
        versionCode: 5,
        sameSigner: true,
      );
      final u = make();
      await u.check();
      await u.download();
      expect(u.error, UpdateError.wrongPackage);
    });

    test('icazə yoxdursa needsPermission', () async {
      platform.canInstallValue = false;
      final u = make();
      await u.check();
      await u.download();
      await u.install();
      expect(u.phase, UpdatePhase.needsPermission);
      expect(platform.installCalls, 0);
    });

    test('ötür → növbəti açılışda da göstərilmir', () async {
      final u = make();
      await u.check();
      await u.skip();
      expect(u.hasUpdate, isFalse);
      final again = make();
      await again.check();
      expect(again.hasUpdate, isFalse);
      await again.check(manual: true);
      expect(again.hasUpdate, isTrue);
    });

    test('məcburi yeniləmə keşdən internetsiz də qüvvədədir', () async {
      source.snapshot = snap([rel(6)], min: 6);
      final first = make();
      await first.check();
      expect(first.isRequired, isTrue);

      source.fail = true;
      final offline = make();
      await offline.init();
      expect(offline.isRequired, isTrue);
      await offline.check();
      expect(offline.isRequired, isTrue);
      expect(offline.phase, UpdatePhase.available);
    });

    test('yoxlama 6 saatdan bir', () async {
      var now = DateTime(2026, 12, 8, 10);
      final u = AppUpdater(platform: platform, source: source, now: () => now);
      await u.checkIfStale();
      await u.checkIfStale();
      expect(source.fetches, 1);
      now = now.add(const Duration(hours: 6));
      await u.checkIfStale();
      expect(source.fetches, 2);
    });

    test('quraşdırılmış versiyanın faylları silinir', () async {
      File('${tmp.path}/lisany-5.apk').writeAsBytesSync([1]);
      File('${tmp.path}/lisany-4.apk.part').writeAsBytesSync([1]);
      File('${tmp.path}/lisany-6.apk').writeAsBytesSync(List.filled(10, 7));
      final u = make();
      await u.check();
      expect(File('${tmp.path}/lisany-5.apk').existsSync(), isFalse);
      expect(File('${tmp.path}/lisany-4.apk.part').existsSync(), isFalse);
      // Artıq endirilmiş yeni versiya → dərhal hazır.
      expect(u.phase, UpdatePhase.ready);
    });
  });

  group('UI', () {
    setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
    late Directory tmp;
    late FakePlatform platform;
    late FakeSource source;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      tmp = Directory.systemTemp.createTempSync('ui');
      platform = FakePlatform(tmp);
      source = FakeSource(
        snap([
          rel(6, notes: ['Kitab 2-nin səsləri']),
        ]),
      );
      appUpdater = AppUpdater(platform: platform, source: source);
    });
    tearDown(() => tmp.deleteSync(recursive: true));

    // Şriftlər asset-dən asinxron yüklənir; test sonunda ağacı boşalt (bax mistake_test_screen_test).
    Future<void> fonts(WidgetTester t) async {
      await t.runAsync(() => Future.delayed(const Duration(milliseconds: 500)));
      await t.pump(const Duration(milliseconds: 300));
    }

    Future<void> done(WidgetTester t) async {
      await t.pumpWidget(const SizedBox());
      await t.pump();
    }

    Finder label(String s) => find.byWidgetPredicate(
      (w) =>
          w is Text && (w.data?.contains(s) ?? false) ||
          w is Text && (w.data?.contains(azUpper(s)) ?? false),
    );

    Widget app(Widget home) => MaterialApp(
      builder: (c, child) => UpdateGate(child: child!),
      home: Scaffold(body: home),
    );

    testWidgets('sətir: versiya və yeni versiya göstərilir', (t) async {
      await t.runAsync(() => appUpdater.check());
      await t.pumpWidget(app(const UpdateTile()));
      await fonts(t);
      expect(find.text('Versiya 1.0.5 (5)'), findsOneWidget);
      expect(find.textContaining('Yeni versiya: 1.0.6'), findsOneWidget);

      await t.tap(find.byType(UpdateTile));
      await t.pump();
      await fonts(t);
      await t.pumpAndSettle();
      expect(find.text('Yeni versiya var'), findsOneWidget);
      expect(find.text('Kitab 2-nin səsləri'), findsOneWidget);
      expect(find.text('Bu versiyanı ötür'), findsOneWidget);

      await t.tap(find.text('Sonra'));
      await t.pumpAndSettle();
      await fonts(t);
      expect(find.text('Yeni versiya var'), findsNothing);
      await done(t);
    });

    testWidgets('mağaza: «App Store-da yenilə» mağazanı açır', (t) async {
      platform.channel = UpdateChannel.appStore;
      source.snapshot = snap([
        storeRel(6, notes: ['Yeni dərslər']),
      ], store: _appStoreUrl);
      appUpdater = AppUpdater(platform: platform, source: source);
      await t.runAsync(() => appUpdater.check());
      await t.pumpWidget(app(const UpdateTile()));
      await fonts(t);
      expect(
        find.textContaining('Yeni versiya: 1.0.6 · App Store'),
        findsOneWidget,
      );
      expect(find.textContaining('MB'), findsNothing);

      await t.tap(find.byType(UpdateTile));
      await t.pump();
      await fonts(t);
      await t.pumpAndSettle();
      expect(find.text('Yeni dərslər'), findsOneWidget);
      await t.tap(label('App Store-da yenilə'));
      await t.runAsync(() => Future<void>.delayed(Duration.zero));
      await t.pump();
      expect(platform.opened, [_appStoreUrl]);
      await t.tap(find.text('Sonra'));
      await t.pumpAndSettle();
      await done(t);
    });

    testWidgets('mağaza açılmasa xəbər verir', (t) async {
      platform.channel = UpdateChannel.play;
      platform.openResult = false;
      source.snapshot = snap(
        [storeRel(6)],
        min: 6,
        store: 'https://play.google.com/x',
      );
      appUpdater = AppUpdater(platform: platform, source: source);
      await t.runAsync(() => appUpdater.check());
      await t.pumpWidget(app(const Text('dərslər')));
      await fonts(t);
      expect(find.text('Yeniləmə tələb olunur'), findsOneWidget);
      await t.tap(label('Google Play-də yenilə'));
      await t.runAsync(() => Future<void>.delayed(Duration.zero));
      await t.pump();
      expect(find.textContaining('Google Play açılmadı'), findsOneWidget);
      await done(t);
    });

    testWidgets('backend olmayanda sətir görünmür', (t) async {
      appUpdater = AppUpdater(platform: platform, source: null);
      await t.runAsync(() => appUpdater.init());
      await t.pumpWidget(app(const UpdateTile()));
      expect(find.byType(Panel), findsNothing);
      await done(t);
    });

    testWidgets('məcburi yeniləmə app-ı örtür, bağlamaq olmur', (t) async {
      source.snapshot = snap([rel(6)], min: 6);
      await t.runAsync(() => appUpdater.check());
      await t.pumpWidget(app(const Text('dərslər')));
      await fonts(t);
      expect(find.text('Yeniləmə tələb olunur'), findsOneWidget);
      expect(find.text('Sonra'), findsNothing);
      expect(find.text('Bu versiyanı ötür'), findsNothing);
      expect(label('Yenilə ·'), findsOneWidget);
      await done(t);
    });
  });
}
