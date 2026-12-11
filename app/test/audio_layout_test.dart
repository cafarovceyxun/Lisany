import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lisany/data/audio_packs/pack_plan.dart';

/// Səs faylı kitaba görə düzgün yerdədirmi: Kitab 1-in işlətdiyi `assets/audio/`-da (APK-ya düşür),
/// yalnız Kitab 2–4-ün işlətdiyi `audio_packs/`-da (serverə yüklənir). Yeni TTS yaradandan sonra
/// bu test yıxılırsa: `cd app && dart run tool/build_audio_packs.dart split`.
void main() {
  final tts = ttsBooks(), ayahs = ayahBooks();

  List<(String rel, int? book)> files(String root) => [
    for (final kind in ['tts', 'ayah', 'wbw'])
      if (Directory('$root/$kind').existsSync())
        for (final f in Directory('$root/$kind').listSync().whereType<File>())
          if (packPathPattern.hasMatch('$kind/${f.uri.pathSegments.last}'))
            (
              '$kind/${f.uri.pathSegments.last}',
              bookOfPackPath(
                '$kind/${f.uri.pathSegments.last}',
                tts: tts,
                ayahs: ayahs,
              ),
            ),
  ];

  test('app-da yalnız Kitab 1 səsi var', () {
    final wrong = [
      for (final (rel, book) in files('assets/audio'))
        if (book != 1) '$rel (kitab: ${book ?? 'heç biri'})',
    ];
    expect(wrong, isEmpty, reason: 'APK-ya düşməməli: ${wrong.take(5)}');
  });

  test('paketdə yalnız Kitab 2–4 səsi var', () {
    final wrong = [
      for (final (rel, book) in files(audioPackSourceDir))
        if (book == null || book == 1) '$rel (kitab: ${book ?? 'heç biri'})',
    ];
    expect(
      wrong,
      isEmpty,
      reason: 'Kitab 1 faylı app-da olmalıdır: ${wrong.take(5)}',
    );
  });

  test('dərslərin bütün səsi iki yerdən birində var, təkrar yoxdur', () {
    final here = {for (final (r, _) in files('assets/audio')) r};
    final pack = {for (final (r, _) in files(audioPackSourceDir)) r};
    expect(here.intersection(pack), isEmpty);
    final need = <String>{for (final a in tts.keys) packRelative(a)!};
    expect(
      need.difference(here.union(pack)),
      isEmpty,
      reason: 'səsi olmayan mətn',
    );
  });
}
