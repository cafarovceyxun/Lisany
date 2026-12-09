/// Hesabla sinxronlanan irəliləyiş — JSON (serverdə `lisany_accounts.progress`).
///
/// ```json
/// {"v":1, "resetAt":"…", "lessonScores":{"1":90}, "lessonLevels":{"1":3}, "xp":120,
///  "streak":4, "lastStudyDay":"2026-12-08", "reviewDone":{"b1":"2026-12-08"},
///  "mistakes":[{"l":1,"e":"q1_03","w":["بَيْتٌ"]}],
///  "activity":{"k3x9a2":{"2026-12-08":{"a":40,"c":32}}}}
/// ```
/// `activity` — gündəlik fəaliyyət (`activity.dart`), müəllim paneli onu oxuyur.
/// Ürəklər və görünüş rejimi cihaza aiddir, sinxronlanmır.
library;

import 'dart:convert';

import '../activity.dart';

const progressVersion = 1;

/// İki cihazın irəliləyişini birləşdirir (birlik: heç bir cihazın qazancı itmir).
///
/// İstisna — sıfırlama: `resetAt` fərqlidirsə, sonra sıfırlanan tərəf bütövlükdə qalib gəlir,
/// yoxsa sıfırlanmış irəliləyiş o biri cihazdan geri qayıdardı.
Map<String, Object?> mergeProgress(
  Map<String, Object?> a,
  Map<String, Object?> b,
) {
  if (isEmptyProgress(b)) return normalizeProgress(a);
  if (isEmptyProgress(a)) return normalizeProgress(b);
  final ra = _str(a['resetAt']) ?? '';
  final rb = _str(b['resetAt']) ?? '';
  if (ra != rb) return normalizeProgress(ra.compareTo(rb) > 0 ? a : b);

  final sa = _str(a['lastStudyDay']), sb = _str(b['lastStudyDay']);
  final int streak;
  final String? day;
  final c = (sa ?? '').compareTo(sb ?? '');
  if (c > 0) {
    (streak, day) = (_int(a['streak']), sa);
  } else if (c < 0) {
    (streak, day) = (_int(b['streak']), sb);
  } else {
    final x = _int(a['streak']), y = _int(b['streak']);
    (streak, day) = (x > y ? x : y, sa);
  }

  final mistakes = <String, ({int l, String e, List<String> w})>{};
  for (final m in [..._mistakes(a['mistakes']), ..._mistakes(b['mistakes'])]) {
    final k = '${m.l}|${m.e}';
    final old = mistakes[k];
    mistakes[k] = old == null
        ? m
        : (l: m.l, e: m.e, w: {...old.w, ...m.w}.toList());
  }

  final xa = _int(a['xp']), xb = _int(b['xp']);
  return {
    'v': progressVersion,
    if (ra.isNotEmpty) 'resetAt': ra,
    'lessonScores': _maxInts(a['lessonScores'], b['lessonScores']),
    'lessonLevels': _maxInts(a['lessonLevels'], b['lessonLevels']),
    'xp': xa > xb ? xa : xb,
    'streak': streak,
    'lastStudyDay': ?day,
    'reviewDone': _maxStrings(a['reviewDone'], b['reviewDone']),
    'mistakes': [
      for (final m in mistakes.values) {'l': m.l, 'e': m.e, 'w': m.w},
    ],
    'activity': activityToJson(
      mergeActivity(parseActivity(a['activity']), parseActivity(b['activity'])),
    ),
  };
}

/// Heç bir qazanc yoxdursa (yeni hesab / təzə cihaz).
bool isEmptyProgress(Map<String, Object?> p) =>
    _map(p['lessonScores']).isEmpty &&
    _map(p['lessonLevels']).isEmpty &&
    _int(p['xp']) == 0 &&
    _mistakes(p['mistakes']).isEmpty &&
    _map(p['reviewDone']).isEmpty &&
    parseActivity(p['activity']).isEmpty &&
    _str(p['resetAt']) == null;

/// Tip səhvlərini atır, açarları sabit sıraya salır (müqayisə [progressKey] ilə).
Map<String, Object?> normalizeProgress(Map<String, Object?> p) {
  final reset = _str(p['resetAt']);
  final day = _str(p['lastStudyDay']);
  return {
    'v': progressVersion,
    'resetAt': ?reset,
    'lessonScores': _maxInts(p['lessonScores'], null),
    'lessonLevels': _maxInts(p['lessonLevels'], null),
    'xp': _int(p['xp']),
    'streak': _int(p['streak']),
    'lastStudyDay': ?day,
    'reviewDone': _maxStrings(p['reviewDone'], null),
    'mistakes': [
      for (final m in _mistakes(p['mistakes'])) {'l': m.l, 'e': m.e, 'w': m.w},
    ],
    'activity': activityToJson(pruneActivity(parseActivity(p['activity']))),
  };
}

/// Müqayisə açarı: eyni məzmun → eyni sətir.
String progressKey(Map<String, Object?> p) => jsonEncode(normalizeProgress(p));

Map<String, Object?> _map(Object? v) =>
    v is Map ? v.cast<String, Object?>() : const {};

String? _str(Object? v) => v is String && v.isNotEmpty ? v : null;

int _int(Object? v) => v is int
    ? (v < 0 ? 0 : v)
    : v is double && v.isFinite
    ? (v < 0 ? 0 : v.floor())
    : 0;

Map<String, int> _maxInts(Object? a, Object? b) {
  final out = <String, int>{};
  for (final m in [_map(a), _map(b)]) {
    for (final e in m.entries) {
      if (int.tryParse(e.key) == null) continue;
      final v = _int(e.value);
      final old = out[e.key];
      if (old == null || v > old) out[e.key] = v;
    }
  }
  final keys = out.keys.toList()
    ..sort((x, y) => int.parse(x).compareTo(int.parse(y)));
  return {for (final k in keys) k: out[k]!};
}

Map<String, String> _maxStrings(Object? a, Object? b) {
  final out = <String, String>{};
  for (final m in [_map(a), _map(b)]) {
    for (final e in m.entries) {
      final v = _str(e.value);
      if (v == null) continue;
      final old = out[e.key];
      if (old == null || v.compareTo(old) > 0) out[e.key] = v;
    }
  }
  final keys = out.keys.toList()..sort();
  return {for (final k in keys) k: out[k]!};
}

List<({int l, String e, List<String> w})> _mistakes(Object? v) => [
  if (v is List)
    for (final m in v)
      if (m is Map && m['l'] is int && m['e'] is String)
        (
          l: m['l'] as int,
          e: m['e'] as String,
          w: [
            if (m['w'] is List)
              for (final w in m['w'] as List)
                if (w is String) w,
          ],
        ),
];

/// Serverə AÇIQ gedən yeganə hissə — reytinq və dost profili üçün rəqəmlər
/// (qalanı şifrəlidir, `vault.dart`).
Map<String, Object?> progressSummary(Map<String, Object?> p) {
  final n = normalizeProgress(p);
  final levels = (n['lessonLevels'] as Map).cast<String, int>();
  return {
    'lessonsDone': (n['lessonScores'] as Map).length,
    'crowns': levels.values.where((v) => v >= 3).length,
    'xp': n['xp'],
    'streak': n['streak'],
    'lastStudyDay': ?n['lastStudyDay'],
    'lessonLevels': levels,
  };
}
