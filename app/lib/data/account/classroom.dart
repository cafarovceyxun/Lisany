/// Müəllim modu: siniflər, sinif kodu, şagird razılığı (server:
/// `backend/supabase/migrations/20261208190000_lisany_teachers.sql`).
///
/// Razılıq = üzvlük: şagird kodu yazıb, müəllimin nə görəcəyini oxuyub özü qoşulur
/// ([Classroom.join]); ayrılanda ([Classroom.leave]) müəllim dərhal heç nə görmür.
/// Müəllim şagirdi əlavə edə bilməz, yalnız çıxara bilər.
///
/// Sinif lövhəsi ([Classroom.board]): müəllim açsa sinfin ümumi rəqəmlərini hər üzv görür;
/// adlı sıralama qarşılıqlıdır — yalnız özü razılıq vermiş şagird ([Classroom.showMe]) orada
/// görünür və yalnız o başqalarını görür. Lövhədə yalnız açıq xülasə var, şifrəli nüsxə yox.
///
/// Ev tapşırığı ([Classroom.assign]): müəllim sinfə dərs + səviyyə (+ son tarix) verir, üzvlər görür.
/// Kimin bitirdiyini server bilmir — müəllimin app-ı şagirdin şifrəli nüsxəsindən hesablayır
/// ([ClassStudent.levelsDone]), şagird öz irəliləyişindən.
///
/// Uçdan-uca şifrə: müəllimə görünən nüsxəni ([teacherView]) şagirdin app-ı müəllimin açıq
/// açarı ilə şifrələyir ([sealFor]); server onu oxuya bilmir, müəllimin app-ı açır ([openSealed]).
library;

import 'dart:convert';

import '../activity.dart';
import '../app_state.dart' show Mistake;
import 'account_api.dart';
import 'vault.dart';

typedef RpcCall = Future<Map<String, Object?>> Function(
  String fn, [
  Map<String, Object?>? args,
]);

int _i(Object? v) => v is int ? v : 0;
String _s(Object? v) => v is String ? v : '';
DateTime? _t(Object? v) => v is String ? DateTime.tryParse(v)?.toLocal() : null;
Map<String, Object?> _m(Object? v) =>
    v is Map ? v.cast<String, Object?>() : const {};
List<Map<String, Object?>> _l(Object? v) => [
  if (v is List)
    for (final e in v)
      if (e is Map) e.cast<String, Object?>(),
];
Map<int, int> _ints(Object? v) => {
  for (final e in _m(v).entries)
    if (int.tryParse(e.key) case final k? when e.value is int)
      k: e.value as int,
};

/// Müəllimə gedən nüsxə (şifrələnmədən əvvəl): irəliləyişin yalnız müəllimə lazım olan hissəsi.
Map<String, Object?> teacherView(Map<String, Object?> progress) => {
  'v': 1,
  'lessonLevels': _m(progress['lessonLevels']),
  'lessonScores': _m(progress['lessonScores']),
  'reviewDone': _m(progress['reviewDone']),
  // Səhvin vaxtı (`t`) müəllimə getmir — razılıq ekranında yoxdur.
  'mistakes': [
    if (progress['mistakes'] is List)
      for (final m in progress['mistakes'] as List)
        if (m is Map) {'l': m['l'], 'e': m['e'], 'w': m['w']},
  ],
  'days': {
    for (final e in sumByDay(parseActivity(progress['activity'])).entries)
      e.key: e.value.toJson(),
  },
};

/// Ev tapşırığı: [lesson] dərsini [level]-ci səviyyəyə qədər bitir, istəsə [due] gününə qədər.
class ClassAssignment {
  final int lesson, level;

  /// Son gün (yerli tarix, saatsız); null = tarixsiz.
  final DateTime? due;
  const ClassAssignment(this.lesson, this.level, {this.due});

  factory ClassAssignment.fromJson(Map<String, Object?> j) => ClassAssignment(
    _i(j['lesson']),
    _i(j['level']).clamp(1, 5),
    due: j['due'] is String ? DateTime.tryParse(j['due'] as String) : null,
  );

