// Dərs cümlələri və sözləri üçün ElevenLabs səsi (Quran deyil — Quran yalnız real qari).
//
// Səs: Asmaa (fusha, qadın), sürət 0.85 — 2026-12-08 istifadəçi seçib, bütün kurs tək səslə.
// Starter planı ilə yaradılıb (kommersiya lisenziyası; lisenziya yaradılma anına bağlıdır,
// abunə bitəndən sonra da qalır). Pulsuz plan kitabxana səslərini API-də vermir və
// mənbə göstərməyi tələb edir. Bütün kurs köməkçi sözlə ~17 700 kredit.
//
// Açar və səslər ~/.anamuslim-elevenlabs.env faylındadır (heç vaxt çap edilmir):
//   ELEVENLABS_API_KEY=...
//   ELEVENLABS_VOICE_M=<voice_id>   # sual, söz
//   ELEVENLABS_VOICE_F=<voice_id>   # cavab (Example.voice == 'f')
//   ELEVENLABS_MODEL=eleven_multilingual_v2   # opsional
//   ELEVENLABS_SPEED=0.85                     # opsional, 0.7–1.2 (öyrənən üçün yavaş)
//
// İşlətmə (app/ qovluğundan):
//   dart run tool/gen_tts_elevenlabs.dart --voices          # hesabdakı səslər
//   dart run tool/gen_tts_elevenlabs.dart --sample <qovluq> # 6 nümunə, sadə + kəsilmiş
//   dart run tool/gen_tts_elevenlabs.dart                   # yalnız çatışmayanlar
//   dart run tool/gen_tts_elevenlabs.dart --force           # hamısını yenidən
//   ... --no-dummy                                          # köməkçi söz qoşma
//
// Son hərəkə problemi: ərəb TTS cümlənin son sözünü vəqflə oxuyur (ذَلِكَ → "zəlik",
// جَبَلٌ → "cəbəl"). Ona görə son hərəkəli mətnin ardına köməkçi söz qoşulur
// (أَيْضًا — həmzənin qırtlaq qapanması təmiz sakitlik verir, izhar hərfi olduğu üçün
// tənvin də aydın oxunur), sonra hərf-hərf vaxt damğası ilə həmin sakitlikdən kəsilir.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:lisany/data/course.dart';
import 'package:lisany/data/tts.dart';

const _api = 'https://api.elevenlabs.io';
const _dummy = 'أَيْضًا';
const _sampleRate = 24000;

final _finalVowel = RegExp('[ً-ِ]\$');
final _trailingPunct = RegExp(r'([.؟!]+)$');

late final Map<String, String> _env;

Future<void> main(List<String> args) async {
  _env = _readEnv();
  if (_env['ELEVENLABS_API_KEY']?.isNotEmpty != true) {
    stderr.writeln(
      'ELEVENLABS_API_KEY yoxdur: ~/.anamuslim-elevenlabs.env faylına yaz.',
    );
    exitCode = 2;
    return;
  }
  if (args.contains('--voices')) return _listVoices();
  if (args.contains('--arabic')) return _listArabicVoices();
  final ai = args.indexOf('--add');
  if (ai >= 0) return _addVoice(args[ai + 1], args[ai + 2], args[ai + 3]);

  final voiceM = _env['ELEVENLABS_VOICE_M'];
  final voiceF = _env['ELEVENLABS_VOICE_F'] ?? voiceM;
  if (voiceM == null || voiceM.isEmpty) {
    stderr.writeln('ELEVENLABS_VOICE_M yoxdur (--voices ilə id-ni tap).');
    exitCode = 2;
    return;
  }
  final model = _env['ELEVENLABS_MODEL'] ?? 'eleven_multilingual_v2';
  final useDummy = !args.contains('--no-dummy');
  final female = {
    for (final l in course)
      for (final e in l.examples)
        if (e.voice == 'f') e.ar,
  };
  String voiceOf(String t) => female.contains(t) ? voiceF! : voiceM;

  final si = args.indexOf('--sample');
  if (si >= 0) {
    final dir = Directory(si + 1 < args.length ? args[si + 1] : 'tts_sample')
      ..createSync(recursive: true);
    const texts = {
      'dhalika': 'ذَلِكَ',
      'jabal': 'جَبَلٌ',
      'hadha_jabal': 'هَذَا جَبَلٌ.',
      'dhalika_bayt': 'ذَلِكَ بَيْتٌ.',
      'a_hadha_kitab': 'أَهَذَا كِتَابٌ؟',
      'la_hadha_qalam': 'لَا، هَذَا قَلَمٌ.',
    };
    await _checkQuota(texts.values.fold(0, (s, t) => s + t.length * 2 + 8));
    for (final MapEntry(:key, :value) in texts.entries) {
      await _make(
        value,
        '${dir.path}/${key}_plain.m4a',
        voiceOf(value),
        model,
        dummy: false,
      );
      await _make(
        value,
        '${dir.path}/${key}_cut.m4a',
        voiceOf(value),
        model,
        dummy: true,
      );
    }
    stdout.writeln('Nümunələr: ${dir.absolute.path}');
    return;
  }

  final force = args.contains('--force');
  // Dərs ardıcıllığı ilə (ttsTexts kursu sıra ilə gəzir) — kredit çatmasa,
  // əvvəlki dərslər tam olsun, qalanı gələn ay eyni əmrlə tamamlansın.
  final texts = ttsTexts().toList();
  int cost(String t) =>
      t.length +
      (useDummy && _finalVowel.hasMatch(t.replaceAll(_trailingPunct, ''))
          ? _dummy.length + 1
          : 0);
  final todo = [
    for (final t in texts)
      if (force || !File(ttsAsset(t)).existsSync()) t,
  ];
  final need = todo.fold(0, (s, t) => s + cost(t));
  final left = await _creditsLeft();
  var budget = left - 100; // ehtiyat
  final batch = <String>[];
  for (final t in todo) {
    if (cost(t) > budget) break;
    budget -= cost(t);
    batch.add(t);
  }
  stdout.writeln(
    '${texts.length} mətn, ${todo.length} çatışmır (~$need kredit); '
    'kredit $left → indi ${batch.length} yaradılır',
  );
  if (batch.isEmpty) return _writeManifest(texts);

  var made = 0;
  for (final t in batch) {
    try {
      await _make(t, ttsAsset(t), voiceOf(t), model, dummy: useDummy);
      made++;
    } catch (e) {
      stderr.writeln('xəta: $t — $e');
      exitCode = 1;
      if (e is _QuotaError) break;
    }
  }
  _writeManifest(texts);
  final rest = todo.length - made;
  stdout.writeln(
    '$made yeni fayl${rest > 0 ? '; $rest qaldı — gələn ay --force OLMADAN təkrar işlət' : ''}',
  );
}

