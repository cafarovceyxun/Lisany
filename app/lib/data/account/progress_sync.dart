/// Hesabla sinxronlanan irəliləyiş — JSON (serverdə `lisany_accounts.progress`).
///
/// ```json
/// {"v":1, "resetAt":"…", "lessonScores":{"1":90}, "lessonLevels":{"1":3}, "xp":120,
///  "xpBy":{"k3x9a2":35,"p7m2q8":12}, "streak":4, "lastStudyDay":"2026-12-08", "reviewDone":{"b1":"2026-12-08"},
///  "mistakes":[{"l":1,"e":"q1_03","w":["بَيْتٌ"],"t":"2026-12-08T10:00:00.000Z"}],
///  "mistakesCleared":{"1|q1_02":"2026-12-08T11:00:00.000Z"},
///  "mistakesClearedFloor":"2026-09-01T08:00:00.000Z",
///  "activity":{"k3x9a2":{"2026-12-08":{"a":40,"c":32}}}}
/// ```
/// XP = `xp` + `xpBy`-ın cəmi ([totalXp]). `xp` — baza: 1.5.0 və köhnə versiyaların tək ədədi,
/// maksimumla birləşir (bir dəfə sayılır). `xpBy` — bu formatdan sonra qazanılan XP, cihaz üzrə
/// (`deviceId`, `activity` kimi): hər cihaz yalnız öz sayğacını artırır, birləşmə cihaz üzrə
/// maksimumdur, ona görə oflayn iki cihazın qazancı toplanır və təkrar birləşmə ikiqat saymır.
/// Yeni app `xp`-yə heç vaxt `xpBy`-ı qatmır: köhnə app `xp`-ni görüb öz ədədi ilə maksimumlayır
/// və `xpBy`-ı (tanımadığı açarı) atır — sayğaclar yeni cihazların yerli nüsxəsindən növbəti
/// sinxronda geri gəlir, baza isə onları heç vaxt içinə almır (ikiqat sayılmır).
/// `mistakesCleared` — düzəldilən səhvlərin silinmə vaxtı: səhv yalnız silinmədən sonra
/// yenidən edilibsə (`t` daha yenidir) qalır, yoxsa birləşmə onu o biri cihazdan geri gətirərdi.
/// Silinmə qeydləri [mistakesClearedKeepDays] gündən köhnə olanda atılır; atılanların ən yenisi
/// `mistakesClearedFloor`-dur: o vaxta qədər edilmiş səhv birləşmədə yalnız floor-u olan tərəfdə
/// də varsa qalır (həmin tərəf onu ya düzəldib qeydini atıb, ya heç görməyib — `_mergeMistakes`).
/// `activity` — gündəlik fəaliyyət (`activity.dart`), müəllim paneli onu oxuyur.
/// Ürəklər və görünüş rejimi cihaza aiddir, sinxronlanmır.
library;

import 'dart:convert';

