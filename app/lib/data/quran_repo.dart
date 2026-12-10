import 'dart:convert';
import 'dart:io' show gzip;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

/// Bir ayə: Tanzil mətni (sözlərə bölünmüş), tərcümə və söz-söz mənalar.
class Ayah {
  final int surah, ayah;
  final List<String> words;
  final String az;

  /// Hər sözün (azərbaycanca məna, transliterasiya) cütü. Söz sayı uyğun
  /// gəlməyən nadir ayələrdə null olur (məs. 37:130).
  final List<(String, String)>? wbw;

  const Ayah(this.surah, this.ayah, this.words, this.az, this.wbw);

  String get text => words.join(' ');
}

/// `assets/quran/quran.json.gz`-dən oxunur (build: content/tools/build_quran.py).
/// Quran mətni koddə heç vaxt yazılmır — yalnız surə:ayə ilə buradan alınır.
class QuranRepo {
  final Map<String, Ayah> _ayahs;
  final Map<String, String> meta;
  QuranRepo._(this._ayahs, this.meta);

  static Future<QuranRepo>? _loading;

  /// Bir dəfə yüklənir, sonra keşdən verilir. Uğursuz yükləmə keşdə qalmır — növbəti
  /// çağırış yenidən sınayır.
  static Future<QuranRepo> load() =>
      _loading ??= _load().catchError((Object e, StackTrace s) {
        _loading = null;
        Error.throwWithStackTrace(e, s);
      });

  static Future<QuranRepo> _load() async {
    final data = await rootBundle.load('assets/quran/quran.json.gz');
    return compute(_parse, data.buffer.asUint8List());
  }

  Ayah? ayah(int surah, int ayah) => _ayahs['$surah:$ayah'];

  int get length => _ayahs.length;
}

QuranRepo _parse(Uint8List bytes) {
  final j = jsonDecode(utf8.decode(gzip.decode(bytes))) as Map<String, dynamic>;
  final out = <String, Ayah>{};
  (j['ayahs'] as Map<String, dynamic>).forEach((k, v) {
    final p = k.split(':');
    final m = v as Map<String, dynamic>;
    final w = m['w'] as List?;
    out[k] = Ayah(
      int.parse(p[0]),
      int.parse(p[1]),
      (m['t'] as List).cast<String>(),
      m['az'] as String,
      w?.map((e) => ((e as List)[0] as String, e[1] as String)).toList(),
    );
  });
  return QuranRepo._(out, (j['meta'] as Map).cast<String, String>());
}