/// Bir mətni səsləndirib [out] (.m4a) faylına yazır.
Future<void> _make(
  String text,
  String out,
  String voice,
  String model, {
  required bool dummy,
}) async {
  final m = _trailingPunct.firstMatch(text);
  final body = m == null ? text : text.substring(0, m.start);
  final punct = m?.group(1) ?? '';
  final withDummy = dummy && _finalVowel.hasMatch(body);
  final speech = withDummy ? '$body $_dummy$punct' : text;

  final res = await _post(
    '/v1/text-to-speech/$voice/with-timestamps?output_format=pcm_$_sampleRate',
    {
      'text': speech,
      'model_id': model,
      if (_env['ELEVENLABS_SPEED'] case final sp?)
        'voice_settings': {'speed': double.parse(sp)},
    },
  );
  final pcm = base64Decode(res['audio_base64'] as String);
  var samples = Int16List.view(
    pcm.buffer,
    pcm.offsetInBytes,
    pcm.lengthInBytes ~/ 2,
  ).toList();

  if (withDummy) {
    final al = res['alignment'] as Map<String, dynamic>;
    final starts = (al['character_start_times_seconds'] as List).cast<num>();
    final ends = (al['character_end_times_seconds'] as List).cast<num>();
    // Mətnin son hərfinin sonu və köməkçi sözün ilk hərfinin başlanğıcı.
    final bodyEnd = ends[body.length - 1].toDouble();
    final dummyStart = starts[body.length + 1].toDouble();
    final cut = _quietest(samples, bodyEnd - 0.02, dummyStart + 0.06);
    samples = samples.sublist(0, cut);
  }
  _fadeOut(samples);
  samples.addAll(List.filled((0.08 * _sampleRate).round(), 0));

  final wav = File('${Directory.systemTemp.path}/el_${out.hashCode}.wav')
    ..writeAsBytesSync(_wav(samples));
  File(out).parent.createSync(recursive: true);
  final r = await Process.run('afconvert', [
    '-f', 'm4af', '-d', 'aac', '-b', '64000', wav.path, out, //
  ]);
  wav.deleteSync();
  if (r.exitCode != 0) throw 'afconvert: ${r.stderr}';
  stdout.writeln(
    'OK ${out.split('/').last}${withDummy ? ' (kəsilib)' : ''}: $text',
  );
}

/// [fromSec]..[toSec] aralığında 10 ms-lik ən sakit pəncərənin ortası (nümunə indeksi).
int _quietest(List<int> s, double fromSec, double toSec) {
  final win = (0.01 * _sampleRate).round();
  final step = (0.002 * _sampleRate).round();
  final lo = math.max(0, (fromSec * _sampleRate).round());
  final hi = math.min(s.length - win, (toSec * _sampleRate).round());
  var best = hi, bestE = double.infinity;
  for (var i = lo; i <= hi; i += step) {
    var e = 0.0;
    for (var j = i; j < i + win; j++) {
      e += s[j] * s[j].toDouble();
    }
    if (e < bestE) {
      bestE = e;
      best = i + win ~/ 2;
    }
  }
  return best;
}

void _fadeOut(List<int> s) {
  final n = math.min(s.length, (0.012 * _sampleRate).round());
  for (var k = 0; k < n; k++) {
    s[s.length - 1 - k] = (s[s.length - 1 - k] * k / n).round();
  }
}

