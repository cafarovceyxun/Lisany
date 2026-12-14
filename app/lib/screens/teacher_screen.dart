import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/account/account_api.dart';
import '../data/account/account_service.dart';
import '../data/account/classroom.dart';
import '../data/activity.dart';
import '../data/app_state.dart' show Mistake, appState;
import '../data/course.dart' show Lesson, course, lessonByN;
import '../data/demo_data.dart';
import '../data/exercises.dart';
import '../data/review_bank.dart';
import '../theme.dart';
import '../widgets/activity_chart.dart';
import '../widgets/class_demo.dart';
import '../widgets/common.dart';
import '../widgets/homework.dart';
import '../widgets/level_sheet.dart' show levelName, levelOrdinal;
import '../widgets/mistake_words.dart';
import 'account_screen.dart' show promptUnlock;
import 'class_board_screen.dart';

/// Müəllim modu: siniflər → şagirdlər → şagirdin təfərrüatı.
///
/// Müəllim yalnız kodla özü qoşulan (razılıq verən) şagirdləri görür; şagird ayrılanda
/// siyahıdan çıxır. Məlumat şagirdin son sinxronundandır.
class TeacherScreen extends StatefulWidget {
  const TeacherScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const TeacherScreen()));

  @override
  State<TeacherScreen> createState() => _TeacherScreenState();
}

String _err(Object e) => classroomErrorText(e, accountErrorText);

Classroom get _room => accountService.classroom;

class _TeacherScreenState extends State<TeacherScreen> {
  List<TeacherClass>? _classes;
  Object? _error;

  @override
  void initState() {
    super.initState();
    // Ekranı açmaq hələ müəllim olmaq deyil (şagird maraqdan da açar) — «Müəllim baxışı»
    // açarı yalnız sinfi olana / sinif yaradana görünür.
    _reload();
  }

