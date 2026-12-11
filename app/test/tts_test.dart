import 'dart:convert';
import 'dart:io';

import 'package:lisany/data/course.dart';
import 'package:lisany/data/tts.dart';

import 'audio_source.dart';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ttsTexts bütün dərslərin nümunə və sözlərini əhatə edir', () {
    final texts = ttsTexts();
    for (final l in course) {
      expect(texts, containsAll([for (final e in l.examples) e.ar]));
      expect(texts, containsAll([for (final v in l.vocab) v.ar]));
    }
    // Hazır olan səs faylları (manifest.json) diskdə mövcuddur.
    final manifest = jsonDecode(
      File('assets/audio/tts/manifest.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    for (final entry in manifest.entries) {
      expect(
        audioSource('assets/audio/tts/${entry.key}'),
        isNotNull,
        reason: '${entry.key} (${entry.value})',
      );
    }
  });

  test('fayl adı sabitdir və mətnə görə fərqlidir', () {
    expect(ttsAsset('هَذَا'), ttsAsset('هَذَا'));
    expect(ttsAsset('هَذَا'), isNot(ttsAsset('هَذَا.')));
    expect(
      ttsAsset('هَذَا'),
      matches(RegExp(r'^assets/audio/tts/[0-9a-f]{8}\.m4a$')),
    );
  });
}
