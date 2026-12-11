// Kitab 2–4 səs paketləri: faylları bölür və serverə yüklənəcək paketi qurur.
//
//   cd app && dart run tool/build_audio_packs.dart split   # faylları kitaba görə yerləşdirir
//   cd app && dart run tool/build_audio_packs.dart build   # build/audio_packs/ (manifest + fayllar)
//   cd app && dart run tool/build_audio_packs.dart stats   # yalnız ölçülər, heç nə dəyişmir
//
// Bölgü (`lib/data/audio_packs/pack_plan.dart`): Kitab 1-in işlətdiyi səs `assets/audio/{tts,ayah,wbw}/`-da
// (app-ın içində) qalır, yalnız Kitab 2–4-ün işlətdiyi səs `audio_packs/{tts,ayah,wbw}/`-a köçür (git izləyir,
// app-a düşmür). Yeni TTS yaradandan sonra (fayl `assets/audio/tts/`-a düşür) `split` işlət —
// `audio_packs_test` yerində olmayan faylı tutur (yoxsa Kitab 2 səsi yenə APK-ya düşər).
//
// `build` çıxışı `build/audio_packs/`-dadır (git-ignored): `manifest.json` + `tts/…`, `ayah/…`, `wbw/…`.
// Serverə yükləmə: `backend/oracle/audio-packs.md`.
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:lisany/data/audio_packs/pack_plan.dart';

const _kinds = ['tts', 'ayah', 'wbw'];
const _assets = 'assets/audio';
const _out = 'build/audio_packs';

void main(List<String> args) {
  final cmd = args.isEmpty ? 'stats' : args.first;
  if (!File('pubspec.yaml').existsSync()) {
    stderr.writeln(
      'app/ qovluğundan işlət: cd app && dart run tool/build_audio_packs.dart $cmd',
    );
    exit(2);
  }
  final tts = ttsBooks();
  final ayahs = ayahBooks();
  final files = _scan(tts, ayahs);
  switch (cmd) {
    case 'stats':
      _stats(files);
    case 'split':
      _split(files);
    case 'build':
      _split(files, dryRun: true, strict: true);
      _build(files);
    default:
      stderr.writeln('Əmr: split | build | stats');
      exit(2);
  }
}

class _F {
  final String kind, name;
  final int? book;
  final bool inAssets;
  final int bytes;
  _F(this.kind, this.name, this.book, this.inAssets, this.bytes);
  String get rel => '$kind/$name';
  String get path => inAssets ? '$_assets/$rel' : '$audioPackSourceDir/$rel';

  /// Kitab 1 → app-ın içi, Kitab 2–4 → paket; heç bir dərs işlətmirsə yerində qalır.
  String get target => switch (book) {
    null => path,
    1 => '$_assets/$rel',
    _ => '$audioPackSourceDir/$rel',
  };
  bool get misplaced => path != target;
}

List<_F> _scan(Map<String, int> tts, Map<String, int> ayahs) {
  final out = <_F>[];
  for (final kind in _kinds) {
    for (final inAssets in [true, false]) {
      final dir = Directory(
        inAssets ? '$_assets/$kind' : '$audioPackSourceDir/$kind',
      );
      if (!dir.existsSync()) continue;
      for (final f in dir.listSync().whereType<File>()) {
        final name = f.uri.pathSegments.last;
        // manifest.json və s.
        if (!packPathPattern.hasMatch('$kind/$name')) continue;
        out.add(
          _F(
            kind,
            name,
            bookOfPackPath('$kind/$name', tts: tts, ayahs: ayahs),
            inAssets,
            f.lengthSync(),
          ),
        );
      }
    }
  }
  return out;
}

String _mb(int b) => '${(b / 1048576).toStringAsFixed(1)} MB';

