/// Gündəlik fəaliyyət — müəllim paneli və İrəliləyiş qrafiki üçün.
///
/// Sinxron formatı (`progress.activity`): cihaz id → gün → sayğaclar.
/// ```json
/// {"k3x9a2": {"2026-12-08": {"a":40,"c":32,"ra":12,"rc":10,"l":2,"r":1,"f":3,"s":610}}}
/// ```
/// Hər cihaz yalnız öz sətrini artırır, ona görə birləşmə (`progress_sync.dart`) sahə üzrə
/// maksimumdur — iki cihazda eyni gün oxuyanda da heç nə itmir və iki dəfə sayılmır. Göstəriləndə
/// cihazlar toplanır ([sumByDay]). Server də eyni cür toplayır (`lisany_activity_days`).
library;

/// Bir günün sayğacları.
class DayActivity {
  /// Dərsdə cavablanan / düzgün təmrinlər.
  final int answered, correct;

  /// Təkrarda (bölmə təkrarı, səhvləri düzəlt, Quran məşqi) cavablanan / düzgün suallar.
  final int reviewAnswered, reviewCorrect;

  /// Bitirilən dərs səviyyələri, təkrar seansları, düzəldilən səhvlər.
  final int lessons, reviews, fixed;

  /// Aktiv vaxt (saniyə): hər sualda göstərilməsindən cavaba qədər, ən çoxu 2 dəqiqə.
  final int seconds;

  const DayActivity({
    this.answered = 0,
    this.correct = 0,
    this.reviewAnswered = 0,
    this.reviewCorrect = 0,
    this.lessons = 0,
    this.reviews = 0,
    this.fixed = 0,
    this.seconds = 0,
  });

  static const zero = DayActivity();

  /// Bütün tapşırıqlar (dərs + təkrar).
  int get tasks => answered + reviewAnswered;
  int get tasksCorrect => correct + reviewCorrect;
  bool get isEmpty => tasks == 0 && lessons == 0 && reviews == 0 && fixed == 0;

  /// Düzgün cavab faizi (tapşırıq yoxdursa null).
  int? get accuracy => tasks == 0 ? null : (tasksCorrect * 100 / tasks).round();

  int get minutes => (seconds / 60).round();

  static int _i(Object? v) => v is int && v > 0
      ? v
      : v is double && v.isFinite && v > 0
      ? v.floor()
      : 0;

  factory DayActivity.fromJson(Object? j) {
    if (j is! Map) return zero;
    return DayActivity(
      answered: _i(j['a']),
      correct: _i(j['c']),
      reviewAnswered: _i(j['ra']),
      reviewCorrect: _i(j['rc']),
      lessons: _i(j['l']),
      reviews: _i(j['r']),
      fixed: _i(j['f']),
      seconds: _i(j['s']),
    );
  }

  /// Sıfır sahələr yazılmır (ölçü kiçik qalsın).
  Map<String, int> toJson() => {
    if (answered > 0) 'a': answered,
    if (correct > 0) 'c': correct,
    if (reviewAnswered > 0) 'ra': reviewAnswered,
    if (reviewCorrect > 0) 'rc': reviewCorrect,
    if (lessons > 0) 'l': lessons,
    if (reviews > 0) 'r': reviews,
    if (fixed > 0) 'f': fixed,
    if (seconds > 0) 's': seconds,
  };

  DayActivity operator +(DayActivity o) => DayActivity(
    answered: answered + o.answered,
    correct: correct + o.correct,
    reviewAnswered: reviewAnswered + o.reviewAnswered,
    reviewCorrect: reviewCorrect + o.reviewCorrect,
    lessons: lessons + o.lessons,
    reviews: reviews + o.reviews,
    fixed: fixed + o.fixed,
    seconds: seconds + o.seconds,
  );

  /// Sahə üzrə maksimum (eyni cihazın eyni gününün iki nüsxəsi).
  DayActivity max(DayActivity o) {
    int m(int a, int b) => a > b ? a : b;
    return DayActivity(
      answered: m(answered, o.answered),
      correct: m(correct, o.correct),
      reviewAnswered: m(reviewAnswered, o.reviewAnswered),
      reviewCorrect: m(reviewCorrect, o.reviewCorrect),
      lessons: m(lessons, o.lessons),
      reviews: m(reviews, o.reviews),
      fixed: m(fixed, o.fixed),
      seconds: m(seconds, o.seconds),
    );
  }

  DayActivity copyWith({
    int? answered,
    int? correct,
    int? reviewAnswered,
    int? reviewCorrect,
    int? lessons,
    int? reviews,
    int? fixed,
    int? seconds,
  }) => DayActivity(
    answered: answered ?? this.answered,
    correct: correct ?? this.correct,
    reviewAnswered: reviewAnswered ?? this.reviewAnswered,
    reviewCorrect: reviewCorrect ?? this.reviewCorrect,
    lessons: lessons ?? this.lessons,
    reviews: reviews ?? this.reviews,
    fixed: fixed ?? this.fixed,
    seconds: seconds ?? this.seconds,
  );
}

