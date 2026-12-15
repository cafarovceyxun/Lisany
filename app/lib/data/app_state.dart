import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart'
    show AppLifecycleState, WidgetsBindingObserver;
import 'package:shared_preferences/shared_preferences.dart';

import 'activity.dart';
import 'course.dart';
import 'demo_data.dart';

/// Alt menyunun seçilmiş tabı (dərs ekranlarından "Təkrar"a keçmək üçün).
final shellTab = ValueNotifier<int>(0);

/// Bir səhv: hansı dərsdə, hansı təmrində, hansı söz(lər)də.
/// [at] — son dəfə nə vaxt səhv edildi (UTC ISO; köhnə qeydlərdə boş). Sinxronda
/// silinmə qeydi ilə müqayisə üçündür (`progress_sync.dart`).
class Mistake {
  final int lesson;
  final String exId;
  final List<String> words;
  final String at;
  const Mistake(this.lesson, this.exId, this.words, {this.at = ''});

  String get key => mistakeKey(lesson, exId);

  /// JSON sətri (2026-12-11-dən). Köhnə `dərs|id|söz,söz|vaxt` formatı da oxunur ([decode]),
  /// amma sözdə `,` və ya id-də `|` olanda səhvi itirirdi.
  String encode() => jsonEncode({
    'l': lesson,
    'e': exId,
    'w': words,
    if (at.isNotEmpty) 't': at,
  });

  static Mistake? decode(String s) {
    if (s.startsWith('{')) {
      try {
        final m = jsonDecode(s);
        if (m is! Map || m['l'] is! int || m['e'] is! String) return null;
        return Mistake(m['l'] as int, m['e'] as String, [
          if (m['w'] is List)
            for (final w in m['w'] as List)
              if (w is String) w,
        ], at: m['t'] is String ? m['t'] as String : '');
      } on FormatException {
        return null;
      }
    }
    final p = s.split('|');
    if (p.length != 3 && p.length != 4) return null;
    final l = int.tryParse(p[0]);
    if (l == null) return null;
    return Mistake(
      l,
      p[1],
      p[2].isEmpty ? const [] : p[2].split(','),
      at: p.length == 4 ? p[3] : '',
    );
  }
}

/// Səhvin açarı (silinmə qeydləri bu açarla saxlanır).
String mistakeKey(int lesson, String exId) => '$lesson|$exId';

/// `açar|dəyər` sətrini son `|`-dən bölür (açarın özündə `|` ola bilər, dəyərdə yox).
(String, String)? _splitLast(String s) {
  final i = s.lastIndexOf('|');
  return i <= 0 ? null : (s.substring(0, i), s.substring(i + 1));
}

