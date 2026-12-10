import 'package:flutter_test/flutter_test.dart';
import 'package:lisany/data/quran_repo.dart';

// Ayrı fayl: QuranRepo-nun keşi statikdir, burada ilk yükləmənin uğursuz olması lazımdır.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'uğursuz yükləmə keşdə qalmır, növbəti çağırış yenidən sınayır',
    () async {
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMessageHandler('flutter/assets', (_) async => null);
      await expectLater(QuranRepo.load(), throwsA(anything));

      messenger.setMockMessageHandler('flutter/assets', null);
      final q = await QuranRepo.load();
      expect(q.length, 6236);
    },
  );
}
