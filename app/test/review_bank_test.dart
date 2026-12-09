import 'dart:math';

import 'package:lisany/data/course.dart';
import 'package:lisany/data/exercises.dart';
import 'package:lisany/data/review_bank.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final only1 = [lesson1];
  final both = [lesson1, lesson2];

  test('hər hissə 10 təkrarsız, düzgün qurulmuş sualdan ibarətdir', () {
    for (var seed = 0; seed < 40; seed++) {
      for (final (p, ls) in [
        for (final p in reviewParts) ...[(p, only1), (p, both)],
      ]) {
        final qs = p.build(Random(seed), ls);
        expect(qs.length, reviewSize, reason: p.id);
        expect(qs.map((q) => q.id).toSet().length, reviewSize, reason: p.id);
        for (final q in qs) {
          if (q.kind == ExKind.match || q.kind == ExKind.order) continue;
          expect(q.options.toSet().length, q.options.length, reason: q.id);
          expect(q.answer, inInclusiveRange(0, q.options.length - 1));
        }
      }
    }
  });

  test('hissələr hər dəfə fərqli suallarla başlayır', () {
    final words = reviewParts.first;
    final firsts = {
      for (var seed = 0; seed < 20; seed++)
        words.build(Random(seed), only1).first.id,
    };
    expect(firsts.length, greaterThan(3));
  });

  test('səhv qeydindəki id-dən sual yenidən qurulur', () {
    final r = Random(1);
    for (final p in reviewParts) {
      for (final q in p.build(r, both)) {
        final again = questionById(lessonOfQuestion(q.id), q.id, r);
        expect(again, isNotNull, reason: q.id);
        expect(again!.kind, q.kind, reason: q.id);
        if (q.kind == ExKind.match) {
          expect(again.pairs, q.pairs, reason: q.id);
          continue;
        }
        // Yanlış variantlar təsadüfi seçilir (dinləmədə əlavə 4-cü variant da),
        // amma düzgün cavab eyni qalmalıdır.
        expect(again.options[again.answer], q.options[q.answer], reason: q.id);
        expect(
          again.options.toSet(),
          q.kind == ExKind.pick ||
                  q.kind == ExKind.word ||
                  q.kind == ExKind.listen
              ? isNotEmpty
              : q.options.toSet(),
        );
      }
    }
    expect(questionById(1, 'x:yox', r), isNull);
  });

  test('yalnız bitmiş dərslərin materialı soruşulur', () {
    final l2 = {
      for (final v in lesson2.vocab) v.ar,
      for (final e in lesson2.examples) e.ar,
    };
    for (var seed = 0; seed < 20; seed++) {
      for (final p in reviewParts) {
        for (final q in p.build(Random(seed), only1)) {
          expect(lessonOfQuestion(q.id), 1, reason: q.id);
          expect(q.options.where(l2.contains), isEmpty, reason: q.id);
        }
      }
    }
  });

  test('sualın dərsi düzgün tapılır', () {
    expect(lessonOfQuestion('q01'), 1);
    expect(lessonOfQuestion('q2_05'), 2);
    expect(lessonOfQuestion('w:بَيْتٌ'), 2);
    expect(lessonOfQuestion('p:lex:bab'), 2);
    expect(lessonOfQuestion('l:ex2_03'), 2);
    expect(lessonOfQuestion('l:ex03'), 1);
    expect(lessonOfQuestion('w:مَنْ'), 1);
  });

  test('düz cavab həmişə doğrudur', () {
    final r = Random(5);
    final plural = questionById(1, 'p:lex:jabal', r)!.shuffled(r);
    expect(plural.options[plural.answer], 'جِبَالٌ');
    final root = questionById(1, 'k:lex:bahr', r)!.shuffled(r);
    expect(root.options[root.answer], 'ب ح ر');
    final rev = questionById(1, 'r:قَلَمٌ', r)!.shuffled(r);
    expect(rev.promptAz, 'qələm');
    expect(rev.options[rev.answer], 'قَلَمٌ');
    final listen = questionById(1, 'l:ex03', r)!.shuffled(r);
    expect(listen.options[listen.answer], 'Bu nədir?');
  });

  test('bütün dərslər üzrə təkrar bankı təkrarsız və yenidən qurulur', () {
    for (var seed = 0; seed < 15; seed++) {
      final r = Random(seed);
      for (final p in reviewParts) {
        final qs = p.build(r, course);
        expect(qs.length, reviewSize, reason: p.id);
        expect(qs.map((q) => q.id).toSet().length, reviewSize, reason: p.id);
        for (final q in qs) {
          final again = questionById(lessonOfQuestion(q.id), q.id, r);
          expect(again, isNotNull, reason: q.id);
        }
      }
    }
  });
}
