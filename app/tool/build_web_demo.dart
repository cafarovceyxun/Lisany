// Sayt üçün Dərs 1 demosu: app-ın öz dərs məlumatından JSON + səs + şəkil çıxarır.
//   cd app && dart run tool/build_web_demo.dart
// Çıxış: backend/oracle/web/demo/ (lesson1.json, audio/, img/) — /download səhifəsi oxuyur.
// Dərsi burada əl ilə yazma: mətn, izah və səs app-dakı ilə eyni qalmalıdır.
import 'dart:convert';
import 'dart:io';

import 'package:lisany/data/course.dart';
import 'package:lisany/data/exercises.dart';
import 'package:lisany/data/tts.dart';
import 'package:lisany/data/vocab_images.dart';

void main() {
  final out = Directory('../backend/oracle/web/demo');
  if (out.existsSync()) out.deleteSync(recursive: true);
  Directory('${out.path}/audio').createSync(recursive: true);
  Directory('${out.path}/img').createSync(recursive: true);

  final missing = <String>[];
  String? audio(String ar) {
    final src = File(ttsAsset(ar));
    if (!src.existsSync()) {
      missing.add(ar);
      return null;
    }
    final name = src.uri.pathSegments.last;
    src.copySync('${out.path}/audio/$name');
    return 'audio/$name';
  }

  String? image(String id) {
    final path = vocabImages[id];
    if (path == null) return null;
    final name = File(path).uri.pathSegments.last;
    File(path).copySync('${out.path}/img/$name');
    return 'img/$name';
  }

  final l = lesson1;
  final json = {
    'n': l.n,
    'ar': l.ar,
    'az': l.az,
    'objectives': l.objectives,
    'diagram': [l.diagram.$1, l.diagram.$2, l.diagram.$3],
    'diagramLabels': [l.diagramLabels.$1, l.diagramLabels.$2],
    'structure': l.structure,
    'keyTitle': l.keyTitle,
    'keyWords': [
      for (final k in l.keyWords) [k.$1, k.$2, k.$3],
    ],
    'examples': [
      for (final e in l.examples)
        {'ar': e.ar, 'az': e.az, 'audio': audio(e.ar)},
    ],
    'vocab': [
      for (final v in l.vocab)
        {
          'ar': v.ar,
          'az': v.az,
          'root': v.root,
          'plural': v.plural,
          'img': image(v.id),
          'audio': audio(v.ar),
        },
    ],
    'exercises': [
      for (final e in l.exercises)
        {
          'id': e.id,
          'kind': e.kind.name,
          'title': e.title,
          'promptAr': e.promptAr,
          'promptAz': e.promptAz,
          'hint': e.hint,
          'options': e.options,
          'answer': e.answer,
          'orderAnswer': e.orderAnswer,
          'pairs': e.pairs,
          if (e.kind == ExKind.listen && e.promptAr != null)
            'audio': audio(e.promptAr!),
        },
    ],
  };
  File('${out.path}/lesson1.json').writeAsStringSync(jsonEncode(json));
  for (final s in ['correct_1', 'wrong_1', 'complete']) {
    File('assets/audio/sfx/$s.wav').copySync('${out.path}/audio/$s.wav');
  }
  if (missing.isNotEmpty) {
    stderr.writeln('Səsi olmayan mətnlər: $missing');
    exitCode = 1;
  }
  stdout.writeln('Hazırdır: ${out.path} (${l.exercises.length} təmrin)');
}