/// Cihaz → gün → fəaliyyət.
typedef ActivityLog = Map<String, Map<String, DayActivity>>;

/// Neçə gün saxlanır (ən yeni gündən geri).
const activityKeepDays = 60;

/// Ən çox neçə cihazın tarixçəsi saxlanır (ən son aktiv olanlar).
const activityMaxDevices = 6;

final _dayRe = RegExp(r'^\d{4}-\d{2}-\d{2}$');

/// Real təqvim günü (`2026-99-99` deyil): DateTime.parse onu irəli sürüşdürər, ən yeni gün
/// sayılıb bütün tarixçəni kəsərdi.
bool _isDay(String s) {
  if (!_dayRe.hasMatch(s)) return false;
  final d = DateTime.tryParse(s);
  return d != null && dayKey(d) == s;
}

ActivityLog parseActivity(Object? v) {
  final out = <String, Map<String, DayActivity>>{};
  if (v is! Map) return out;
  for (final dev in v.entries) {
    if (dev.key is! String || dev.value is! Map) continue;
    final days = <String, DayActivity>{};
    for (final d in (dev.value as Map).entries) {
      if (d.key is! String || !_isDay(d.key as String)) continue;
      final a = DayActivity.fromJson(d.value);
      if (!a.isEmpty || a.seconds > 0) days[d.key as String] = a;
    }
    if (days.isNotEmpty) out[dev.key as String] = days;
  }
  return out;
}

/// Birləşmə: cihaz/gün üzrə sahə maksimumu, sonra köhnə günlər və artıq cihazlar atılır.
ActivityLog mergeActivity(ActivityLog a, ActivityLog b) {
  final out = <String, Map<String, DayActivity>>{};
  for (final log in [a, b]) {
    for (final dev in log.entries) {
      final days = out.putIfAbsent(dev.key, () => {});
      for (final d in dev.value.entries) {
        final old = days[d.key];
        days[d.key] = old == null ? d.value : old.max(d.value);
      }
    }
  }
  return pruneActivity(out);
}

/// Saata baxmadan (deterministik): ən yeni gündən [activityKeepDays] gün əvvəlkiləri atır.
ActivityLog pruneActivity(ActivityLog log) {
  String? newest;
  final latest = <String, String>{};
  for (final dev in log.entries) {
    for (final d in dev.value.keys) {
      if (newest == null || d.compareTo(newest) > 0) newest = d;
      final l = latest[dev.key];
      if (l == null || d.compareTo(l) > 0) latest[dev.key] = d;
    }
  }
  if (newest == null) return {};
  final n = DateTime.parse(newest);
  final cut = dayKey(n.subtract(const Duration(days: activityKeepDays - 1)));
  final devs = latest.keys.toList()
    ..sort((x, y) {
      final c = latest[y]!.compareTo(latest[x]!);
      return c != 0 ? c : x.compareTo(y);
    });
  final keep = devs.take(activityMaxDevices).toList()..sort();
  final out = <String, Map<String, DayActivity>>{};
  for (final dev in keep) {
    final days = log[dev]!.keys.where((d) => d.compareTo(cut) >= 0).toList()
      ..sort();
    if (days.isEmpty) continue;
    out[dev] = {for (final d in days) d: log[dev]![d]!};
  }
  return out;
}

Map<String, Object?> activityToJson(ActivityLog log) => {
  for (final dev in (log.keys.toList()..sort()))
    dev: {
      for (final d in (log[dev]!.keys.toList()..sort()))
        d: log[dev]![d]!.toJson(),
    },
};

/// Cihazlar toplanır: gün → fəaliyyət.
Map<String, DayActivity> sumByDay(ActivityLog log) {
  final out = <String, DayActivity>{};
  for (final dev in log.values) {
    for (final d in dev.entries) {
      out[d.key] = (out[d.key] ?? DayActivity.zero) + d.value;
    }
  }
  return out;
}

/// Serverin artıq topladığı `{"gün": {...}}` formatı (müəllim paneli).
Map<String, DayActivity> parseDays(Object? v) => {
  if (v is Map)
    for (final e in v.entries)
      if (e.key is String && _isDay(e.key as String))
        e.key as String: DayActivity.fromJson(e.value),
};

String dayKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// [end] daxil olmaqla son [n] günün açarları (köhnədən yeniyə).
List<String> lastDays(DateTime end, int n) => [
  for (var i = n - 1; i >= 0; i--)
    dayKey(DateTime(end.year, end.month, end.day - i)),
];

/// Son [n] günün cəmi.
DayActivity totalOf(Map<String, DayActivity> days, DateTime end, int n) =>
    lastDays(
      end,
      n,
    ).fold(DayActivity.zero, (s, d) => s + (days[d] ?? DayActivity.zero));
