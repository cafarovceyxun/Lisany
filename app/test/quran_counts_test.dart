import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lisany/data/course.dart';

/// "Quranda N×" rəqəmləri Quranic Arabic Corpus-dan sayılıb:
/// `content/quran_counts.json` (hər sözün say qaydası + nəticə),
/// `content/tools/quran_corpus_counts.py` (Corpus-a qarşı yoxlama, `--apply`).
void main() {
  final counts = (jsonDecode(
    File('../content/quran_counts.json').readAsStringSync(),
  ) as Map<String, dynamic>).cast<String, Map<String, dynamic>>();
  final vocab = [for (final l in course) ...l.vocab];

  test('hər lüğət sözünün Corpus qaydası var və rəqəm ona uyğundur', () {
    final wrong = <String>[];
    for (final v in vocab) {
      final e = counts[v.id];
      if (e == null) {
        wrong.add('${v.id} ${v.ar}: quran_counts.json-da yoxdur');
      } else if (e['count'] != v.quranCount) {
        wrong.add('${v.id} ${v.ar}: ${v.quranCount}, Corpus ${e['count']}');
      }
    }
    expect(wrong, isEmpty, reason: 'quran_corpus_counts.py --apply işlət');
  });

  test('quran_counts.json-da artıq söz yoxdur', () {
    final ids = {for (final v in vocab) v.id};
    expect(counts.keys.where((k) => !ids.contains(k)), isEmpty);
  });
}
