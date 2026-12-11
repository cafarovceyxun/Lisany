import 'dart:convert' show utf8;

import 'course.dart';
import 'exercises.dart';

/// Dərs cümlələrinin səsi (Quran deyil — Quran yalnız real qiraətlə).
///
/// Google Cloud TTS sintetik səsi (`ar-XA-Chirp3-HD-Erinome`, sürət 0.90), bütün kitablar
/// (2026-12-09-dan; əvvəl Kitab 1 ElevenLabs Asmaa idi): `python3 app/tool/gen_tts_cloud.py`. Sonra insan səsi ilə əvəz oluna bilər —
/// fayl adı mətndən hesablandığı üçün eyni adla üzərinə yazmaq kifayətdir.
const ttsVoiceNote = 'müvəqqəti sintetik səs';

String ttsAsset(String ar) => 'assets/audio/tts/${_fnv1a(ar)}.m4a';

/// Səsi olmalı olan bütün dərs mətnləri.
Set<String> ttsTexts() => {for (final l in course) ...ttsTextsOf(l)};

/// Bir dərsin səsi olmalı olan mətnləri: nümunələr, sözlər, dinləmə sualları.
/// Səs paketlərinin kitab bölgüsü də bunu işlədir (`audio_packs/pack_plan.dart`).
Set<String> ttsTextsOf(Lesson l) => {
  for (final e in l.examples) e.ar,
  for (final v in l.vocab) v.ar,
  for (final ex in l.allExercises)
    if (ex.kind == ExKind.listen && ex.promptAr != null) ex.promptAr!,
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