  /// [levelsDone] — dərsdə bitirilmiş səviyyə sayı.
  bool doneBy(int Function(int n) levelsDone) => levelsDone(lesson) >= level;

  /// Son gün keçib (bu gün hələ keçməyib).
  bool overdue(DateTime now) =>
      due != null && DateTime(now.year, now.month, now.day).isAfter(due!);
}

List<ClassAssignment> _assignments(Object? v) => [
  for (final a in _l(v))
    if (_i(a['lesson']) > 0) ClassAssignment.fromJson(a),
];

/// Müəllimin gördüyü şagird: açıq xülasə + şifrəsi açılmış nüsxə.
class ClassStudent {
  final String username;
  final int lessonsDone, crowns, xp, streak;
  final String? lastStudyDay; // 'yyyy-mm-dd'
  final DateTime? joinedAt, updatedAt;

  /// Nüsxə açılmadı (zədə / başqa açar) — yalnız açıq xülasə görünür.
  final bool unreadable;

  /// Şagird sinif lövhəsində adını göstərməyə razıdır.
  final bool showName;

  final Map<String, DayActivity> days;
  final Map<int, int> lessonLevels, lessonScores;

  /// Hazırda düzəldilməmiş səhvlər.
  final List<Mistake> mistakes;

  /// Təkrar hissəsi → son tamamlanma günü.
  final Map<String, String> reviewDone;

  const ClassStudent({
    required this.username,
    this.lessonsDone = 0,
    this.crowns = 0,
    this.xp = 0,
    this.streak = 0,
    this.lastStudyDay,
    this.joinedAt,
    this.updatedAt,
    this.unreadable = false,
    this.showName = false,
    this.days = const {},
    this.lessonLevels = const {},
    this.lessonScores = const {},
    this.mistakes = const [],
    this.reviewDone = const {},
  });

  /// [view] — açılmış nüsxə ([teacherView] formatı); null = açılmadı.
  factory ClassStudent.fromJson(
    Map<String, Object?> j,
    Map<String, Object?>? view,
  ) {
    final v = view ?? const <String, Object?>{};
    return ClassStudent(
      username: _s(j['username']),
      lessonsDone: _i(j['lessons_done']),
      crowns: _i(j['crowns']),
      xp: _i(j['xp']),
      streak: _i(j['streak']),
      lastStudyDay: j['last_study_day'] as String?,
      joinedAt: _t(j['joined_at']),
      updatedAt: _t(j['payload_at']),
      unreadable: view == null,
      showName: j['show_name'] == true,
      days: parseDays(v['days']),
      lessonLevels: _ints(v['lessonLevels']),
      lessonScores: _ints(v['lessonScores']),
      mistakes: [
        for (final m in _l(v['mistakes']))
          if (m['l'] is int && m['e'] is String)
            Mistake(m['l'] as int, m['e'] as String, [
              if (m['w'] is List)
                for (final w in m['w'] as List)
                  if (w is String) w,
            ]),
      ],
      reviewDone: {
        for (final e in _m(v['reviewDone']).entries)
          if (e.value is String) e.key: e.value as String,
      },
    );
  }

  /// Səhvi olan dərslər (artan sıra ilə).
  List<int> get lessonsWithMistakes =>
      ({for (final m in mistakes) m.lesson}.toList()..sort());

  List<Mistake> mistakesFor(int lesson) => [
    for (final m in mistakes)
      if (m.lesson == lesson) m,
  ];

  List<String> mistakeWords(int lesson) =>
      {for (final m in mistakesFor(lesson)) ...m.words}.toList();

  /// Dərsdə bitirilmiş səviyyə sayı (`AppState.levelsDone` kimi).
  int levelsDone(int n) =>
      lessonLevels[n] ?? (lessonScores.containsKey(n) ? 1 : 0);
}

class TeacherClass {
  final String id, name, code;
  final DateTime? createdAt;
  final List<ClassStudent> students;

  /// Sinif lövhəsi şagirdlərə açıqdır.
  final bool board;

