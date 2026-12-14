import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lisany/data/audio_packs/audio_packs.dart';
import 'package:lisany/screens/exercise_screen.dart';
import 'package:lisany/widgets/audio_pack_ui.dart';
import 'package:material_ui/material_ui.dart';

/// Şəbəkəsiz saxta: vəziyyəti sınaq özü qurur, `download`/`dismissOffer` çağırışlarını sayır.
class _FakePacks extends AudioPacks {
  _FakePacks({
    this.on = true,
    this.mf,
    this.gotMissing,
    this.done = false,
    this.dis = false,
  }) : super(base: Uri.parse('http://127.0.0.1:1/audio/'));

  final bool on, done, dis;
  final AudioPackManifest? mf;
  final int? gotMissing;
  int downloads = 0, refreshes = 0;
  bool busy = false;
  String? err;

  @override
  bool get supported => on;
  @override
  AudioPackManifest? get manifest => mf;
  @override
  int? get missingBytes => done ? 0 : gotMissing;
  @override
  bool get complete => done;
  @override
  bool get dismissed => dis;
  @override
  bool get downloading => busy;
  @override
  String? get error => err;
  @override
  double? get progress => busy ? 0.34 : null;
  @override
  int get received => 34 << 20;
  @override
  int get total => 100 << 20;
  @override
  Future<AudioPackManifest?> refresh({bool force = false}) async {
    refreshes++;
    return mf;
  }

  @override
  Future<void> download() async {
    downloads++;
    busy = true;
    notifyListeners();
  }

  @override
  Future<void> dismissOffer() async => notifyListeners();
}

