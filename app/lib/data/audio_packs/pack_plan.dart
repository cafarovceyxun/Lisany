// Səs fayllarının kitab bölgüsü: hansı səs app-ın içində qalır, hansı paketlə endirilir.
//
// Saf Dart-dır (Flutter importu yoxdur) — `tool/build_audio_packs.dart` də işlədir.
// Qayda (istifadəçinin qərarı, 2026-12-11): Kitab 1-in səsi app-dadır, Kitab 2–4-ün səsi
// Lisany serverindən paket kimi endirilir. Bir neçə kitabda işlənən səs ən kiçik kitaba aiddir —
// Kitab 1 sözü Kitab 3-də təkrar gəlirsə app-da qalır.
import '../course.dart';
import '../demo_data.dart';
import '../tts.dart';

/// App-ın içindəki səs qovluğu (asset yolu) — paketdəki fayl adları bundan sonrakı hissədir.
const audioAssetRoot = 'assets/audio/';

/// Endirilən səslərin mənbəyi repoda: `app/audio_packs/{tts,ayah,wbw}/` (izlənir, app-a düşmür).
const audioPackSourceDir = 'audio_packs';

/// Qarinin ayə səsi (Abdullah Bəsfər), məs. `assets/audio/ayah/031011.mp3`.
String ayahAudioPath(int s, int a) =>
    '${audioAssetRoot}ayah/${_p(s)}${_p(a)}.mp3';

/// Ayənin [word]-cü sözünün səsi (1-dən, Quran.com nömrələməsi).
String wordAudioPath(int s, int a, int word) =>
    '${audioAssetRoot}wbw/${_p(s)}_${_p(a)}_${_p(word)}.mp3';

String _p(int n) => n.toString().padLeft(3, '0');

/// Paket faylının asset yolundan sonrakı hissəsi (`tts/ab12cd34.m4a`), asset deyilsə null.
String? packRelative(String asset) => asset.startsWith(audioAssetRoot)
    ? asset.substring(audioAssetRoot.length)
    : null;

/// Paketdə ola bilən fayl adları. Manifestdəki yol bundan kənardırsa rədd olunur
/// (`..`, mütləq yol və s. sənədlər qovluğundan çıxa bilməsin).
final packPathPattern = RegExp(
  r'^(tts/[0-9a-f]{8}\.m4a|ayah/[0-9]{6}\.mp3|wbw/[0-9]{3}_[0-9]{3}_[0-9]{3}\.mp3)$',
);

/// Dərs səsi (TTS) → onu işlədən ən kiçik kitab.
Map<String, int> ttsBooks([List<Lesson>? lessons]) {
  final out = <String, int>{};
  for (final l in lessons ?? course) {
    final b = bookOf(l.n);
    for (final t in ttsTextsOf(l)) {
      final a = ttsAsset(t);
      if (b < (out[a] ?? 99)) out[a] = b;
    }
  }
  return out;
}

/// Ayə (`surə:ayə`) → onu işlədən ən kiçik kitab. Sözlərin səsi ayənin kitabına gedir.
Map<String, int> ayahBooks([List<Lesson>? lessons]) {
  final out = <String, int>{};
  for (final l in lessons ?? course) {
    final b = bookOf(l.n);
    for (final q in l.quranRefs) {
      final k = '${q.surah}:${q.ayah}';
      if (b < (out[k] ?? 99)) out[k] = b;
    }
  }
  return out;
}

/// Paket yolunun (`tts/…`, `ayah/…`, `wbw/…`) kitabı; heç bir dərs işlətmirsə null.
int? bookOfPackPath(
  String rel, {
  required Map<String, int> tts,
  required Map<String, int> ayahs,
}) {
  final name = rel.split('/').last;
  if (rel.startsWith('tts/')) return tts['${audioAssetRoot}tts/$name'];
  final digits = name.split('.').first.replaceAll('_', '');
  if (digits.length < 6) return null;
  final s = int.tryParse(digits.substring(0, 3));
  final a = int.tryParse(digits.substring(3, 6));
  if (s == null || a == null) return null;
  return ayahs['$s:$a'];
}
