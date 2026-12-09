import 'dart:io';

import 'package:lisany/data/app_state.dart';
import 'package:lisany/data/audio.dart';
import 'package:lisany/data/exercises.dart';
import 'package:lisany/screens/exercise_screen.dart';
import 'package:lisany/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  tearDown(() {
    AppAudio.instance.onFeedback = null;
    appState.mistakes.clear();
  });

  test('bütün effekt WAV faylları mövcuddur və düzgün formatdadır', () {
    for (final path in AppAudio.allSfx) {
      final f = File(path);
      expect(f.existsSync(), isTrue, reason: '$path tapılmadı');
      final bytes = f.readAsBytesSync();
      expect(bytes.length, greaterThan(44));
      expect(String.fromCharCodes(bytes.sublist(0, 4)), 'RIFF');
      expect(String.fromCharCodes(bytes.sublist(8, 12)), 'WAVE');
    }
  });

  test('düz/səhv variantları ardıcıl təkrarlanmır', () {
    final audio = AppAudio.instance;
    for (final right in [true, false]) {
      final pool = right ? AppAudio.correctAssets : AppAudio.wrongAssets;
      final seen = <String>{};
      String? prev;
      for (var i = 0; i < 40; i++) {
        final a = audio.feedbackAsset(right);
        expect(pool, contains(a));
        expect(a, isNot(prev));
        seen.add(a);
        prev = a;
      }
      expect(seen.length, pool.length);
    }
  });

  test(
    'ardıcıl düz cavablarda kombo səsi yüksəlir, cüt notları pillələnir',
    () {
      final audio = AppAudio.instance;
      expect(
        AppAudio.correctAssets,
        contains(audio.feedbackAsset(true, streak: 2)),
      );
      expect(audio.feedbackAsset(true, streak: 3), AppAudio.comboAssets[0]);
      expect(audio.feedbackAsset(true, streak: 4), AppAudio.comboAssets[1]);
      expect(audio.feedbackAsset(true, streak: 9), AppAudio.comboAssets.last);
      expect(
        AppAudio.wrongAssets,
        contains(audio.feedbackAsset(false, streak: 9)),
      );
      expect(AppAudio.pairAsset(1), AppAudio.pairAssets[0]);
      expect(AppAudio.pairAsset(99), AppAudio.pairAssets.last);
    },
  );

  testWidgets('Yoxla düyməsi düz cavabda true, səhv cavabda false səsi verir', (
    t,
  ) async {
    final events = <bool>[];
    AppAudio.instance.onFeedback = events.add;

    const q1 = Ex(
      't1',
      ExKind.word,
      promptAr: 'بَيْتٌ',
      options: ['Ev', 'Qapı'],
      answer: 0,
      focus: ['بَيْتٌ'],
    );
    const q2 = Ex(
      't2',
      ExKind.word,
      promptAr: 'بَابٌ',
      options: ['Qapı', 'Kitab'],
      answer: 0,
      focus: ['بَابٌ'],
    );

    await t.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: const ExerciseScreen(
          review: [q1, q2],
          reviewPart: 'test',
          reviewTitle: 'Test',
        ),
      ),
    );
    await t.runAsync(() => Future.delayed(const Duration(milliseconds: 500)));
    await t.pump(const Duration(milliseconds: 300));

    // 1-ci sual: düz cavab ('Ev') → Yoxla → true səsi
    await t.tap(find.text('Ev'));
    await t.pump();
    await t.tap(find.text('YOXLA'));
    await t.pump();
    expect(events, [true]);
    // Nəticə paneli aşağıdan sürüşüb açılır — bitməsini gözlə.
    await t.pump(const Duration(milliseconds: 400));

    // Növbəti suala keç
    await t.tap(find.text('DAVAM ET'));
    await t.pumpAndSettle();

    // 2-ci sual: səhv cavab ('Kitab') → Yoxla → false səsi
    await t.tap(find.text('Kitab'));
    await t.pump();
    await t.tap(find.text('YOXLA'));
    await t.pump();
    expect(events, [true, false]);

    await t.runAsync(() => Future.delayed(const Duration(milliseconds: 200)));
    await t.pumpAndSettle();
    await t.pumpWidget(const SizedBox());
    await t.pump();
  });

  testWidgets('Cütləşdirmədə səhv və düz cütlər müvafiq səs verir', (t) async {
    final events = <bool>[];
    AppAudio.instance.onFeedback = events.add;

    const qMatch = Ex(
      'tm1',
      ExKind.match,
      pairs: {'بَيْتٌ': 'Ev', 'بَابٌ': 'Qapı'},
    );

    await t.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: const ExerciseScreen(
          review: [qMatch],
          reviewPart: 'test',
          reviewTitle: 'Test',
        ),
      ),
    );
    await t.runAsync(() => Future.delayed(const Duration(milliseconds: 500)));
    await t.pump(const Duration(milliseconds: 300));

    // Səhv cüt: بَيْتٌ + Qapı
    await t.tap(find.text('بَيْتٌ'));
    await t.pump();
    await t.tap(find.text('Qapı'));
    await t.pump(const Duration(milliseconds: 500));
    expect(events, [false]);

    // Düz cüt: بَيْتٌ + Ev
    await t.tap(find.text('بَيْتٌ'));
    await t.pump();
    await t.tap(find.text('Ev'));
    await t.pump();
    expect(events, [false, true]);

    await t.pumpWidget(const SizedBox());
    await t.pump();
  });
}