/// Prototip üçün qlobal vəziyyət, cihazda yadda saxlanır (shared_preferences).
/// Real app-da Riverpod + drift olacaq.
class AppState extends ChangeNotifier with WidgetsBindingObserver {
  AppState({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;
  SharedPreferences? _prefs;
  Timer? _ticker;

  static const maxHearts = 5;
  static const heartRegen = Duration(minutes: 30);

  int streak = 0;
  String? lastStudyDay; // 'yyyy-mm-dd'
  /// Bitmiş dərslər: dərs nömrəsi → ən yaxşı nəticə (%).
  final Map<int, int> lessonScores = {};

  /// Keçilmiş səviyyə sayı (0..[Lesson.levelCount]): dərs nömrəsi → səviyyə.
  /// 1-ci səviyyə = dərsin özü; növbəti dərs [unlockLevel]-də açılır.
  final Map<int, int> lessonLevels = {};

  /// [maxLevelMistakes]-dən çox səhvlə bitən səviyyə: dərs → (səviyyə, nəticə %).
  /// Dərsin səhvləri düzəldiləndə tamamlanır ([completeFixedLevel]). Cihaza
  /// aiddir, sinxronlanmır.
  final Map<int, (int level, int score)> pendingLevels = {};

  /// Görünüş: true = oyunvari (yol xəritəsi, 3D düymələr, XP, ürəklər), false = minimal.
  bool playful = true;

  /// XP-nin bazası: cihaz üzrə sayğacdan əvvəlki tək ədəd (köhnə versiyalar, başqa cihazların
  /// köhnə XP-si). Sinxronda maksimumla birləşir (`progress_sync.dart`).
  int xpBase = 0;

  /// Cihaz id → o cihazda qazanılan XP (bu cihaz yalnız öz sətrini artırır).
  final Map<String, int> xpBy = {};

  /// Ümumi XP.
  int get xp => xpBy.values.fold(xpBase, (s, v) => s + v);

  int hearts = maxHearts;

  /// Səhvlər (ən köhnədən yeniyə). "Səhvləri düzəlt" məşqi bunlardan qurulur.
  final List<Mistake> mistakes = [];

  /// Düzəldilən səhvlər: açar ([mistakeKey]) → silinmə vaxtı (UTC ISO). Sinxron
  /// birləşmədir — bu qeyd olmasa, silinən səhv o biri cihazdan/serverdən geri gəlirdi.
  final Map<String, String> clearedMistakes = {};

  /// Bu vaxta qədərki silinmə qeydləri atılıb (`progress_sync.dart` → `mistakesClearedFloor`).
  String? clearedMistakesFloor;

  /// Təkrar hissələri: hissə id → son tamamlanma günü ('yyyy-mm-dd').
  final Map<String, String> reviewDone = {};

  /// Növbəti ürəyin bərpa sayğacının başladığı an (ürəklər dolu olanda null).
  DateTime? _regenFrom;

  /// Son "Proqresi sıfırla" anı (ISO, UTC). Hesab sinxronunda sonra sıfırlanan tərəf qalib gəlir
  /// (`progress_sync.dart`), yoxsa sıfırlanmış irəliləyiş o biri cihazdan geri qayıdardı.
  String? resetAt;

  /// Bu quraşdırmanın sabit təsadüfi id-si: gündəlik fəaliyyət cihaz üzrə saxlanır
  /// (`activity.dart` — iki cihaz eyni gün oxuyanda sayğaclar toplanır, itmir).
  String deviceId = '';

  /// Gündəlik fəaliyyət (bütün cihazlar, hesabla sinxronlanır).
  ActivityLog activity = {};

  /// İlk açılış axını (üstünlüklər → bildiriş → hesab → müəllim) keçilib.
  bool onboarded = false;

  /// Müəllim baxışı: bütün dərslər və səviyyələr açıqdır, ürək itmir. Cihaza aiddir
  /// (sinxronlanmır) — irəliləyiş adi qaydada yazılır, istəsə dərsləri bitirə də bilər.
  bool teacherMode = false;

  /// İstifadəçi müəllim olduğunu bildirib (açılışda «Bəli, müəlliməm» və ya Hesab → Müəllim modu).
  /// «Müəllim baxışı» açarı yalnız onda görünür.
  bool isTeacher = false;

  // ---------------------------------------------------------------- yükləmə

  Future<void> load() async {
    final p = _prefs = await SharedPreferences.getInstance();
    streak = p.getInt('streak') ?? 0;
    lastStudyDay = p.getString('lastStudyDay');
    lessonScores
      ..clear()
      ..addEntries(
        (p.getStringList('lessonScores') ?? const [])
            .map((e) => e.split('|'))
            .where((e) => e.length == 2)
            .map((e) => (int.tryParse(e[0]), int.tryParse(e[1])))
            .where((e) => e.$1 != null && e.$2 != null)
            .map((e) => MapEntry(e.$1!, e.$2!)),
      );
    // köhnə versiya: yalnız Dərs 1 saxlanırdı
    if (p.getBool('lesson1Done') ?? false) {
      lessonScores.putIfAbsent(1, () => p.getInt('lesson1Score') ?? 0);
      p.remove('lesson1Done');
      p.remove('lesson1Score');
    }
    lessonLevels
      ..clear()
      ..addEntries(
        (p.getStringList('lessonLevels') ?? const [])
            .map((e) => e.split('|'))
            .where((e) => e.length == 2)
            .map((e) => (int.tryParse(e[0]), int.tryParse(e[1])))
            .where((e) => e.$1 != null && e.$2 != null)
            .map((e) => MapEntry(e.$1!, e.$2!.clamp(1, Lesson.levelCount))),
      );
    // səviyyələrdən əvvəlki versiya: bitmiş dərs = 1-ci səviyyə keçilib
    for (final n in lessonScores.keys) {
      lessonLevels.putIfAbsent(n, () => 1);
    }
    pendingLevels.clear();
    for (final e in p.getStringList('pendingLevels') ?? const <String>[]) {
      final v = e.split('|').map(int.tryParse).toList();
      if (v case [final n?, final lv?, final score?]) {
        pendingLevels[n] = (lv.clamp(1, Lesson.levelCount), score);
      }
    }
    playful = p.getBool('playful') ?? true;
    // 'xp' açarı əvvəl ümumi XP idi — indi baza; bu cihazın sonrakı qazancı `xpBy`-dadır.
    xpBase = p.getInt('xp') ?? 0;
    xpBy.clear();
    try {
      final by = jsonDecode(p.getString('xpBy') ?? '{}');
      if (by is Map) {
        for (final e in by.entries) {
          if (e.key is String && e.value is int && (e.value as int) > 0) {
            xpBy[e.key as String] = e.value as int;
          }
        }
      }
    } on FormatException {
      // pozulmuş dəyər — sayğac sıfırdan
    }
    hearts = p.getInt('hearts') ?? maxHearts;
    final from = p.getInt('regenFrom');
    _regenFrom = from == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(from);
    mistakes
      ..clear()
      ..addAll(
        (p.getStringList('mistakes') ?? const [])
            .map(Mistake.decode)
            .whereType<Mistake>(),
      );
    clearedMistakes
      ..clear()
      ..addEntries(
        (p.getStringList('clearedMistakes') ?? const [])
            .map(_splitLast)
            .whereType<(String, String)>()
            .where((e) => e.$1.contains('|'))
            .map((e) => MapEntry(e.$1, e.$2)),
      );
    clearedMistakesFloor = p.getString('clearedMistakesFloor');
    reviewDone
      ..clear()
      ..addEntries(
        (p.getStringList('reviewDone') ?? const [])
            .map(_splitLast)
            .whereType<(String, String)>()
            .map((e) => MapEntry(e.$1, e.$2)),
      );
    resetAt = p.getString('resetAt');
    deviceId = p.getString('deviceId') ?? _newDeviceId();
    try {
      activity = parseActivity(jsonDecode(p.getString('activity') ?? '{}'));
    } catch (_) {
      activity = {};
    }
    teacherMode = p.getBool('teacherMode') ?? false;
    isTeacher = p.getBool('isTeacher') ?? teacherMode;
    // Açılış axınından əvvəlki versiyada artıq oxuyan istifadəçiyə onu göstərmirik.
    onboarded =
        p.getBool('onboarded') ??
        (lessonScores.isNotEmpty || xp > 0 || mistakes.isNotEmpty);
    _written.clear();
    _checkStreak();
    _regen();
    _save();
    _syncTicker();
  }

  /// Saxlanan dəyərlər (null = açar silinir).
  Map<String, Object?> _snapshot() => {
    'streak': streak,
    'lastStudyDay': lastStudyDay,
    'lessonScores': [
      for (final e in lessonScores.entries) '${e.key}|${e.value}',
    ],
    'lessonLevels': [
      for (final e in lessonLevels.entries) '${e.key}|${e.value}',
    ],
    'pendingLevels': [
      for (final MapEntry(key: n, value: (lv, score)) in pendingLevels.entries)
        '$n|$lv|$score',
    ],
    'playful': playful,
    'xp': xpBase,
    'xpBy': jsonEncode(xpBy),
    'hearts': hearts,
    'mistakes': [for (final m in mistakes) m.encode()],
    'clearedMistakes': [
      for (final e in clearedMistakes.entries) '${e.key}|${e.value}',
    ],
    'clearedMistakesFloor': clearedMistakesFloor,
    'reviewDone': [for (final e in reviewDone.entries) '${e.key}|${e.value}'],
    'regenFrom': _regenFrom?.millisecondsSinceEpoch,
    'resetAt': resetAt,
    'deviceId': deviceId,
    'activity': jsonEncode(activityToJson(activity)),
    'onboarded': onboarded,
    'teacherMode': teacherMode,
    'isTeacher': isTeacher,
  };

  /// Son yazılan dəyərlər — [_save] yalnız dəyişən açarları yazır (əvvəl hər cavabda
  /// bütün açarlar yenidən yazılırdı; indi adətən 1–3 açar).
  final Map<String, Object?> _written = {};

  void _save() {
    final p = _prefs;
    if (p == null) return;
    for (final MapEntry(:key, :value) in _snapshot().entries) {
      final old = _written.containsKey(key) ? _written[key] : p.get(key);
      _written[key] = value;
      if (old is List && value is List
          ? listEquals(old, value)
          : old == value) {
        continue;
      }
      switch (value) {
        case null:
          p.remove(key);
        case int v:
          p.setInt(key, v);
        case bool v:
          p.setBool(key, v);
        case String v:
          p.setString(key, v);
        case List<String> v:
          p.setStringList(key, v);
      }
    }
  }

  /// Ürək bərpası sayğacı yalnız ürək əskik olanda işləyir (əvvəl dolu ürəkdə də
  /// 20 saniyədən bir oyanırdı). Yüklənməmiş vəziyyətdə (widget testləri) qurulmur.
  void _syncTicker() {
    final need = _prefs != null && !_disposed && hearts < maxHearts;
    if (!need) {
      _ticker?.cancel();
      _ticker = null;
    } else {
      _ticker ??= Timer.periodic(const Duration(seconds: 20), (_) {
        if (_regen()) {
          _save();
          notifyListeners();
        }
        _syncTicker();
      });
    }
  }

  bool _disposed = false;

  /// Ürək bərpası sayğacı işləyirmi (testlər üçün).
  @visibleForTesting
  bool get tickerActive => _ticker?.isActive ?? false;

  /// App ön plana qayıdanda: gün dəyişibsə seriyanı yoxla, ürəkləri bərpa et.
  /// Fona keçəndə yazılmamış heç nə qalmır — [_save] hər dəyişiklikdə dərhal yazır.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || _prefs == null) return;
    final before = (streak, hearts);
    _checkStreak();
    _regen();
    if (before != (streak, hearts)) {
      _changed();
    } else {
      _syncTicker();
    }
  }

  static String _newDeviceId() {
    const abc = 'abcdefghijkmnpqrstuvwxyz23456789';
    final r = Random.secure();
    return List.generate(8, (_) => abc[r.nextInt(abc.length)]).join();
  }

  void _changed() {
    _save();
    _syncTicker();
    notifyListeners();
  }

  /// Bu cihazın XP sayğacına əlavə.
  void _addXp(int n) {
    if (n <= 0) return;
    if (deviceId.isEmpty) deviceId = _newDeviceId();
    xpBy[deviceId] = (xpBy[deviceId] ?? 0) + n;
  }

  Future<void> reset() async {
    streak = 0;
    lastStudyDay = null;
    lessonScores.clear();
    lessonLevels.clear();
    pendingLevels.clear();
    xpBase = 0;
    xpBy.clear();
    hearts = maxHearts;
    _regenFrom = null;
    mistakes.clear();
    clearedMistakes.clear();
    clearedMistakesFloor = null;
    reviewDone.clear();
    activity = {};
    resetAt = _clock().toUtc().toIso8601String();
    _changed();
  }

  // ---------------------------------------------------------------- hesab sinxronu

  /// Sinxronlanan hissə (`data/account/progress_sync.dart`-dakı format).
  Map<String, Object?> exportProgress() => {
    'v': 1,
    'resetAt': ?resetAt,
    'lessonScores': {for (final e in lessonScores.entries) '${e.key}': e.value},
    'lessonLevels': {for (final e in lessonLevels.entries) '${e.key}': e.value},
    'xp': xpBase,
    'xpBy': {...xpBy},
    'streak': streak,
    'lastStudyDay': ?lastStudyDay,
    'reviewDone': {...reviewDone},
    'mistakes': [
      for (final m in mistakes)
        {
          'l': m.lesson,
          'e': m.exId,
          'w': m.words,
          if (m.at.isNotEmpty) 't': m.at,
        },
    ],
    'mistakesCleared': {...clearedMistakes},
    'mistakesClearedFloor': ?clearedMistakesFloor,
    'activity': activityToJson(activity),
  };

  /// Serverdən gələn (artıq birləşdirilmiş) irəliləyişi tətbiq edir. Ürəklər toxunulmur.
  void importProgress(Map<String, Object?> p) {
    Map<String, Object?> map(Object? v) =>
        v is Map ? v.cast<String, Object?>() : const {};
    Map<int, int> ints(Object? v) => {
      for (final e in map(v).entries)
        if (int.tryParse(e.key) case final k? when e.value is int)
          k: e.value as int,
    };
    lessonScores
      ..clear()
      ..addAll(ints(p['lessonScores']));
    lessonLevels
      ..clear()
      ..addAll({
        for (final e in ints(p['lessonLevels']).entries)
          e.key: e.value.clamp(1, Lesson.levelCount),
      });
    for (final n in lessonScores.keys) {
      lessonLevels.putIfAbsent(n, () => 1);
    }
    xpBase = p['xp'] is int ? p['xp'] as int : 0;
    xpBy
      ..clear()
      ..addAll({
        for (final e in map(p['xpBy']).entries)
          if (e.key.isNotEmpty && e.value is int && (e.value as int) > 0)
            e.key: e.value as int,
      });
    streak = p['streak'] is int ? p['streak'] as int : 0;
    lastStudyDay = p['lastStudyDay'] is String
        ? p['lastStudyDay'] as String
        : null;
    final newReset = p['resetAt'] is String ? p['resetAt'] as String : null;
    // Başqa cihazda sıfırlanıb — gözləyən səviyyə də köhnə irəliləyişə aiddir.
    if (newReset != resetAt) pendingLevels.clear();
    resetAt = newReset;
    reviewDone
      ..clear()
      ..addAll({
        for (final e in map(p['reviewDone']).entries)
          if (e.value is String) e.key: e.value as String,
      });
    mistakes
      ..clear()
      ..addAll([
        if (p['mistakes'] is List)
          for (final m in p['mistakes'] as List)
            if (m is Map && m['l'] is int && m['e'] is String)
              Mistake(m['l'] as int, m['e'] as String, [
                if (m['w'] is List)
                  for (final w in m['w'] as List)
                    if (w is String) w,
              ], at: m['t'] is String ? m['t'] as String : ''),
      ]);
    clearedMistakes
      ..clear()
      ..addAll({
        for (final e in map(p['mistakesCleared']).entries)
          if (e.value is String) e.key: e.value as String,
      });
    clearedMistakesFloor = p['mistakesClearedFloor'] is String
        ? p['mistakesClearedFloor'] as String
        : null;
    activity = parseActivity(p['activity']);
    _checkStreak();
    _changed();
  }

  // ---------------------------------------------------------------- fəaliyyət

  /// Gün → fəaliyyət (bütün cihazlar toplanıb).
  Map<String, DayActivity> get dailyActivity => sumByDay(activity);

  DayActivity get todayActivity => dailyActivity[_today] ?? DayActivity.zero;

  /// Bu cihazın bugünkü sətrini dəyişir (saxlamır — çağıran `_changed` edir).
  void _bump(DayActivity Function(DayActivity) f) {
    if (deviceId.isEmpty) deviceId = _newDeviceId();
    final days = activity.putIfAbsent(deviceId, () => {});
    days[_today] = f(days[_today] ?? DayActivity.zero);
    activity = pruneActivity(activity);
  }

  /// Bir sual cavablandı. [review] — təkrar / səhvləri düzəlt / Quran məşqi;
  /// [took] — sualın göstərilməsindən cavaba qədər (2 dəqiqədən çoxu sayılmır).
  void recordAnswer({
    required bool right,
    required bool review,
    Duration took = Duration.zero,
  }) {
    final sec = took.inSeconds.clamp(0, 120);
    _bump(
      (d) => review
          ? d.copyWith(
              reviewAnswered: d.reviewAnswered + 1,
              reviewCorrect: d.reviewCorrect + (right ? 1 : 0),
              seconds: d.seconds + sec,
            )
          : d.copyWith(
              answered: d.answered + 1,
              correct: d.correct + (right ? 1 : 0),
              seconds: d.seconds + sec,
            ),
    );
    _changed();
  }

  // ---------------------------------------------------------------- ardıcıllıq

  static String _day(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  String get _today => _day(_clock());

  /// Təqvim günü ilə (24 saat çıxmaq yay vaxtına keçid günü səhv gün verir: 23 saatlıq
  /// gündən sonra 00:00–01:00 arası «dünən» srağagün olurdu və seriya qırılırdı).
  String get _yesterday {
    final n = _clock();
    return _day(DateTime(n.year, n.month, n.day - 1));
  }

  bool get studiedToday => lastStudyDay == _today;

  /// Dünən də, bu gün də oxunmayıbsa, seriya qırılıb.
  void _checkStreak() {
    if (lastStudyDay != null &&
        lastStudyDay != _today &&
        lastStudyDay != _yesterday) {
      streak = 0;
    }
  }

  /// Gün ərzində ilk dərs/təkrar seriyanı artırır.
  void _markStudied() {
    _checkStreak();
    if (studiedToday) return;
    streak = lastStudyDay == _yesterday ? streak + 1 : 1;
    lastStudyDay = _today;
  }

  // ---------------------------------------------------------------- ürəklər

  /// Keçən vaxta görə ürəkləri bərpa edir. Dəyişiklik olubsa true qaytarır.
  bool _regen() {
    if (hearts >= maxHearts) {
      final had = _regenFrom != null;
      _regenFrom = null;
      return had;
    }
    final now = _clock();
    final from = _regenFrom ??= now;
    final n = now.difference(from).inSeconds ~/ heartRegen.inSeconds;
    if (n <= 0) return false;
    hearts = (hearts + n).clamp(0, maxHearts);
    _regenFrom = hearts >= maxHearts ? null : from.add(heartRegen * n);
    return true;
  }

  /// Növbəti ürəyə qalan vaxt (ürəklər doludursa null).
  Duration? get nextHeartIn {
    _regen();
    final from = _regenFrom;
    if (from == null) return null;
    final left = heartRegen - _clock().difference(from);
    return left.isNegative ? Duration.zero : left;
  }

  bool get outOfHearts {
    _regen();
    return playful && !teacherMode && hearts <= 0;
  }

  void loseHeart() {
    if (teacherMode) return;
    _regen();
    if (hearts <= 0) return;
    if (hearts >= maxHearts) _regenFrom = _clock();
    hearts--;
    _changed();
  }

  void gainHeart() {
    _regen();
    if (hearts >= maxHearts) return;
    hearts++;
    if (hearts >= maxHearts) _regenFrom = null;
    _changed();
  }

  // ---------------------------------------------------------------- səhvlər

  List<Mistake> mistakesFor(int lesson) => [
    for (final m in mistakes)
      if (m.lesson == lesson) m,
  ];

  /// Səhvi olan dərslər (artan sıra ilə).
  List<int> get lessonsWithMistakes =>
      ({for (final m in mistakes) m.lesson}.toList()..sort());

  /// Dərsdə səhv edilən sözlər (təkrarsız, səhv sırası ilə).
  List<String> mistakeWords(int lesson) =>
      {for (final m in mistakesFor(lesson)) ...m.words}.toList();

  /// Dərsdə təmrin səhv edildi. Eyni təmrin təkrar səhv olsa, sözlər birləşir.
  void addMistake(int lesson, String exId, List<String> words) {
    final i = mistakes.indexWhere((m) => m.lesson == lesson && m.exId == exId);
    if (i >= 0) {
      final old = mistakes.removeAt(i);
      words = {...old.words, ...words}.toList();
    }
    mistakes.add(Mistake(lesson, exId, words, at: _now));
    clearedMistakes.remove(mistakeKey(lesson, exId));
    _changed();
  }

  String get _now => _clock().toUtc().toIso8601String();

  /// Səhvi silir və silinməni yadda saxlayır (sinxronda geri gəlməsin). Var idisə true.
  bool _dropMistake(int lesson, String exId) {
    final before = mistakes.length;
    mistakes.removeWhere((m) => m.lesson == lesson && m.exId == exId);
    if (mistakes.length == before) return false;
    clearedMistakes[mistakeKey(lesson, exId)] = _now;
    return true;
  }

  /// Dərsin özündə düzgün cavab verildi — səhv silinir (ürək verilmir).
  bool hasMistake(int lesson, String exId) =>
      mistakes.any((m) => m.lesson == lesson && m.exId == exId);

  void clearMistake(int lesson, String exId) {
    if (_dropMistake(lesson, exId)) _changed();
  }

  /// "Səhvləri düzəlt" məşqində düzgün cavab: səhv silinir, +2 XP,
  /// oyunvari rejimdə itirilən ürək qaytarılır. Ürək verildisə true.
  bool fixMistake(int lesson, String exId) {
    _dropMistake(lesson, exId);
    _addXp(2);
    _bump((d) => d.copyWith(fixed: d.fixed + 1));
    _markStudied();
    _regen();
    final gotHeart = playful && hearts < maxHearts;
    if (gotHeart) {
      hearts++;
      if (hearts >= maxHearts) _regenFrom = null;
    }
    _changed();
    return gotHeart;
  }

  // ---------------------------------------------------------------- dərslər

  void setPlayful(bool v) {
    playful = v;
    _changed();
  }

  void setTeacherMode(bool v) {
    teacherMode = v;
    if (v) isTeacher = true;
    _changed();
  }

  void markTeacher() {
    if (isTeacher) return;
    isTeacher = true;
    _changed();
  }

  void finishOnboarding() {
    onboarded = true;
    _changed();
  }

  bool isDone(int lesson) => lessonScores.containsKey(lesson);

  /// Ən azı bir dərs bitibmi (təkrar bölməsi açılır).
  bool get anyDone => lessonScores.isNotEmpty;

  /// Bitmiş dərslər (artan sıra ilə).
  List<Lesson> get doneLessons => [
    for (final l in course)
      if (isDone(l.n)) l,
  ];

  /// Növbəti keçiləcək dərs (hamısı bitibsə null).
  Lesson? get nextLesson =>
      course.where((l) => statusOf(l.n) == LessonStatus.current).firstOrNull;

  List<Vocab> get learned => [for (final l in doneLessons) ...l.vocab];

  int get learnedQuranOccurrences =>
      learned.fold(0, (s, v) => s + v.quranCount);

  double get coverage => learnedQuranOccurrences / quranTotalWords;

  /// Növbəti dərsin açılması üçün keçilməli səviyyə (3 = «Çətin»).
  /// 2026-12-14-dək 1-ci səviyyə kifayət idi; istifadəçi materialı tam
  /// öyrənmədən irəli gedirdi.
  static const unlockLevel = 3;

  /// Səviyyə bu qədər səhvlə də dərhal keçilir; çoxdursa, səhvlər düzəldiləndə
  /// tamamlanır (istifadəçinin qərarı, 2026-12-15; bir gün əvvəl 0 idi).
  static const maxLevelMistakes = 3;

  static bool levelPassed(int correct, int total) =>
      total > 0 && total - correct <= maxLevelMistakes;

  /// [n]-dən sonrakı dərsi açmaq üçün lazım olan səviyyə sayı: [unlockLevel],
  /// amma məzmunu hələ olmayan («TEZLİKLƏ») səviyyə tələb olunmur — ardıcıl
  /// hazır səviyyələr qədər (ən azı 1).
  int requiredLevels(int n) {
    final l = lessonByN(n);
    if (l == null) return unlockLevel;
    var k = 0;
    while (k < unlockLevel && l.hasLevel(k + 1)) {
      k++;
    }
    return max(k, 1);
  }

  /// [n] dərsi növbəti dərsi açıb (lazımi səviyyələr keçilib).
  bool unlocksNext(int n) => isDone(n) && levelsDone(n) >= requiredLevels(n);

  /// Ən böyük nömrəli bitmiş dərs (0 = heç biri).
  int get _lastDone => lessonScores.keys.fold(0, max);

  /// Bitmiş dərs → done, amma növbəti dərsi hələ açmayan ən son bitmiş dərs
  /// → current (yolda «DAVAM ET»: səviyyələri keçmək lazımdır). Məzmunu hazır
  /// olan və əvvəlki dərsi [unlocksNext] olan → current; müəllim baxışında
  /// məzmunu hazır olan qalan dərslər → open. Köhnə istifadəçinin bitmiş
  /// dərsləri açıq qalır, başlanmamış növbəti dərs isə yeni qaydaya tabedir.
  LessonStatus statusOf(int n) {
    if (isDone(n)) {
      return !unlocksNext(n) && n == _lastDone
          ? LessonStatus.current
          : LessonStatus.done;
    }
    if (lessonByN(n) == null) return LessonStatus.locked;
    if (n == 1 || unlocksNext(n - 1)) return LessonStatus.current;
    return teacherMode ? LessonStatus.open : LessonStatus.locked;
  }

  /// Keçilmiş səviyyə sayı (0 = dərs hələ bitməyib).
  int levelsDone(int n) => lessonLevels[n] ?? (isDone(n) ? 1 : 0);

  /// Bütün səviyyələr keçilib (tac).
  bool isMastered(int n) => levelsDone(n) >= Lesson.levelCount;

  /// Növbəti keçiləcək səviyyə (1..5); hamısı keçilibsə və ya növbəti
  /// səviyyənin məzmunu hələ hazır deyilsə null.
  int? nextLevel(int n) {
    final d = levelsDone(n);
    if (d >= Lesson.levelCount) return null;
    final l = lessonByN(n);
    return l == null || l.hasLevel(d + 1) ? d + 1 : null;
  }

  /// Səviyyə çox səhvlə bitdi ([levelPassed] deyil): XP və günün fəallığı
  /// yazılır, səviyyə isə səhvlər düzəldilənə qədər gözləyir ([pendingLevels]).
  void recordLevelAttempt(
    int n,
    int score, {
    required int level,
    int earnedXp = 0,
  }) {
    _addXp(earnedXp);
    if (levelsDone(n) < level) pendingLevels[n] = (level, score);
    _bump((d) => d.copyWith(lessons: d.lessons + 1));
    _markStudied();
    _changed();
  }

  /// [n] dərsinin səhvləri düzəldilib — gözləyən səviyyə varsa tamamlanır və
  /// nömrəsi qaytarılır, yoxsa null. XP və fəallıq cəhdin özündə yazılıb.
  /// [allFixed] — məşq sona çatıb: qalan səhvin sualı artıq məzmunda yoxdur.
  int? completeFixedLevel(int n, {bool allFixed = false}) {
    final p = pendingLevels[n];
    if (p == null || (!allFixed && mistakesFor(n).isNotEmpty)) return null;
    final (level, score) = p;
    final isNew = levelsDone(n) < level;
    _passLevel(n, score, level);
    _changed();
    return isNew ? level : null;
  }

  void _passLevel(int n, int score, int level) {
    if (level == 1 || !isDone(n)) {
      final old = lessonScores[n];
      lessonScores[n] = old != null && old > score ? old : score;
    }
    final lv = level.clamp(1, Lesson.levelCount);
    if (levelsDone(n) < lv) lessonLevels[n] = lv;
    if (pendingLevels[n] case (final p, _) when p <= levelsDone(n)) {
      pendingLevels.remove(n);
    }
  }

  /// [level] səviyyəsi keçildi ([levelPassed]). 1-ci səviyyə dərsi bitmiş sayır
  /// (nəticə [lessonScores]-ə yazılır); 2–5 yalnız səviyyəni artırır. Növbəti
  /// dərs [requiredLevels] keçiləndə açılır ([unlocksNext]).
  void completeLesson(int n, int score, {int earnedXp = 0, int level = 1}) {
    _addXp(earnedXp);
    _passLevel(n, score, level);
    _bump((d) => d.copyWith(lessons: d.lessons + 1));
    _markStudied();
    _changed();
  }

  bool reviewDoneToday(String part) => reviewDone[part] == _today;

  /// Təkrar hissəsi bitdi: +5 XP + hər düz cavaba 1 XP; 70%+ olsa +1 ürək.
  ({int xp, bool heart}) completeReviewPart(
    String part,
    int correct,
    int total,
  ) {
    final earned = 5 + correct;
    _addXp(earned);
    _bump((d) => d.copyWith(reviews: d.reviews + 1));
    _markStudied();
    reviewDone[part] = _today;
    _regen();
    final gotHeart = playful && correct * 10 >= total * 7 && hearts < maxHearts;
    if (gotHeart) {
      hearts++;
      if (hearts >= maxHearts) _regenFrom = null;
    }
    _changed();
    return (xp: earned, heart: gotHeart);
  }

  @override
  void dispose() {
    _disposed = true;
    _ticker?.cancel();
    super.dispose();
  }
}

final appState = AppState();
