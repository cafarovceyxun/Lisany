import 'dart:convert' show utf8;

import 'course.dart';
import 'exercises.dart';

/// Dərs cümlələrinin səsi (Quran deyil — Quran yalnız real qiraətlə).
///
/// ElevenLabs sintetik səsi (Asmaa, Starter planı — kommersiya lisenziyası),
/// `dart run tool/gen_tts_elevenlabs.dart`. Sonra insan səsi ilə əvəz oluna bilər —
/// fayl adı mətndən hesablandığı üçün eyni adla üzərinə yazmaq kifayətdir.
const ttsVoiceNote = 'müvəqqəti sintetik səs';

String ttsAsset(String ar) => 'assets/audio/tts/${_fnv1a(ar)}.m4a';

/// Səsi olmalı olan bütün dərs mətnləri.
Set<String> ttsTexts() => {
  for (final l in course) ...[
    for (final e in l.examples) e.ar,
    for (final v in l.vocab) v.ar,
    for (final ex in l.allExercises)
      if (ex.kind == ExKind.listen && ex.promptAr != null) ex.promptAr!,
  ],
};

/// FNV-1a 32-bit (UTF-8) — sabit, asılılıqsız fayl adı.
String _fnv1a(String s) {
  var h = 0x811c9dc5;
  for (final b in utf8.encode(s)) {
    h ^= b;
    h = (h * 0x01000193) & 0xffffffff;
  }
  return h.toRadixString(16).padLeft(8, '0');
}
