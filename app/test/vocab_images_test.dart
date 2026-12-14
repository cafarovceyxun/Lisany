import 'dart:io';

import 'package:lisany/data/course.dart';
import 'package:lisany/data/vocab_images.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'lüğət şəkilləri: hər açar real sözdür, fayl var və pubspec-də qeyd olunub',
    () {
      final ids = {for (final v in allVocab) v.id};
      final pubspec = File('pubspec.yaml').readAsStringSync();
      expect(pubspec, contains('- assets/vocab/'));
      expect(vocabImages, isNotEmpty);
      for (final e in vocabImages.entries) {
        expect(ids, contains(e.key), reason: '${e.key} lüğətdə yoxdur');
        expect(File(e.value).existsSync(), isTrue, reason: '${e.value} yoxdur');
        expect(
          File(e.value).lengthSync(),
          lessThan(200 * 1024),
          reason: e.value,
        );
      }
      final jabal = allVocab.firstWhere((v) => v.id == 'lex:jabal');
      expect(vocabImageOf(jabal.ar), 'assets/vocab/jabal.jpg');
      expect(vocabImageOf('مَنْ'), isNull);
    },
  );

  test('insan sözləri şəkil paylaşmır (qohumluq səhnədən seçilir)', () {
    // Tək fiqur «ata», «qardaş», «oğul»u ayırmır — content/blender/PLAN.md.
    // Hər biri öz səhnəsidir (vurğulanan fiqur qızılı altlıqdadır); eyni
    // fayla bağlansa, şəkilli sualda iki variant düz görünər.
    const people = [
      'lex:rajul', 'lex:imraah', 'lex:walad', 'lex:bint', 'lex:ab', //
      'lex:umm', 'lex:ibn', 'lex:akh', 'lex:ukht', 'lex:qawm', 'lex:nas',
    ];
    final files = [for (final id in people) vocabImages[id]];
    expect(files, everyElement(isNotNull));
    expect(files.toSet(), hasLength(people.length));
  });

  group('təmrin şəkli cavabı vermir', () {
    const jabal = 'assets/vocab/jabal.jpg';
    test('sonluq sualı: söz bütün variantlardadır → şəkil var', () {
      expect(
        exerciseImage(
          ['ـٌ', 'جَبَلٌ'],
          ['جَبَلًا', 'جَبَلٍ', 'جَبَلٌ'],
          optionsArabic: true,
          checked: false,
        ),
        jabal,
      );
    });
    test('boşluq: söz yalnız düz variantdadır → cavabdan sonra', () {
      const opts = ['رَجُلٌ', 'جَبَلٌ'];
      expect(
        exerciseImage(['جَبَلٌ'], opts, optionsArabic: true, checked: false),
        isNull,
      );
      expect(
        exerciseImage(['جَبَلٌ'], opts, optionsArabic: true, checked: true),
        jabal,
      );
    });
    test(
      'dinləmə: məna bir variantdadır → cavabdan sonra; heç birində → var',
      () {
        expect(
          exerciseImage(
            ['جَبَلٌ'],
            ['Bu dağdır.', 'Bu dənizdir.'],
            optionsArabic: false,
            checked: false,
          ),
          isNull,
        );
        expect(
          exerciseImage(
            ['جَبَلٌ'],
            ['Bu nədir?', 'Bu kimdir?'],
            optionsArabic: false,
            checked: false,
          ),
          jabal,
        );
      },
    );
    test('şəkli olmayan söz atlanır, növbətisi götürülür', () {
      expect(
        exerciseImage(
          ['هَذَا', 'جَبَلٌ'],
          const [],
          optionsArabic: true,
          checked: true,
        ),
        jabal,
      );
    });
  });
}
