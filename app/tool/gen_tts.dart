// Dərs cümlələri üçün MÜVƏQQƏTİ səs faylları (macOS `say -v Majed`).
//   dart run tool/gen_tts.dart          # yalnız çatışmayanları yaradır
//   dart run tool/gen_tts.dart --force  # hamısını yenidən yaradır
import 'dart:convert';
import 'dart:io';

import 'package:lisany/data/tts.dart';

/// macOS "Majed" səsinin səhv oxuduğu sözləri (xəncər əlifi udması) səsləndirmə
/// üçün düzəldir — ekranda görünən mətn və fayl hash-i dəyişmir.
String _forSpeech(String t) =>
    t.replaceAll('ذَلِكَ', 'ذٰلِكَا').replaceAll('هَذَا', 'هٰذَا');

Future<void> main(List<String> args) async {
  final force = args.contains('--force');
  final texts = ttsTexts().toList()..sort();
  final manifest = <String, String>{};
  var made = 0;
  for (final t in texts) {
    final path = ttsAsset(t);
    manifest[path.split('/').last] = t;
    final f = File(path);
    if (f.existsSync() && !force) continue;
    f.parent.createSync(recursive: true);
    final r = await Process.run('say', [
      '-v', 'Majed', '-r', '150', //
      '-o', path, '--data-format=aac', _forSpeech(t),
    ]);
    if (r.exitCode != 0) {
      stderr.writeln('xəta: $t — ${r.stderr}');
      exitCode = 1;
      continue;
    }
    made++;
  }
  // Fayl adı → mətn (insan səsi yazılanda hansı faylın nə olduğu bilinsin).
  File('assets/audio/tts/manifest.json').writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert(manifest),
  );
  stdout.writeln('${texts.length} mətn, $made yeni fayl');
}
