import 'dart:math';

import 'package:lisany/data/exercises.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('variantlar qarışdırılanda düzgün cavab eyni qalır', () {
    for (var seed = 0; seed < 50; seed++) {
      final r = Random(seed);
      for (final e in lesson1Exercises) {
        final s = e.shuffled(r);
        expect(s.id, e.id);
        expect(s.options.toSet(), e.options.toSet());
        if (e.kind != ExKind.order && e.kind != ExKind.match) {
          expect(s.options[s.answer], e.options[e.answer], reason: e.id);
        }
      }
    }
  });

  test('variantların yeri sessiyadan sessiyaya dəyişir', () {
    final q01 = lesson1Exercises.first;
    final positions = {
      for (var seed = 0; seed < 30; seed++) q01.shuffled(Random(seed)).answer,
    };
    expect(positions.length, greaterThan(1));
  });

  test('səhv sözlərdən "mənasını seç" sualları yaranır', () {
    final q = wordQuiz(['مَنْ', 'رَجُلٌ', 'ـٌ', 'yoxdur'], Random(1));
    expect(q.map((e) => e.promptAr), [
      'مَنْ',
      'رَجُلٌ',
    ]); // qayda və naməlum ötürülür
    for (final e in q) {
      expect(e.kind, ExKind.word);
      expect(e.options.length, optionCount);
      expect(e.options.toSet().length, optionCount);
      expect(e.options[e.answer], gloss(e.promptAr!)!.$1);
    }
  });

  test('dinləmə suallarına 4-cü variant əlavə olunur, düz cavab dəyişmir', () {
    final pool = listenPool(upTo: 2);
    for (var seed = 0; seed < 20; seed++) {
      final r = Random(seed);
      for (final e in lesson1Exercises.where((e) => e.kind == ExKind.listen)) {
        final m = withMoreOptions(e, pool, r);
        expect(m.options.length, optionCount, reason: e.id);
        expect(m.options.toSet().length, optionCount, reason: e.id);
        expect(m.options[m.answer], e.options[e.answer], reason: e.id);
        // Əlavə variant eyni cümlənin tərcüməsi ola bilməz.
        final same = pool
            .where((p) => p.$1 == e.promptAr)
            .map((p) => p.$2)
            .toSet();
        for (final o in m.options.skip(e.options.length)) {
          expect(same.contains(o), isFalse, reason: '${e.id}: $o');
        }
      }
    }
  });

  test('başqa növ təmrinlərə variant əlavə olunmur', () {
    final pool = listenPool(upTo: 2);
    for (final e in lesson1Exercises.where((e) => e.kind != ExKind.listen)) {
      expect(identical(withMoreOptions(e, pool, Random(1)), e), isTrue);
    }
  });
}
