import 'package:lisany/data/app_state.dart';
import 'package:lisany/screens/exercise_screen.dart';
import 'package:lisany/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('Təkrar → səhvlər testi: ipucu kartı yoxdur, söz sualları var', (
    t,
  ) async {
    appState.mistakes.clear();
    appState.addMistake(1, 'q01', ['مَنْ', 'رَجُلٌ']);
    await t.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: const ExerciseScreen(practice: true, test: true),
      ),
    );
    // Şriftlər asset-dən asinxron yüklənir — bitməsini gözlə.
    await t.runAsync(() => Future.delayed(const Duration(milliseconds: 500)));
    await t.pump(const Duration(milliseconds: 300));

    // 1 səhv təmrin + 2 "mənasını seç" sualı, öyrədici kart göstərilmir.
    expect(find.textContaining('YADDA SAXLA'), findsNothing);
    expect(
      find.text('Boşluğu doldur').evaluate().length +
          find.text('Sözün mənasını seç').evaluate().length,
      1,
    );
    appState.mistakes.clear();
    await t.pumpWidget(const SizedBox());
    await t.pump();
  });
}