Uint8List _wav(List<int> samples) {
  final data = ByteData(44 + samples.length * 2);
  void str(int o, String v) {
    for (var i = 0; i < v.length; i++) {
      data.setUint8(o + i, v.codeUnitAt(i));
    }
  }

  str(0, 'RIFF');
  data.setUint32(4, 36 + samples.length * 2, Endian.little);
  str(8, 'WAVEfmt ');
  data.setUint32(16, 16, Endian.little);
  data.setUint16(20, 1, Endian.little);
  data.setUint16(22, 1, Endian.little);
  data.setUint32(24, _sampleRate, Endian.little);
  data.setUint32(28, _sampleRate * 2, Endian.little);
  data.setUint16(32, 2, Endian.little);
  data.setUint16(34, 16, Endian.little);
  str(36, 'data');
  data.setUint32(40, samples.length * 2, Endian.little);
  for (var i = 0; i < samples.length; i++) {
    data.setInt16(44 + i * 2, samples[i].clamp(-32768, 32767), Endian.little);
  }
  return data.buffer.asUint8List();
}

class _QuotaError implements Exception {
  final String msg;
  _QuotaError(this.msg);
  @override
  String toString() => msg;
}

Future<int> _creditsLeft() async {
  final s = await _get('/v1/user/subscription');
  return (s['character_limit'] as int) - (s['character_count'] as int);
}

/// Aylıq limitdə [need] kredit qalıbmı — yoxsa yarımçıq iş başlamasın.
Future<void> _checkQuota(int need) async {
  final left = await _creditsLeft();
  stdout.writeln('Kredit: $left qalıb, ~$need lazımdır');
  if (left < need) {
    throw _QuotaError('Bu ay üçün kredit çatmır ($left < $need)');
  }
}

/// Kitabxanadakı ərəb səsləri (fusha üçün "standard" / "modern standard" aksent).
Future<void> _listArabicVoices() async {
  final r = await _get(
    '/v1/shared-voices?language=ar&page_size=100&sort=usage_character_count_1y',
  );
  for (final v in (r['voices'] as List).cast<Map<String, dynamic>>()) {
    stdout.writeln(
      '${v['public_owner_id']} ${v['voice_id']}  ${v['name']}  '
      '[${v['gender']}, ${v['age']}, ${v['accent']}, ${v['use_case']}] '
      '${(v['description'] as String? ?? '').replaceAll('\n', ' ')}',
    );
  }
}

/// Kitabxana səsini hesaba əlavə edir (yalnız hesabdakı səslər işlənə bilər).
Future<void> _addVoice(String owner, String id, String name) async {
  final r = await _post('/v1/voices/add/$owner/$id', {'new_name': name});
  stdout.writeln('əlavə olundu: ${r['voice_id']}  $name');
}

Future<void> _listVoices() async {
  final r = await _get('/v1/voices');
  for (final v in (r['voices'] as List).cast<Map<String, dynamic>>()) {
    final labels = (v['labels'] as Map?)?.values.join(', ') ?? '';
    stdout.writeln('${v['voice_id']}  ${v['name']}  [$labels]');
  }
}

Future<Map<String, dynamic>> _get(String path) => _req('GET', path);
Future<Map<String, dynamic>> _post(String path, Map<String, dynamic> body) =>
    _req('POST', path, body);

Future<Map<String, dynamic>> _req(
  String method,
  String path, [
  Map<String, dynamic>? body,
]) async {
  final client = HttpClient();
  try {
    final req = await client.openUrl(method, Uri.parse('$_api$path'));
    req.headers.set('xi-api-key', _env['ELEVENLABS_API_KEY']!);
    if (body != null) {
      req.headers.contentType = ContentType.json;
      req.add(utf8.encode(jsonEncode(body)));
    }
    final res = await req.close();
    final text = await res.transform(utf8.decoder).join();
    if (res.statusCode == 401 || res.statusCode == 429) {
      throw _QuotaError('HTTP ${res.statusCode}: $text');
    }
    if (res.statusCode != 200) throw 'HTTP ${res.statusCode}: $text';
    return jsonDecode(text) as Map<String, dynamic>;
  } finally {
    client.close();
  }
}

Map<String, String> _readEnv() {
  final f = File('${Platform.environment['HOME']}/.anamuslim-elevenlabs.env');
  if (!f.existsSync()) return {};
  return {
    for (final line in f.readAsLinesSync())
      if (line.contains('=') && !line.trimLeft().startsWith('#'))
        line.substring(0, line.indexOf('=')).trim(): line
            .substring(line.indexOf('=') + 1)
            .trim(),
  };
}

/// Hazır fayllar: ad → mətn (gen_tts.dart ilə eyni format; test bunu yoxlayır).
void _writeManifest(List<String> texts) {
  File('assets/audio/tts/manifest.json').writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert({
      for (final t in texts)
        if (File(ttsAsset(t)).existsSync()) ttsAsset(t).split('/').last: t,
    }),
  );
}