import '../activity.dart';
import '../course.dart';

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

  final (:mistakes, :cleared, :floor) = _mergeMistakes([a, b]);

  final xa = _int(a['xp']), xb = _int(b['xp']);
  return {
    'v': progressVersion,
    if (ra.isNotEmpty) 'resetAt': ra,
    'lessonScores': _maxInts(a['lessonScores'], b['lessonScores']),
    'lessonLevels': _maxInts(a['lessonLevels'], b['lessonLevels']),
    'xp': xa > xb ? xa : xb,
    'xpBy': _maxCounts(a['xpBy'], b['xpBy']),
    'streak': streak,
    'lastStudyDay': ?day,
    'reviewDone': _maxStrings(a['reviewDone'], b['reviewDone']),
    'mistakes': mistakes,
    'mistakesCleared': cleared,
    'mistakesClearedFloor': ?floor,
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
    _maxCounts(p['xpBy'], null).isEmpty &&
    _mistakes(p['mistakes']).isEmpty &&
    _maxStrings(p['mistakesCleared'], null).isEmpty &&
    _map(p['reviewDone']).isEmpty &&
    parseActivity(p['activity']).isEmpty &&
    _str(p['resetAt']) == null;

/// Tip səhvlərini atır, açarları sabit sıraya salır (müqayisə [progressKey] ilə).
Map<String, Object?> normalizeProgress(Map<String, Object?> p) {
  final reset = _str(p['resetAt']);
  final day = _str(p['lastStudyDay']);
  final (:mistakes, :cleared, :floor) = _mergeMistakes([p]);
  return {
    'v': progressVersion,
    'resetAt': ?reset,
    'lessonScores': _maxInts(p['lessonScores'], null),
    'lessonLevels': _maxInts(p['lessonLevels'], null),
    'xp': _int(p['xp']),
    'xpBy': _maxCounts(p['xpBy'], null),
    'streak': _int(p['streak']),
    'lastStudyDay': ?day,
    'reviewDone': _maxStrings(p['reviewDone'], null),
    'mistakes': mistakes,
    'mistakesCleared': cleared,
    'mistakesClearedFloor': ?floor,
    'activity': activityToJson(pruneActivity(parseActivity(p['activity']))),
  };
}

/// Ümumi XP: baza (`xp`) + cihaz sayğaclarının cəmi (`xpBy`).
int totalXp(Map<String, Object?> p) =>
    _maxCounts(p['xpBy'], null).values.fold(_int(p['xp']), (s, v) => s + v);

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

/// Cihaz → sayğac: açar üzrə maksimum (boş açar atılır), açarlar sıralı.
Map<String, int> _maxCounts(Object? a, Object? b) {
  final out = <String, int>{};
  for (final m in [_map(a), _map(b)]) {
    for (final e in m.entries) {
      if (e.key.isEmpty) continue;
      final v = _int(e.value);
      final old = out[e.key];
      if (old == null || v > old) out[e.key] = v;
    }
  }
  final keys = out.keys.toList()..sort();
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

typedef _Mistake = ({int l, String e, List<String> w, String t});

List<_Mistake> _mistakes(Object? v) => [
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
          t: m['t'] is String ? m['t'] as String : '',
        ),
];

/// Silinmə qeydləri neçə gün saxlanır (ən yeni qeyd/səhv vaxtından geri, saata baxmadan).
const mistakesClearedKeepDays = 90;

/// Vaxt [w]-dən gec deyil (vaxtsız köhnə qeyd `''` həmişə erkəndir).
bool _notAfter(String t, String w) {
  final pw = DateTime.tryParse(w);
  if (pw == null) return false;
  final pt = DateTime.tryParse(t);
  return pt == null || !pt.isAfter(pw);
}

String? _later(String? a, String? b) {
  if (a == null) return b;
  if (b == null) return a;
  return _notAfter(a, b) ? b : a;
}

/// Səhvləri silinmə qeydləri ilə birləşdirir ([sides] — bir və ya iki irəliləyiş): eyni
/// təmrinin qeydləri bir olur (sözlər qoşulur, vaxt ən yenisidir); silinmədən sonra edilməyən
/// səhv atılır. Silinmə qeydi yalnız səhv atılıbsa qalır (yenidən edilən səhvin qeydi lazım
/// deyil).
///
/// Köhnə qeydlərin atılması: [mistakesClearedKeepDays] gündən köhnə silinmə qeydi atılır,
/// atılanların ən yenisi `floor` olur. Bir tərəfin səhvi o biri tərəfin floor-undan əvvəl
/// edilibsə və o tərəfdə bu təmrin yoxdursa, səhv atılır: o tərəf onu ya düzəldib (qeydi
/// sonradan atılıb — köhnə nüsxə geri qayıtmasın), ya heç görməyib (90+ gün sinxronlanmamış
/// cihazın köhnə səhvi — itməsi qəbul edilir). Tərəfin öz səhvi öz floor-u ilə atılmır.
({
  List<Map<String, Object?>> mistakes,
  Map<String, String> cleared,
  String? floor,
})
_mergeMistakes(List<Map<String, Object?>> sides) {
  var cleared = <String, String>{};
  String? floor;
  final lists = <List<_Mistake>>[];
  final floors = <String?>[];
  for (final p in sides) {
    cleared = _maxStrings(p['mistakesCleared'], cleared);
    final f = _str(p['mistakesClearedFloor']);
    final fv = f != null && DateTime.tryParse(f) != null ? f : null;
    floors.add(fv);
    floor = _later(floor, fv);
    lists.add(_mistakes(p['mistakes']));
  }
  final keySets = [
    for (final l in lists) {for (final m in l) '${m.l}|${m.e}'},
  ];
  final byKey = <String, _Mistake>{};
  for (var i = 0; i < lists.length; i++) {
    for (final m in lists[i]) {
      final k = '${m.l}|${m.e}';
      final c = cleared[k];
      // Düzəldilməzdən əvvəlki qeyd atılır.
      if (c != null && m.t.compareTo(c) <= 0) continue;
      var stale = false;
      for (var j = 0; j < lists.length; j++) {
        final f = floors[j];
        if (j != i &&
            f != null &&
            !keySets[j].contains(k) &&
            _notAfter(m.t, f)) {
          stale = true;
        }
      }
      if (stale) continue;
      final old = byKey[k];
      byKey[k] = old == null
          ? m
          : (
              l: m.l,
              e: m.e,
              w: {...old.w, ...m.w}.toList(),
              t: m.t.compareTo(old.t) > 0 ? m.t : old.t,
            );
    }
  }
  for (final k in byKey.keys) {
    cleared.remove(k);
  }
  // Köhnə silinmə qeydləri: ən yeni vaxtdan [mistakesClearedKeepDays] gün əvvəlkilər.
  DateTime? newest;
  for (final t in [...cleared.values, for (final m in byKey.values) m.t]) {
    final d = DateTime.tryParse(t);
    if (d != null && (newest == null || d.isAfter(newest))) newest = d;
  }
  if (newest != null) {
    final cut = newest.subtract(const Duration(days: mistakesClearedKeepDays));
    cleared.removeWhere((_, c) {
      final d = DateTime.tryParse(c);
      if (d == null || !d.isBefore(cut)) return false;
      floor = _later(floor, d.toUtc().toIso8601String());
      return true;
    });
  }
  final keys = cleared.keys.toList()..sort();
  return (
    mistakes: [
      for (final m in byKey.values)
        {'l': m.l, 'e': m.e, 'w': m.w, if (m.t.isNotEmpty) 't': m.t},
    ],
    cleared: {for (final k in keys) k: cleared[k]!},
    floor: floor,
  );
}

/// Serverə AÇIQ gedən yeganə hissə — reytinq və dost profili üçün rəqəmlər
/// (qalanı şifrəlidir, `vault.dart`).
Map<String, Object?> progressSummary(Map<String, Object?> p) {
  final n = normalizeProgress(p);
  final levels = (n['lessonLevels'] as Map).cast<String, int>();
  return {
    'lessonsDone': (n['lessonScores'] as Map).length,
    'crowns': levels.values.where((v) => v >= Lesson.levelCount).length,
    'xp': totalXp(n),
    'streak': n['streak'],
    'lastStudyDay': ?n['lastStudyDay'],
    'lessonLevels': levels,
  };
}
