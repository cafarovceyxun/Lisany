import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lisany/widgets/vocab_image.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  // Şriftlər asinxron yüklənir (ərəb şrifti dialoq açılanda) — hər addımda gözlə,
  // yoxsa şriftin yenidən düzülüş kadrı testdən sonra qalır.
  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(
      () => Future.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pumpAndSettle();
  }

  // Böyüdülmüş şəkil kvadratdır. Əvvəl hündürlüyü eni izləyirdi: enli/alçaq ekranda
  // (Android-də fırlanma, bölünmüş ekran, pəncərə) dialoq aşağıdan ~470 px daşırdı.
  for (final size in const [
    Size(393, 852), // telefon, portret
    Size(852, 393), // telefon, landşaft
    Size(1300, 940), // enli pəncərə / planşet
    Size(412, 300), // bölünmüş ekranın yarısı
  ]) {
    final label = '${size.width.toInt()}×${size.height.toInt()}';
    testWidgets('şəkil dialoqu daşmır: $label', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: VocabImage(
                'assets/vocab/jabal.jpg',
                word: 'جَبَلٌ',
                meaning: 'dağ',
              ),
            ),
          ),
        ),
      );
      await settle(tester);
      await tester.tap(find.byType(VocabImage));
      await settle(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('dağ'), findsOneWidget);
      final dialog = tester.getRect(find.byType(Dialog));
      expect(dialog.bottom, lessThanOrEqualTo(size.height));
      // Toxunuşla bağlanır.
      await tester.tapAt(Offset.zero);
      await settle(tester);
      expect(find.byType(Dialog), findsNothing);
    });
  }
}
