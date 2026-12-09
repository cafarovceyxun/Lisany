import 'package:flutter_test/flutter_test.dart';
import 'package:lisany/screens/progress_screen.dart';

void main() {
  test('növbəti Quran hədəfi həmişə cari əhatədən böyükdür', () {
    expect(coverageTarget(0), 0.05);
    expect(coverageTarget(0.049), 0.05);
    expect(coverageTarget(0.05), 0.1);
    expect(coverageTarget(0.163), 0.2);
    expect(coverageTarget(0.95), 1.0);
    expect(coverageTarget(1.0), isNull);
  });
}