  /// Ev tapşırıqları (son tarixi yaxın olan əvvəl, tarixsizlər sonda).
  final List<ClassAssignment> assignments;
  const TeacherClass({
    required this.id,
    required this.name,
    required this.code,
    this.createdAt,
    this.students = const [],
    this.board = false,
    this.assignments = const [],
  });
}

/// Kodla tapılan sinif (razılıq ekranı).
class ClassPreview {
  final String id, name;
  final String? teacher;

  /// Müəllimin açıq açarı — nüsxə bununla şifrələnir.
  final String? teacherKey;

  /// Sinif özümünküdür / artıq qoşulmuşam.
  final bool self, joined;
  const ClassPreview(
    this.id,
    this.name,
    this.teacher, {
    this.teacherKey,
    this.self = false,
    this.joined = false,
  });

  factory ClassPreview.fromJson(Map<String, Object?> j) => ClassPreview(
    _s(j['id']),
    _s(j['name']),
    j['teacher'] as String?,
    teacherKey: j['teacher_key'] as String?,
    self: j['self'] == true,
    joined: j['joined'] == true,
  );
}

/// Şagirdin qoşulduğu sinif.
class JoinedClass {
  final String id, name;
  final String? teacher, teacherKey;
  final DateTime? joinedAt;

  /// Müəllim sinif lövhəsini açıb.
  final bool board;

  /// Adımı lövhədə göstərirəm (və başqalarını görürəm).
  final bool showName;

  /// Müəllimin verdiyi ev tapşırıqları.
  final List<ClassAssignment> assignments;
  const JoinedClass(
    this.id,
    this.name,
    this.teacher, {
    this.teacherKey,
    this.joinedAt,
    this.board = false,
    this.showName = false,
    this.assignments = const [],
  });

  factory JoinedClass.fromJson(Map<String, Object?> j) => JoinedClass(
    _s(j['id']),
    _s(j['name']),
    j['teacher'] as String?,
    teacherKey: j['teacher_key'] as String?,
    joinedAt: _t(j['joined_at']),
    board: j['board'] == true,
    showName: j['show_name'] == true,
    assignments: _assignments(j['assignments']),
  );
}

/// Lövhədəki adlı sətir.
class BoardEntry {
  final String username;
  final int lessonsDone, xp, streak;

  /// Bu gün oxuyub.
  final bool today;

  /// Bu sətir mənəm.
  final bool me;
  const BoardEntry(
    this.username, {
    this.lessonsDone = 0,
    this.xp = 0,
    this.streak = 0,
    this.today = false,
    this.me = false,
  });

  factory BoardEntry.fromJson(Map<String, Object?> j) => BoardEntry(
    _s(j['username']),
    lessonsDone: _i(j['lessons_done']),
    xp: _i(j['xp']),
    streak: _i(j['streak']),
    today: j['today'] == true,
    me: j['me'] == true,
  );
}

/// Sinif lövhəsi: ümumi (adsız) rəqəmlər + adlı sıralama (yalnız razılıq verənlər, XP-yə görə).
class ClassBoard {
  final String name;
  final String? teacher;
  final bool board, isTeacher;

  /// Mən adımı göstərirəm — adlı sıralamanı yalnız onda görürəm.
  final bool showName;

  /// Şagird sayı, bu gün / son 7 gündə oxuyanlar, adını göstərənlər.
  final int total, today, week, shown, xp;
  final double avgLessons;
  final List<BoardEntry> students;

  /// Razılıq verib, amma sıralamaya hələ baxmayıb — siyahı yalnız [Classroom.board] `names: true`
  /// ilə gəlir. Baxmayıbsa paylaşmanı dərhal bağlaya bilər.
  final bool namesHidden;

  /// Sıralamaya baxıb: paylaşmanı bu vaxta qədər bağlaya bilmir (baxışdan 1 gün sonra).
  final DateTime? lockedUntil;
  const ClassBoard({
    required this.name,
    this.teacher,
    this.board = false,
    this.isTeacher = false,
    this.showName = false,
    this.total = 0,
    this.today = 0,
    this.week = 0,
    this.shown = 0,
    this.xp = 0,
    this.avgLessons = 0,
    this.students = const [],
    this.namesHidden = false,
    this.lockedUntil,
  });

