// İltiqa-us-sakinəyn: sükunla bitən söz vəsl həmzəli sözlə (الـ, ابْن, اسْم, …) qarşılaşanda
// sükun hərəkə alır — قَرَأَتِ الْقُرْآنَ, خُذِ الْقَلَمَ, بِعْتُمُ الْجَمَلَ, هُمُ الَّذِينَ, مِنَ الْبَيْتِ.
// Audit (2026-12-11) 7 belə səhv tapdı; bu test bütün dərs məzmununu yoxlayır.
import 'package:flutter_test/flutter_test.dart';
import 'package:lisany/data/course.dart';
import 'package:lisany/data/exercises.dart';

const _sukun = 'ْ';
final _diacritics = RegExp('[ً-ٰٟـ]');
// Cümlə içində fasilə — ondan sonra vəsl həmzəsi oxunuşda birləşmir.
final _pause = RegExp(r'[،؛.:؟!,;?\-—–"«»()]');

String _bare(String s) => s.replaceAll(_diacritics, '');

/// Düzgün cavabla doldurulmuş cümlə(lər).
Iterable<String> _sentences(Ex ex) sync* {
  switch (ex.kind) {
    case ExKind.choice || ExKind.ending when ex.promptAr != null:
      final parts = ex.promptAr!.split('___');
      if (parts.length < 2 || ex.answer >= ex.options.length) return;
      final fills = ex.options[ex.answer].split(' ... ');
      final b = StringBuffer(parts.first);
      for (var i = 1; i < parts.length; i++) {
        final f = fills.length == parts.length - 1 ? fills[i - 1] : fills.first;
        b
          ..write(f.startsWith('ـ') ? f.substring(1) : f)
          ..write(parts[i]);
      }
      yield b.toString();
    case ExKind.order when ex.orderAnswer != null:
      yield ex.orderAnswer!;
      yield* ex.orderAlts;
    case ExKind.listen when ex.promptAr != null:
      yield ex.promptAr!;
    default:
  }
}

/// Sükunlu söz + vəsl həmzəli söz cütləri (arada fasilə yoxdursa).
List<String> iltiqaErrors(String sentence) {
  final tokens = sentence.split(RegExp(r'\s+'));
  final out = <String>[];
  for (var i = 0; i < tokens.length - 1; i++) {
    final cur = tokens[i], next = tokens[i + 1];
    if (!cur.endsWith(_sukun)) continue; // durğu ilə bitirsə də keçir
    // Bu repoda qət həmzəsi أ/إ ilə yazılır — sözün əvvəlindəki çılpaq ا vəsl həmzəsidir.
    if (!_bare(next).startsWith('ا')) continue;
    if (_pause.hasMatch(next[0])) continue;
    out.add('$cur $next');
  }
  return out;
}

void main() {
  test('detektor: səhvi tutur, düzgünü və fasiləni buraxır', () {
    expect(iltiqaErrors('قَرَأَتْ الْقُرْآنَ'), isNotEmpty);
    expect(iltiqaErrors('هُمْ الَّذِينَ'), isNotEmpty);
    expect(iltiqaErrors('قَرَأَتِ الْقُرْآنَ'), isEmpty);
    expect(iltiqaErrors('مِنَ الْبَيْتِ'), isEmpty);
    expect(iltiqaErrors('ذَهَبْتُ، الْبَيْتُ'), isEmpty);
    expect(iltiqaErrors('لَمْ أَذْهَبْ'), isEmpty);
  });

  test('dərs məzmununda iltiqa-us-sakinəyn səhvi yoxdur', () {
    final errors = <String>[];
    for (final l in course) {
      for (final e in l.examples) {
        for (final p in iltiqaErrors(e.ar)) {
          errors.add('${e.id}: $p');
        }
      }
      for (final ex in [
        ...l.exercises,
        ...l.level2,
        ...l.level3,
        ...l.level4,
        ...l.level5,
      ]) {
        for (final s in _sentences(ex)) {
          for (final p in iltiqaErrors(s)) {
            errors.add('${ex.id}: $p');
          }
        }
      }
    }
    expect(errors, isEmpty, reason: errors.join('\n'));
  });
}