void _stats(List<_F> files) {
  final byBook = <String, (int, int)>{};
  for (final f in files) {
    final k =
        '${f.kind} · ${f.book == null ? 'heç bir dərs' : 'Kitab ${f.book}'}';
    final (n, b) = byBook[k] ?? (0, 0);
    byBook[k] = (n + 1, b + f.bytes);
  }
  for (final k in byBook.keys.toList()..sort()) {
    final (n, b) = byBook[k]!;
    stdout.writeln(
      '${k.padRight(28)} ${n.toString().padLeft(5)} fayl  ${_mb(b)}',
    );
  }
  int sum(bool Function(_F) t) => files.where(t).fold(0, (s, f) => s + f.bytes);
  stdout.writeln('App-da (assets): ${_mb(sum((f) => f.inAssets))}');
  stdout.writeln('Paketdə (audio_packs): ${_mb(sum((f) => !f.inAssets))}');
  final bad = files.where((f) => f.misplaced).length;
  if (bad > 0) stdout.writeln('Yerində olmayan: $bad fayl — `split` işlət');
}

void _split(List<_F> files, {bool dryRun = false, bool strict = false}) {
  final bad = files.where((f) => f.misplaced).toList();
  // Eyni fayl iki yerdədirsə (köçürmə yarımçıq qalıb) — artığını sil, hədəfdəkini saxla.
  final seen = <String, _F>{};
  final dup = <_F>[];
  for (final f in files) {
    if (seen[f.rel] case final other?) {
      dup.add(other.path == f.target ? f : other);
    } else {
      seen[f.rel] = f;
    }
  }
  if (strict && (bad.isNotEmpty || dup.isNotEmpty)) {
    stderr.writeln(
      '${bad.length} fayl yerində deyil, ${dup.length} təkrar — əvvəl `split` işlət.',
    );
    exit(1);
  }
  if (dryRun) return;
  for (final f in dup) {
    File(f.path).deleteSync();
  }
  for (final f in bad) {
    if (dup.contains(f)) continue;
    Directory(File(f.target).parent.path).createSync(recursive: true);
    File(f.path).renameSync(f.target);
  }
  final orphans = files.where((f) => f.book == null).toList();
  stdout.writeln(
    'Köçürüldü: ${bad.length} fayl, təkrar silindi: ${dup.length}. '
    'Heç bir dərsin işlətmədiyi: ${orphans.length} fayl '
    '(${_mb(orphans.fold(0, (s, f) => s + f.bytes))}) — yerində saxlanıldı.',
  );
  _stats(_scan(ttsBooks(), ayahBooks()));
}

void _build(List<_F> files) {
  final out = Directory(_out);
  if (out.existsSync()) out.deleteSync(recursive: true);
  out.createSync(recursive: true);
  final packs = <int, List<List<Object>>>{};
  for (final f in files) {
    final b = f.book;
    if (b == null || b == 1 || f.inAssets) continue;
    final bytes = File(f.path).readAsBytesSync();
    final dest = File('$_out/${f.rel}')..createSync(recursive: true);
    dest.writeAsBytesSync(bytes);
    (packs[b] ??= []).add([
      f.rel,
      bytes.length,
      sha256.convert(bytes).toString(),
    ]);
  }
  final books = packs.keys.toList()..sort();
  var total = 0;
  final manifest = {
    'format': 1,
    'generated': DateTime.now().toUtc().toIso8601String().substring(0, 10),
    'packs': [
      for (final b in books)
        {
          'id': 'b$b',
          'book': b,
          'files': packs[b]!
            ..sort((x, y) => (x[0] as String).compareTo(y[0] as String)),
        },
    ],
  };
  for (final b in books) {
    final bytes = packs[b]!.fold(0, (s, e) => s + (e[1] as int));
    total += bytes;
    stdout.writeln('Kitab $b: ${packs[b]!.length} fayl, ${_mb(bytes)}');
  }
  File('$_out/manifest.json').writeAsStringSync(jsonEncode(manifest));
  stdout.writeln('Cəmi: ${_mb(total)} → $_out/ (manifest.json + fayllar)');
}