  /// Adlı sıralamanı görə bilərəm (razılıq vermişəm).
  bool get seesNames => isTeacher || showName;

  factory ClassBoard.fromJson(Map<String, Object?> j) => ClassBoard(
    name: _s(j['name']),
    teacher: j['teacher'] as String?,
    board: j['board'] == true,
    isTeacher: j['is_teacher'] == true,
    showName: j['show_name'] == true,
    total: _i(j['total']),
    today: _i(j['today']),
    week: _i(j['week']),
    shown: _i(j['shown']),
    xp: _i(j['xp']),
    avgLessons: switch (j['avg_lessons']) {
      final num n => n.toDouble(),
      final String s => double.tryParse(s) ?? 0,
      _ => 0,
    },
    students: [for (final e in _l(j['students'])) BoardEntry.fromJson(e)],
    namesHidden: j['names_hidden'] == true,
    lockedUntil: _t(j['locked_until']),
  );
}

class Classroom {
  /// [keys] — bu telefondakı hesab açarları (müəllim nüsxələri açmaq üçün); null = kilidli.
  const Classroom(this._rpc, this._keys);
  final RpcCall _rpc;
  final AccountKeys? Function() _keys;

  AccountKeys get _mine =>
      _keys() ?? (throw const AccountException(AccountException.locked));

  Future<ClassStudent> _student(Map<String, Object?> j, AccountKeys k) async {
    Map<String, Object?>? view;
    if (j['payload'] case final String p) {
      try {
        view = _m(await openSealed(k, p));
      } on VaultException {
        view = null;
      }
    }
    return ClassStudent.fromJson(j, view);
  }

  Future<TeacherClass> _class(Map<String, Object?> j, AccountKeys k) async =>
      TeacherClass(
        id: _s(j['id']),
        name: _s(j['name']),
        code: _s(j['code']),
        createdAt: _t(j['created_at']),
        students: [for (final s in _l(j['students'])) await _student(s, k)],
        board: j['board'] == true,
        assignments: _assignments(j['assignments']),
      );

  Future<TeacherClass> _one(Map<String, Object?> r) async => r['class'] is Map
      ? _class(_m(r['class']), _mine)
      : throw const AccountException(AccountException.server);

  // ---------------------------------------------------------------- müəllim

  Future<List<TeacherClass>> teacherClasses() async {
    final k = _mine;
    return [
      for (final c in _l((await _rpc('lisany_teacher_classes'))['classes']))
        await _class(c, k),
    ];
  }

  Future<TeacherClass> create(String name) async =>
      _one(await _rpc('lisany_class_create', {'p_name': name}));

  Future<TeacherClass> rename(String id, String name) async =>
      _one(await _rpc('lisany_class_rename', {'p_class': id, 'p_name': name}));

  /// Köhnə kod dərhal işləməz olur; qoşulmuş şagirdlər qalır.
  Future<TeacherClass> newCode(String id) async =>
      _one(await _rpc('lisany_class_new_code', {'p_class': id}));

  Future<void> delete(String id) =>
      _rpc('lisany_class_delete', {'p_class': id});

  Future<ClassStudent> student(String classId, String username) async {
    final k = _mine;
    return _student(
      await _rpc('lisany_teacher_student', {
        'p_class': classId,
        'p_username': username,
      }),
      k,
    );
  }

  Future<void> remove(String classId, String username) =>
      _rpc('lisany_class_remove', {'p_class': classId, 'p_username': username});

  /// Sinif lövhəsini şagirdlərə aç/bağla.
  Future<TeacherClass> setBoard(String id, bool on) async =>
      _one(await _rpc('lisany_class_set_board', {'p_class': id, 'p_on': on}));

  /// Ev tapşırığı ver (eyni dərs artıq verilibsə səviyyə/tarix yenilənir).
  Future<TeacherClass> assign(
    String id,
    int lesson,
    int level, {
    DateTime? due,
  }) async => _one(
    await _rpc('lisany_class_assign', {
      'p_class': id,
      'p_lesson': lesson,
      'p_level': level,
      'p_due': due == null ? null : dayKey(due),
    }),
  );