const _mf = AudioPackManifest([
  PackFile('tts/0a0a0a0a.m4a', 93 << 20, 'a', 2),
  PackFile('tts/0b0b0b0b.m4a', 10, 'b', 4),
]);

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  late AudioPacks saved;
  setUp(() => saved = audioPacks);
  tearDown(() => audioPacks = saved);

  Widget app(Widget w) => MaterialApp(home: Scaffold(body: w));

  Future<void> fonts(WidgetTester t) async {
    await t.runAsync(() => Future.delayed(const Duration(milliseconds: 500)));
    await t.pump(const Duration(milliseconds: 300));
  }

  Future<void> done(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump();
  }

  group('AudioPackOffer.wants', () {
    test('yalnız Kitab 1-in son dərsi (23) və dəstəklənən build', () {
      audioPacks = _FakePacks(mf: _mf, gotMissing: 100);
      expect(AudioPackOffer.wants(23), isTrue);
      expect(AudioPackOffer.wants(22), isFalse);
      expect(AudioPackOffer.wants(24), isFalse);
    });

    test('backend-siz build: təklif yoxdur', () {
      audioPacks = _FakePacks(on: false, mf: _mf, gotMissing: 100);
      expect(AudioPackOffer.wants(23), isFalse);
    });

    test(
      '«yox» deyilibsə və ya hamısı yüklənibsə yoxdur, endirmə gedirsə qalır',
      () {
        audioPacks = _FakePacks(mf: _mf, gotMissing: 100, dis: true);
        expect(AudioPackOffer.wants(23), isFalse);
        audioPacks = _FakePacks(mf: _mf, done: true);
        expect(AudioPackOffer.wants(23), isFalse);
        audioPacks = _FakePacks(mf: _mf, gotMissing: 100, dis: true)
          ..busy = true;
        expect(AudioPackOffer.wants(23), isTrue);
      },
    );
  });

  testWidgets('təklif: ölçü göstərilir, «Yüklə» endirməni başladır', (t) async {
    final p = audioPacks = _FakePacks(mf: _mf, gotMissing: 93 << 20);
    await t.pumpWidget(app(const AudioPackOffer()));
    await fonts(t);
    expect(find.text('Kitab 2–4 səslərini yükləyək?'), findsOneWidget);
    expect(find.textContaining('93 MB'), findsOneWidget);
    expect(p.refreshes, 1);
    await t.tap(find.text('Yüklə'));
    await t.pump();
    expect(p.downloads, 1);
    expect(find.textContaining('34%'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.text('Yüklə'), findsNothing);
    await done(t);
  });

  testWidgets('təklif: server manifest verməyibsə heç nə göstərilmir', (
    t,
  ) async {
    audioPacks = _FakePacks(); // manifest null
    await t.pumpWidget(app(const AudioPackOffer()));
    await fonts(t);
    expect(find.byKey(const Key('audio-pack-offer')), findsNothing);
    await done(t);
  });

  testWidgets('təklif: «İndi yox» düyməsi var və dismissOffer çağırır', (
    t,
  ) async {
    audioPacks = _FakePacks(mf: _mf, gotMissing: 93 << 20);
    await t.pumpWidget(app(const AudioPackOffer()));
    await fonts(t);
    expect(find.byTooltip('İndi yox'), findsOneWidget);
    await t.tap(find.byTooltip('İndi yox'));
    await t.pump();
    await done(t);
  });

  testWidgets('təklif: rədd edilibsə kart yoxdur, amma ayarlar sətri qalır', (
    t,
  ) async {
    audioPacks = _FakePacks(mf: _mf, gotMissing: 93 << 20, dis: true);
    await t.pumpWidget(app(const AudioPackOffer()));
    await fonts(t);
    expect(find.byKey(const Key('audio-pack-offer')), findsNothing);
    await t.pumpWidget(app(const AudioPackTile()));
    await fonts(t);
    expect(find.byKey(const Key('audio-pack-tile')), findsOneWidget);
    expect(find.textContaining('Yüklə · 93 MB'), findsOneWidget);
    await t.tap(find.byKey(const Key('audio-pack-tile')));
    await t.pump();
    expect((audioPacks as _FakePacks).downloads, 1);
    await done(t);
  });

  testWidgets('ayarlar sətri: backend-siz və ya manifest yoxdursa görünmür', (
    t,
  ) async {
    audioPacks = _FakePacks(on: false, mf: _mf, gotMissing: 5);
    await t.pumpWidget(app(const AudioPackTile()));
    await fonts(t);
    expect(find.byKey(const Key('audio-pack-tile')), findsNothing);
    audioPacks = _FakePacks();
    await t.pumpWidget(app(const AudioPackTile()));
    await fonts(t);
    expect(find.byKey(const Key('audio-pack-tile')), findsNothing);
    await done(t);
  });

  testWidgets('dərsdə sakit sətir: ölçü + «Yüklə»; yüklənibsə yoxdur', (
    t,
  ) async {
    final p = audioPacks = _FakePacks(mf: _mf, gotMissing: 93 << 20);
    await t.pumpWidget(app(const AudioPackLessonRow()));
    await fonts(t);
    expect(find.text('Bu dərsin səsi yüklənməyib'), findsOneWidget);
    await t.tap(find.textContaining('Yüklə · 93 MB'));
    await t.pump();
    expect(p.downloads, 1);
    audioPacks = _FakePacks(mf: _mf, done: true);
    await t.pumpWidget(app(const AudioPackLessonRow()));
    await fonts(t);
    expect(find.byKey(const Key('audio-pack-lesson-row')), findsNothing);
    await done(t);
  });

  testWidgets('nəticə ekranı: Dərs 23-də təklif, Dərs 22-də yox', (t) async {
    t.view.physicalSize = const Size(1200, 2600);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    audioPacks = _FakePacks(mf: _mf, gotMissing: 93 << 20);
    Widget result(int n) => MaterialApp(
      home: ResultScreen(
        correct: 10,
        total: 10,
        coverageBefore: 0,
        lesson: n,
        passed: true,
      ),
    );
    await t.pumpWidget(result(23));
    await fonts(t);
    await t.pump(const Duration(seconds: 3));
    expect(find.byKey(const Key('audio-pack-offer')), findsOneWidget);
    await t.pumpWidget(result(22));
    await fonts(t);
    await t.pump(const Duration(seconds: 3));
    expect(find.byKey(const Key('audio-pack-offer')), findsNothing);
    await done(t);
  });
}