  Future<void> _reload() async {
    try {
      final c = await _room.teacherClasses();
      if (c.isNotEmpty) appState.markTeacher();
      if (mounted) {
        setState(() {
          _classes = c;
          _error = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _create() async {
    final name = await _askName(context, 'Yeni sinif', '', 'Yarat');
    if (name == null || !mounted) return;
    try {
      final c = await _room.create(name);
      appState.markTeacher();
      await _reload();
      if (mounted) await _ClassScreen.open(context, c);
      await _reload();
    } catch (e) {
      if (mounted) _snack(context, _err(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _classes;
    return Scaffold(
      appBar: AppBar(
        title: Text('Müəllim modu', style: ui(18, weight: FontWeight.w700)),
        actions: [
          IconButton(
            key: const Key('teacher-demo'),
            tooltip: 'Necə işləyir (demo)',
            onPressed: () => showClassDemo(context),
            icon: const Icon(Icons.play_circle_outline_rounded),
          ),
        ],
      ),
      floatingActionButton: c == null
          ? null
          : FloatingActionButton.extended(
              onPressed: _create,
              backgroundColor: C.accent,
              foregroundColor: C.onAccent,
              icon: const Icon(Icons.add_rounded),
              label: Text(
                'Yeni sinif',
                style: ui(15, weight: FontWeight.w700, color: C.onAccent),
              ),
            ),
      body: c == null
          ? _LoadState(error: _error, retry: _reload)
          : RefreshIndicator(
              onRefresh: _reload,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                children: [
                  if (c.isEmpty) ...[
                    const ClassDemo(),
                    const SizedBox(height: 12),
                    const _HowItWorks(),
                  ],
                  for (final cls in c)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _ClassCard(
                        cls,
                        onTap: () async {
                          await _ClassScreen.open(context, cls);
                          await _reload();
                        },
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}

class _HowItWorks extends StatelessWidget {
  const _HowItWorks();

  @override
  Widget build(BuildContext context) {
    Widget step(int n, String t) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: C.accent.withValues(alpha: 0.15),
            child: Text(
              '$n',
              style: ui(12, color: C.accent, weight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(t, style: ui(14, height: 1.4))),
        ],
      ),
    );
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Necə işləyir', style: ui(16, weight: FontWeight.w700)),
          const SizedBox(height: 14),
          step(1, 'Sinif yarat — app 8 simvolluq sinif kodu verəcək.'),
          step(
            2,
            'Kodu şagirdlərə ver. Şagird Hesab → «Sinfə qoşul»-da kodu yazır.',
          ),
          step(
            3,
            'Şagird nəyi görəcəyini oxuyub razılıq verəndən sonra siyahında görünür: '
            'gündəlik tapşırıqlar, təkrarlar, səhvlər, irəliləyiş.',
          ),
          Text(
            'Şagird istədiyi vaxt sinifdən ayrıla bilər — onda onun məlumatını görməyəcəksən.',
            style: ui(12, color: C.muted, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _ClassCard extends StatelessWidget {
  final TeacherClass cls;
  final VoidCallback onTap;
  const _ClassCard(this.cls, {required this.onTap});

  @override
  Widget build(BuildContext context) {
    final today = dayKey(DateTime.now());
    final active = cls.students
        .where((s) => (s.days[today]?.tasks ?? 0) > 0)
        .length;
    return Panel(
      onTap: onTap,
      child: Row(
        children: [
          const Icon(Icons.groups_rounded, color: C.accent, size: 26),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(cls.name, style: ui(16, weight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(
                  cls.students.isEmpty
                      ? 'Hələ şagird yoxdur · kod ${cls.code}'
                      : '${cls.students.length} şagird · bu gün $active nəfər oxuyub',
                  style: ui(12, color: C.muted),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: C.faint),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- sinif

enum _Sort { activity, name, mistakes }

class _ClassScreen extends StatefulWidget {
  final TeacherClass cls;
  const _ClassScreen(this.cls);

  static Future<void> open(BuildContext context, TeacherClass c) =>
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => _ClassScreen(c)));

  @override
  State<_ClassScreen> createState() => _ClassScreenState();
}

class _ClassScreenState extends State<_ClassScreen> {
  late TeacherClass _c = widget.cls;
  _Sort _sort = _Sort.activity;

  Future<void> _reload() async {
    try {
      final all = await _room.teacherClasses();
      final c = all.where((x) => x.id == _c.id).firstOrNull;
      if (!mounted) return;
      if (c == null) {
        Navigator.pop(context);
      } else {
        setState(() => _c = c);
      }
    } catch (e) {
      if (mounted) _snack(context, _err(e));
    }
  }

  Future<void> _menu(String v) async {
    try {
      switch (v) {
        case 'rename':
          final n = await _askName(context, 'Sinfin adı', _c.name, 'Saxla');
          if (n != null) {
            final c = await _room.rename(_c.id, n);
            if (mounted) setState(() => _c = c);
          }
        case 'code':
          final ok = await _confirm(
            context,
            'Yeni kod yaradılsın?',
            'Köhnə kod dərhal işləməyəcək. Artıq qoşulmuş şagirdlər sinifdə qalır.',
            'Yeni kod',
          );
          if (ok) {
            final c = await _room.newCode(_c.id);
            if (mounted) setState(() => _c = c);
          }
        case 'delete':
          final ok = await _confirm(
            context,
            'Sinif silinsin?',
            'Şagirdlərin hesabı və irəliləyişi qalır, sadəcə bu sinifdən çıxırlar.',
            'Sil',
            danger: true,
          );
          if (ok) {
            await _room.delete(_c.id);
            if (mounted) Navigator.pop(context);
          }
      }
    } catch (e) {
      if (mounted) _snack(context, _err(e));
    }
  }

  bool _boardBusy = false;

  Future<void> _setBoard(bool on) async {
    setState(() => _boardBusy = true);
    try {
      final c = await _room.setBoard(_c.id, on);
      if (mounted) setState(() => _c = c);
    } catch (e) {
      if (mounted) _snack(context, _err(e));
    } finally {
      if (mounted) setState(() => _boardBusy = false);
    }
  }

  /// Təklif olunan dərs: şagirdlərin ortancının növbəti dərsi.
  int get _suggestLesson {
    final done = [for (final s in _c.students) s.lessonsDone]..sort();
    final n = done.isEmpty ? 1 : done[done.length ~/ 2] + 1;
    return lessonByN(n) == null ? 1 : n;
  }

  Future<void> _editHomework(ClassAssignment? old) async {
    final r = await showDialog<ClassAssignment>(
      context: context,
      builder: (_) => _HomeworkDialog(
        old: old,
        suggest: _suggestLesson,
        given: {for (final a in _c.assignments) a.lesson},
      ),
    );
    if (r == null || !mounted) return;
    try {
      final c = await _room.assign(_c.id, r.lesson, r.level, due: r.due);
      if (mounted) setState(() => _c = c);
    } on AccountException catch (e) {
      if (!mounted) return;
      _snack(
        context,
        e.code == 'limit'
            ? 'Bir sinifdə ən çox 30 ev tapşırığı ola bilər — köhnələrini sil.'
            : _err(e),
      );
    } catch (e) {
      if (mounted) _snack(context, _err(e));
    }
  }

  Future<void> _openHomework(ClassAssignment a) async {
    final act = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: C.surface,
      isScrollControlled: true,
      builder: (_) => _HomeworkSheet(cls: _c, a: a),
    );
    if (!mounted || act == null) return;
    if (act == 'edit') return _editHomework(a);
    final l = lessonByN(a.lesson);
    final ok = await _confirm(
      context,
      'Ev tapşırığı silinsin?',
      '${l?.label ?? 'Dərs ${a.lesson}'} şagirdlərin siyahısından çıxacaq. '
          'Onların irəliləyişi dəyişmir.',
      'Sil',
      danger: true,
    );
    if (!ok) return;
    try {
      final c = await _room.unassign(_c.id, a.lesson);
      if (mounted) setState(() => _c = c);
    } catch (e) {
      if (mounted) _snack(context, _err(e));
    }
  }

  List<ClassStudent> get _sorted {
    final today = DateTime.now();
    final l = [..._c.students];
    int byName(ClassStudent a, ClassStudent b) =>
        a.username.compareTo(b.username);
    switch (_sort) {
      case _Sort.name:
        l.sort(byName);
      case _Sort.mistakes:
        l.sort((a, b) {
          final c = b.mistakes.length.compareTo(a.mistakes.length);
          return c != 0 ? c : byName(a, b);
        });
      case _Sort.activity:
        // Ən az oxuyan yuxarıda — müəllim kimə diqqət etməli olduğunu dərhal görsün.
        l.sort((a, b) {
          final c = totalOf(
            a.days,
            today,
            7,
          ).tasks.compareTo(totalOf(b.days, today, 7).tasks);
          return c != 0 ? c : byName(a, b);
        });
    }
    return l;
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = dayKey(now);
    final studs = _c.students;
    final activeToday = studs
        .where((s) => (s.days[today]?.tasks ?? 0) > 0)
        .length;
    final week = studs.fold(
      DayActivity.zero,
      (s, x) => s + totalOf(x.days, now, 7),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(_c.name, style: ui(18, weight: FontWeight.w700)),
        actions: [
          PopupMenuButton<String>(
            onSelected: _menu,
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'rename',
                child: Text('Adını dəyiş', style: ui(14)),
              ),
              PopupMenuItem(
                value: 'code',
                child: Text('Yeni kod', style: ui(14)),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Text('Sinfi sil', style: ui(14, color: C.danger)),
              ),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _reload,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Panel(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Sinif kodu', style: ui(12, color: C.muted)),
                        const SizedBox(height: 2),
                        SelectableText(
                          _c.code,
                          style: ui(
                            26,
                            weight: FontWeight.w800,
                            color: C.gold,
                          ).copyWith(letterSpacing: 2),
                        ),
                        Text(
                          'Şagird Hesab → «Sinfə qoşul»-da yazır',
                          style: ui(12, color: C.muted),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Kopyala',
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: _c.code));
                      _snack(context, 'Kod kopyalandı.');
                    },
                    icon: const Icon(Icons.copy_rounded, color: C.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _BoardPanel(
              cls: _c,
              busy: _boardBusy,
              onChanged: _setBoard,
              onOpen: () => ClassBoardScreen.open(
                context,
                classId: _c.id,
                name: _c.name,
                teacher: true,
              ),
            ),
            const SizedBox(height: 24),
            _HomeworkSection(
              cls: _c,
              onAdd: () => _editHomework(null),
              onOpen: _openHomework,
            ),
            if (studs.isNotEmpty) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _Num(
                      '$activeToday/${studs.length}',
                      'bu gün oxuyub',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: _Num('${week.tasks}', 'tapşırıq · 7 gün')),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _Num(
                      week.accuracy == null ? '—' : '${week.accuracy}%',
                      'düzgün · 7 gün',
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 24),
            Row(
              children: [
                const Expanded(child: SectionLabel('Şagirdlər')),
                PopupMenuButton<_Sort>(
                  initialValue: _sort,
                  onSelected: (s) => setState(() => _sort = s),
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: _Sort.activity,
                      child: Text('Az oxuyan yuxarıda', style: ui(14)),
                    ),
                    PopupMenuItem(
                      value: _Sort.mistakes,
                      child: Text('Çox səhvi olan yuxarıda', style: ui(14)),
                    ),
                    PopupMenuItem(
                      value: _Sort.name,
                      child: Text('Ada görə', style: ui(14)),
                    ),
                  ],
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        Text('Sırala', style: ui(13, color: C.muted)),
                        const Icon(
                          Icons.sort_rounded,
                          color: C.muted,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (studs.isEmpty)
              Text(
                'Hələ heç kim qoşulmayıb. Kodu şagirdlərə ver — onlar razılıq verib qoşulanda burada görünəcəklər.',
                style: ui(14, color: C.muted, height: 1.4),
              ),
            for (final s in _sorted)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _StudentRow(
                  s,
                  onTap: () async {
                    await _StudentScreen.open(context, _c, s.username);
                    await _reload();
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Sinif lövhəsi: müəllim şagirdlərə sinfin statistikasını açır.
class _BoardPanel extends StatelessWidget {
  final TeacherClass cls;
  final bool busy;
  final ValueChanged<bool> onChanged;
  final VoidCallback onOpen;
  const _BoardPanel({
    required this.cls,
    required this.busy,
    required this.onChanged,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final shown = cls.students.where((s) => s.showName).length;
    return Panel(
      padding: const EdgeInsets.fromLTRB(16, 12, 10, 8),
      borderColor: cls.board ? P.blue.withValues(alpha: 0.5) : C.border,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.leaderboard_rounded, color: P.blue, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sinif lövhəsi',
                      style: ui(15, weight: FontWeight.w600),
                    ),
                    Text(
                      cls.board
                          ? 'Şagirdlər sinfin statistikasını görür'
                          : 'Şagirdlərə bağlıdır',
                      style: ui(12, color: C.muted),
                    ),
                  ],
                ),
              ),
              Switch(
                key: const Key('class-board-switch'),
                value: cls.board,
                activeThumbColor: P.blue,
                onChanged: busy ? null : onChanged,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Hamı sinfin ümumi rəqəmlərini görür. Adlı sıralamada yalnız razılıq verənlər var '
            '($shown/${cls.students.length}) — və onlar da bir-birini görür. '
            'Səhvlər və sözlər yalnız səndə qalır.',
            style: ui(12, color: C.muted, height: 1.4),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: onOpen,
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              icon: const Icon(
                Icons.visibility_rounded,
                size: 18,
                color: P.blue,
              ),
              label: Text(
                'Şagirdlər nə görür',
                style: ui(13, color: P.blue, weight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Şagirdlərdən neçəsi bitirib (nüsxəsi açılmayanlar naməlumdur).
({int done, int unknown}) _homeworkCount(TeacherClass c, ClassAssignment a) {
  var done = 0, unknown = 0;
  for (final s in c.students) {
    if (s.unreadable) {
      unknown++;
    } else if (a.doneBy(s.levelsDone)) {
      done++;
    }
  }
  return (done: done, unknown: unknown);
}

/// Sinif ekranında: verilmiş ev tapşırıqları və «Ver» düyməsi.
class _HomeworkSection extends StatelessWidget {
  final TeacherClass cls;
  final VoidCallback onAdd;
  final ValueChanged<ClassAssignment> onOpen;
  const _HomeworkSection({
    required this.cls,
    required this.onAdd,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final total = cls.students.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(child: SectionLabel('Ev tapşırıqları')),
            TextButton.icon(
              key: const Key('homework-add'),
              onPressed: onAdd,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.only(bottom: 10),
              ),
              icon: const Icon(Icons.add_rounded, size: 18, color: C.accent),
              label: Text(
                'Ev tapşırığı ver',
                style: ui(13, color: C.accent, weight: FontWeight.w700),
              ),
            ),
          ],
        ),
        if (cls.assignments.isEmpty)
          Text(
            'Dərs və səviyyə seç — şagirdlər onu ana səhifədə, yolun başında görəcək. '
            'Kimin bitirdiyini burada görəcəksən.',
            style: ui(13, color: C.muted, height: 1.4),
          ),
        for (final a in cls.assignments)
          if (lessonByN(a.lesson) case final l?)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Panel(
                onTap: () => onOpen(a),
                padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${l.label} · ${l.az}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: ui(14, weight: FontWeight.w600),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            assignmentLine(a, now),
                            style: ui(
                              12,
                              color: a.overdue(now) ? C.danger : C.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (total > 0) ...[
                      const SizedBox(width: 8),
                      Builder(
                        builder: (_) {
                          final n = _homeworkCount(cls, a);
                          return Text(
                            '${n.done}/$total',
                            key: Key('homework-count-${a.lesson}'),
                            style: ui(
                              14,
                              weight: FontWeight.w700,
                              color: n.done == total ? C.accent : C.gold,
                            ),
                          );
                        },
                      ),
                    ],
                    const Icon(Icons.chevron_right_rounded, color: C.faint),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}

/// Bir ev tapşırığı: kim bitirib, kim yox; dəyiş / sil.
class _HomeworkSheet extends StatelessWidget {
  final TeacherClass cls;
  final ClassAssignment a;
  const _HomeworkSheet({required this.cls, required this.a});

  @override
  Widget build(BuildContext context) {
    final l = lessonByN(a.lesson);
    final done = <ClassStudent>[], left = <ClassStudent>[];
    final unknown = <ClassStudent>[];
    for (final s in cls.students) {
      (s.unreadable
              ? unknown
              : a.doneBy(s.levelsDone)
              ? done
              : left)
          .add(s);
    }
    Widget group(String title, List<ClassStudent> l, Color color, bool prog) =>
        l.isEmpty
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$title (${l.length})',
                  style: ui(13, color: color, weight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (final s in l)
                      Chip(
                        backgroundColor: C.bg,
                        side: BorderSide(color: color.withValues(alpha: 0.4)),
                        label: Text(
                          prog && a.level > 1
                              ? '@${s.username} · ${s.levelsDone(a.lesson)}/${a.level}'
                              : '@${s.username}',
                          style: ui(12),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          );
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${l?.label ?? 'Dərs ${a.lesson}'} · ${l?.az ?? ''}',
                style: ui(17, weight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                assignmentLine(a, DateTime.now()),
                style: ui(13, color: C.muted),
              ),
              if (cls.students.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: Text(
                    'Sinifdə hələ şagird yoxdur.',
                    style: ui(13, color: C.muted),
                  ),
                ),
              group('Bitirib', done, C.accent, false),
              group('Hələ bitirməyib', left, C.gold, true),
              group('Məlumatı açılmadı', unknown, C.faint, false),
              const SizedBox(height: 16),
              Row(
                children: [
                  TextButton.icon(
                    onPressed: () => Navigator.pop(context, 'delete'),
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: C.danger,
                      size: 18,
                    ),
                    label: Text('Sil', style: ui(14, color: C.danger)),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    key: const Key('homework-edit'),
                    onPressed: () => Navigator.pop(context, 'edit'),
                    icon: const Icon(
                      Icons.edit_rounded,
                      color: C.accent,
                      size: 18,
                    ),
                    label: Text(
                      'Dəyiş',
                      style: ui(14, color: C.accent, weight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ev tapşırığı ver / dəyiş: kitab → dərs, səviyyə, son tarix.
class _HomeworkDialog extends StatefulWidget {
  final ClassAssignment? old;
  final int suggest;

  /// Artıq verilmiş dərslər (yenisini verəndə xəbərdarlıq üçün).
  final Set<int> given;
  const _HomeworkDialog({
    required this.old,
    required this.suggest,
    required this.given,
  });

  @override
  State<_HomeworkDialog> createState() => _HomeworkDialogState();
}

/// Son tarix seçimi: gün sayı (null = tarixsiz).
const _dueChoices = <(String, int?)>[
  ('Tarixsiz', null),
  ('Sabah', 1),
  ('3 gün', 3),
  ('1 həftə', 7),
  ('2 həftə', 14),
];

class _HomeworkDialogState extends State<_HomeworkDialog> {
  late int _lesson = widget.old?.lesson ?? widget.suggest;
  late int _level = widget.old?.level ?? 1;
  int? _days;

  @override
  void initState() {
    super.initState();
    _days = _initialDays(); // _keptDue-ni də qoyur — build-dən əvvəl
  }

  // Köhnə tarix seçimlərdən birinə düşmürsə onu saxla.
  DateTime? _keptDue;

  int? _initialDays() {
    final d = widget.old?.due;
    if (d == null) return null;
    final now = DateTime.now();
    final n = d.difference(DateTime(now.year, now.month, now.day)).inDays;
    if (_dueChoices.any((c) => c.$2 == n)) return n;
    _keptDue = d;
    return -1;
  }

  DateTime? get _due {
    if (_days == -1) return _keptDue;
    final d = _days;
    if (d == null) return null;
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + d);
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.old != null;
    final book = bookOf(_lesson);
    final inBook = [
      for (final l in course)
        if (bookOf(l.n) == book) l,
    ];
    final now = DateTime.now();
    Widget chip(String label, bool on, VoidCallback tap, {Key? key}) =>
        ChoiceChip(
          key: key,
          label: Text(label, style: ui(13, color: on ? C.onAccent : C.text)),
          selected: on,
          showCheckmark: false,
          selectedColor: C.accent,
          backgroundColor: C.bg,
          onSelected: (_) => setState(tap),
        );
    return AlertDialog(
      backgroundColor: C.surface,
      title: Text(
        editing ? 'Ev tapşırığını dəyiş' : 'Ev tapşırığı ver',
        style: ui(18, weight: FontWeight.w700),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!editing) ...[
              Text('Kitab', style: ui(12, color: C.muted)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                children: [
                  for (var b = 1; b <= bookFirstLesson.length; b++)
                    chip(
                      '$b',
                      b == book,
                      () => _lesson = bookFirstLesson[b - 1],
                      key: Key('homework-book-$b'),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text('Dərs', style: ui(12, color: C.muted)),
              DropdownButton<int>(
                key: const Key('homework-lesson'),
                value: _lesson,
                isExpanded: true,
                dropdownColor: C.surface,
                items: [
                  for (final l in inBook)
                    DropdownMenuItem(
                      value: l.n,
                      child: Text(
                        'Dərs ${lessonInBook(l.n)} · ${l.az}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: ui(14),
                      ),
                    ),
                ],
                onChanged: (v) => setState(() => _lesson = v ?? _lesson),
              ),
              if (widget.given.contains(_lesson))
                Text(
                  'Bu dərs artıq verilib — səviyyə və tarix yenilənəcək.',
                  style: ui(12, color: C.gold),
                ),
            ] else
              Text(
                lessonByN(_lesson)?.label ?? 'Dərs $_lesson',
                style: ui(15, weight: FontWeight.w600),
              ),
            const SizedBox(height: 14),
            Text('Hansı səviyyəyə qədər', style: ui(12, color: C.muted)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (var lv = 1; lv <= Lesson.levelCount; lv++)
                  chip(
                    '$lv',
                    lv == _level,
                    () => _level = lv,
                    key: Key('homework-level-$lv'),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              _level == 1
                  ? 'Dərsi bitirmək (${levelName(1)})'
                  : '${levelOrdinal(_level)} — ${levelName(_level)}',
              style: ui(12, color: C.muted),
            ),
            const SizedBox(height: 14),
            Text('Son tarix', style: ui(12, color: C.muted)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                if (_keptDue != null)
                  chip(dueText(_keptDue!, now), _days == -1, () => _days = -1),
                for (final (label, d) in _dueChoices)
                  chip(label, _days == d, () => _days = d),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Ləğv et', style: ui(14, color: C.muted)),
        ),
        TextButton(
          key: const Key('homework-save'),
          onPressed: () => Navigator.pop(
            context,
            ClassAssignment(_lesson, _level, due: _due),
          ),
          child: Text(
            editing ? 'Saxla' : 'Ver',
            style: ui(14, color: C.accent, weight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _Num extends StatelessWidget {
  final String value, label;
  const _Num(this.value, this.label);
  @override
  Widget build(BuildContext context) => Panel(
    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
    child: Column(
      children: [
        Text(value, style: ui(18, weight: FontWeight.w700)),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: ui(11, color: C.muted),
        ),
      ],
    ),
  );
}

/// "Bu gün", "Dünən", "5 gün əvvəl", "Hələ oxumayıb".
String lastSeenText(String? day, DateTime now) {
  final d = day == null ? null : DateTime.tryParse(day);
  if (d == null) return 'Hələ oxumayıb';
  final n = DateTime(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime(d.year, d.month, d.day)).inDays;
  return switch (n) {
    <= 0 => 'Bu gün oxuyub',
    1 => 'Dünən oxuyub',
    _ => '$n gün əvvəl oxuyub',
  };
}

class _StudentRow extends StatelessWidget {
  final ClassStudent s;
  final VoidCallback onTap;
  const _StudentRow(this.s, {required this.onTap});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = s.days[dayKey(now)] ?? DayActivity.zero;
    final week = totalOf(s.days, now, 7);
    final seen = lastSeenText(s.lastStudyDay, now);
    final idle =
        s.lastStudyDay == null ||
        now.difference(DateTime.parse(s.lastStudyDay!)).inDays >= 3;
    return Panel(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(16, 14, 10, 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        '@${s.username}',
                        overflow: TextOverflow.ellipsis,
                        style: ui(15, weight: FontWeight.w700),
                      ),
                    ),
                    if (s.streak > 0) ...[
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.local_fire_department_rounded,
                        color: C.gold,
                        size: 15,
                      ),
                      Text(
                        '${s.streak}',
                        style: ui(12, color: C.gold, weight: FontWeight.w700),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(seen, style: ui(12, color: idle ? C.danger : C.muted)),
                const SizedBox(height: 6),
                Text(
                  'Bu gün: ${today.tasks} · 7 gün: ${week.tasks} tapşırıq'
                  '${week.accuracy == null ? '' : ' · ${week.accuracy}%'}'
                  ' · ${week.reviews} təkrar',
                  style: ui(12, color: C.text),
                ),
              ],
            ),
          ),
          if (s.mistakes.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(left: 8),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: C.danger.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${s.mistakes.length} səhv',
                style: ui(11, color: C.danger, weight: FontWeight.w700),
              ),
            ),
          const Icon(Icons.chevron_right_rounded, color: C.faint),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- şagird

class _StudentScreen extends StatefulWidget {
  final TeacherClass cls;
  final String username;
  const _StudentScreen(this.cls, this.username);

  static Future<void> open(BuildContext context, TeacherClass c, String u) =>
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => _StudentScreen(c, u)));

  @override
  State<_StudentScreen> createState() => _StudentScreenState();
}

class _StudentScreenState extends State<_StudentScreen> {
  ClassStudent? _d;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    try {
      final d = await _room.student(widget.cls.id, widget.username);
      if (mounted) {
        setState(() {
          _d = d;
          _error = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _remove() async {
    final ok = await _confirm(
      context,
      '@${widget.username} sinifdən çıxarılsın?',
      'Onun irəliləyişini artıq görməyəcəksən. Yenidən qoşulmaq üçün kodu təkrar yazmalıdır.',
      'Çıxar',
      danger: true,
    );
    if (!ok) return;
    try {
      await _room.remove(widget.cls.id, widget.username);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) _snack(context, _err(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = _d;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '@${widget.username}',
          style: ui(18, weight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'Sinifdən çıxar',
            onPressed: _remove,
            icon: const Icon(Icons.person_remove_outlined, color: C.muted),
          ),
        ],
      ),
      body: d == null
          ? _LoadState(
              error: _error,
              retry: _reload,
              notFound:
                  'Şagird artıq bu sinifdə deyil (razılığını geri götürüb).',
            )
          : RefreshIndicator(onRefresh: _reload, child: _body(d)),
    );
  }

  Widget _body(ClassStudent d) {
    final now = DateTime.now();
    final s = d;
    final today = d.days[dayKey(now)] ?? DayActivity.zero;
    final week = totalOf(d.days, now, 7);
    final month = totalOf(d.days, now, 30);
    final activeDays = lastDays(
      now,
      30,
    ).where((k) => (d.days[k]?.tasks ?? 0) > 0).length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        Text(
          '${lastSeenText(s.lastStudyDay, now)} · ${widget.cls.name}',
          style: ui(13, color: C.muted),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _Num('${s.lessonsDone}', 'dərs')),
            const SizedBox(width: 8),
            Expanded(child: _Num('${s.crowns}', 'mənimsənilib')),
            const SizedBox(width: 8),
            Expanded(child: _Num('${s.streak}', 'gün ardıcıl')),
            const SizedBox(width: 8),
            Expanded(child: _Num('${s.xp}', 'XP')),
          ],
        ),
        const SizedBox(height: 24),
        const SectionLabel('Gündəlik tapşırıqlar · 14 gün'),
        Panel(
          padding: const EdgeInsets.fromLTRB(12, 18, 12, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ActivityBars(days: d.days, end: now, n: 14),
              const SizedBox(height: 10),
              const ActivityLegend(),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _Period('Bu gün', today),
        _Period('Son 7 gün', week),
        _Period('Son 30 gün', month, extra: '$activeDays gün aktiv'),
        const SizedBox(height: 24),
        SectionLabel('Səhvlər · ${d.mistakes.length} sual'),
        if (d.mistakes.isEmpty)
          Text('Düzəldilməmiş səhvi yoxdur.', style: ui(14, color: C.muted))
        else ...[
          Text(
            'Şagird «Səhvləri düzəlt»-də düzgün cavab verəndə səhv siyahıdan silinir.',
            style: ui(12, color: C.muted, height: 1.4),
          ),
          const SizedBox(height: 10),
          for (final l in d.lessonsWithMistakes) _LessonMistakes(l, d),
        ],
        const SizedBox(height: 24),
        const SectionLabel('Dərslər'),
        _LessonGrid(d),
      ],
    );
  }
}

class _Period extends StatelessWidget {
  final String title;
  final DayActivity a;
  final String? extra;
  const _Period(this.title, this.a, {this.extra});

  @override
  Widget build(BuildContext context) {
    Widget cell(String v, String l) => Expanded(
      child: Column(
        children: [
          Text(v, style: ui(16, weight: FontWeight.w700)),
          Text(
            l,
            textAlign: TextAlign.center,
            style: ui(10, color: C.muted),
          ),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Panel(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(title, style: ui(13, weight: FontWeight.w700)),
                const Spacer(),
                if (extra != null) Text(extra!, style: ui(12, color: C.muted)),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                cell('${a.answered}', 'dərs\ntəmrini'),
                cell('${a.reviewAnswered}', 'təkrar\nsualı'),
                cell(a.accuracy == null ? '—' : '${a.accuracy}%', 'düzgün'),
                cell('${a.reviews}', 'təkrar\nseansı'),
                cell('${a.fixed}', 'düzəldilən\nsəhv'),
                cell('${a.minutes}', 'dəqiqə'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Səhv edilən sualın oxunaqlı təsviri (müəllimin app-ındakı dərs məlumatından).
({String kind, String? ar, String? az, String? answer})? describeMistake(
  Mistake m,
) {
  final ex = questionById(m.lesson, m.exId, Random(0));
  if (ex == null) return null;
  final kind = switch (ex.kind) {
    ExKind.choice => 'Qrammatika',
    ExKind.ending => 'Sonluq',
    ExKind.listen => 'Dinləmə',
    ExKind.order => 'Cümlə qurma',
    ExKind.match || ExKind.word || ExKind.pick => 'Lüğət',
    ExKind.type => 'Yazma',
  };
  final answer = switch (ex.kind) {
    ExKind.order => ex.orderAnswer,
    ExKind.match => null,
    _ =>
      ex.answer >= 0 && ex.answer < ex.options.length
          ? ex.options[ex.answer]
          : null,
  };
  return (
    kind: kind,
    ar: ex.promptAr ?? ex.label,
    az: ex.promptAz,
    answer: answer,
  );
}

class _LessonMistakes extends StatelessWidget {
  final int lesson;
  final ClassStudent d;
  const _LessonMistakes(this.lesson, this.d);

  @override
  Widget build(BuildContext context) {
    final ms = d.mistakesFor(lesson);
    final words = d.mistakeWords(lesson);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Panel(
        borderColor: C.danger.withValues(alpha: 0.35),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(
                  lessonLabel(lesson),
                  style: ui(15, weight: FontWeight.w700),
                ),
                const SizedBox(width: 8),
                Text('${ms.length} sual', style: ui(13, color: C.muted)),
              ],
            ),
            if (words.isNotEmpty) ...[
              const SizedBox(height: 8),
              WordGlossList(words),
            ],
            for (final m in ms)
              if (describeMistake(m) case final q?)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        azUpper(q.kind),
                        style: ui(10, color: C.muted, weight: FontWeight.w700),
                      ),
                      if (q.ar != null && q.ar!.isNotEmpty)
                        Align(
                          alignment: Alignment.centerRight,
                          child: ArabicText(q.ar!, style: ar(18)),
                        ),
                      if (q.az != null && q.az!.isNotEmpty)
                        Text(q.az!, style: ui(13, color: C.muted)),
                      if (q.answer != null)
                        Row(
                          children: [
                            Text('Düzgün: ', style: ui(12, color: C.accent)),
                            Expanded(
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: ArabicText(
                                  q.answer!,
                                  style: ar(16, color: C.accent),
                                ),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _LessonGrid extends StatelessWidget {
  final ClassStudent d;
  const _LessonGrid(this.d);

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final l in lessons)
          Builder(
            builder: (_) {
              final lv =
                  d.lessonLevels[l.n] ??
                  (d.lessonScores.containsKey(l.n) ? 1 : 0);
              // Keçilməyib → boz; 1–4 səviyyə → getdikcə tündləşən yaşıl;
              // bütün səviyyələr (tac) → qızılı.
              final c = lv == 0
                  ? C.surface2
                  : lv >= Lesson.levelCount
                  ? C.gold
                  : C.accent.withValues(
                      alpha: 0.25 + 0.6 * (lv - 1) / (Lesson.levelCount - 2),
                    );
              return Tooltip(
                message:
                    '${lessonLabel(l.n)}: '
                    '${lv == 0 ? 'keçilməyib' : '$lv/${Lesson.levelCount} səviyyə'}'
                    '${d.lessonScores[l.n] == null ? '' : ' · ${d.lessonScores[l.n]}%'}',
                child: Container(
                  width: 34,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: c,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${lessonInBook(l.n)}',
                    style: ui(
                      12,
                      color: lv >= 3
                          ? C.onAccent
                          : (lv == 0 ? C.faint : C.text),
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------- ortaq

class _LoadState extends StatelessWidget {
  final Object? error;
  final Future<void> Function() retry;
  final String? notFound;
  const _LoadState({required this.error, required this.retry, this.notFound});

  @override
  Widget build(BuildContext context) {
    final e = error;
    if (e == null) {
      return const Center(child: CircularProgressIndicator(color: C.accent));
    }
    final text = notFound != null && e.toString().contains('not_found')
        ? notFound!
        : _err(e);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              textAlign: TextAlign.center,
              style: ui(14, color: C.muted, height: 1.4),
            ),
            const SizedBox(height: 12),
            if (e is AccountException && e.code == AccountException.locked)
              TextButton(
                onPressed: () async {
                  await promptUnlock(context);
                  await retry();
                },
                child: Text(
                  'Parolu yaz',
                  style: ui(14, color: C.gold, weight: FontWeight.w700),
                ),
              ),
            TextButton(
              onPressed: retry,
              child: Text(
                'Yenidən yoxla',
                style: ui(14, color: C.accent, weight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void _snack(BuildContext context, String t) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t)));

Future<bool> _confirm(
  BuildContext context,
  String title,
  String body,
  String action, {
  bool danger = false,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: C.surface,
        title: Text(title, style: ui(18, weight: FontWeight.w700)),
        content: Text(body, style: ui(14, color: C.muted, height: 1.4)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text('Ləğv et', style: ui(14, color: C.muted)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(
              action,
              style: ui(
                14,
                color: danger ? C.danger : C.accent,
                weight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    ) ??
    false;

Future<String?> _askName(
  BuildContext context,
  String title,
  String initial,
  String action,
) async {
  final ctl = TextEditingController(text: initial);
  final r = await showDialog<String>(
    context: context,
    builder: (c) => DisposeWith(
      [ctl],
      child: AlertDialog(
        backgroundColor: C.surface,
        title: Text(title, style: ui(18, weight: FontWeight.w700)),
        content: TextField(
          controller: ctl,
          autofocus: true,
          maxLength: 40,
          textCapitalization: TextCapitalization.sentences,
          style: ui(16),
          decoration: InputDecoration(
            hintText: 'məs. 7-A, Cümə qrupu',
            hintStyle: ui(15, color: C.faint),
          ),
          onSubmitted: (v) => Navigator.pop(c, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: Text('Ləğv et', style: ui(14, color: C.muted)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, ctl.text),
            child: Text(
              action,
              style: ui(14, color: C.accent, weight: FontWeight.w700),
            ),
          ),
        ],
      ),
    ),
  );
  final t = r?.trim();
  return t == null || t.isEmpty ? null : t;
}