  Future<TeacherClass> unassign(String id, int lesson) async => _one(
    await _rpc('lisany_class_unassign', {'p_class': id, 'p_lesson': lesson}),
  );

  // ---------------------------------------------------------------- lövhə

  /// Müəllim həmişə görür; şagird — lövhə açıqdırsa (yoxsa `board_off`).
  /// [names] — şagird sıralamaya ilk dəfə baxır: baxış qeyd olunur və paylaşma 1 gün bağlanmır.
  Future<ClassBoard> board(String classId, {bool names = false}) async =>
      ClassBoard.fromJson(
        await _rpc('lisany_class_board', {
          'p_class': classId,
          if (names) 'p_names': true,
        }),
      );

  // ---------------------------------------------------------------- şagird

  Future<ClassPreview> preview(String code) async => ClassPreview.fromJson(
    await _rpc('lisany_class_preview', {'p_code': code}),
  );

  /// Razılıq: şagird özü qoşulur, ilk nüsxəni müəllimin açarı ilə şifrələyib göndərir.
  Future<void> join(
    String code,
    String teacherKey,
    Map<String, Object?> progress,
  ) async => _rpc('lisany_class_join', {
    'p_code': code,
    'p_payload': await sealFor(teacherKey, teacherView(progress)),
  });

  Future<List<JoinedClass>> myClasses() async => [
    for (final c in _l((await _rpc('lisany_my_classes'))['classes']))
      JoinedClass.fromJson(c),
  ];

  /// Müəllimə gedən nüsxəni yeniləyir.
  Future<void> push(JoinedClass c, Map<String, Object?> view) async {
    final key = c.teacherKey;
    if (key == null) return;
    await _rpc('lisany_class_push', {
      'p_class': c.id,
      'p_payload': await sealFor(key, view),
    });
  }

  /// Razılıq: adımı və rəqəmlərimi sinif yoldaşlarına göstər (və onlarınkını gör).
  /// Bağlamaq sıralamaya baxışdan 1 gün keçməyincə `share_locked` verir.
  Future<void> showMe(String classId, bool on) =>
      _rpc('lisany_class_show_me', {'p_class': classId, 'p_on': on});

  /// Razılığı geri götür.
  Future<void> leave(String classId) =>
      _rpc('lisany_class_leave', {'p_class': classId});
}

/// Nüsxə dəyişibmi (təkrar göndərməmək üçün) — sabit açar.
String viewKey(Map<String, Object?> view) => jsonEncode(view);

/// Müəllim modu xətaları (ümumi hesab xətalarının üstündən).
String classroomErrorText(Object e, String Function(Object) fallback) {
  if (e is AccountException) {
    switch (e.code) {
      case 'not_found':
        return 'Bu kodla sinif tapılmadı. Kodu müəllimdən yenidən soruş.';
      case 'need_username':
        return 'Əvvəl Hesab ekranında özünə ad seç — sinifdə səni adınla tanıyacaqlar.';
      case 'bad_name':
        return 'Sinfin adını yaz (ən çox 40 simvol).';
      case 'limit':
        return 'Sinif sayı həddə çatıb.';
      case 'self':
        return 'Bu sənin öz sinfindir.';
      case 'bad_due':
        return 'Son tarix bu gündən sonra, bir il ərzində olmalıdır.';
      case 'bad_lesson':
      case 'bad_level':
        return 'Dərsi və səviyyəni yenidən seç.';
      case 'board_off':
        return 'Müəllim sinif lövhəsini hələ açmayıb.';
      case 'share_locked':
        return 'Sıralamaya baxmısan — paylaşmanı baxışdan 1 gün sonra bağlaya bilərsən.';
      case 'no_keys':
      case 'teacher_no_key':
        return 'Şifrələmə açarı hələ qurulmayıb. Müəllim app-ı yeniləyib hesabına bir dəfə daxil olmalıdır.';
    }
  }
  return fallback(e);
}
