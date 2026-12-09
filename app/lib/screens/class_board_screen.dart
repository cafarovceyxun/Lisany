import 'package:material_ui/material_ui.dart';

import '../data/account/account_api.dart' show AccountException;
import '../data/account/account_service.dart';
import '../data/account/classroom.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Sinif lövhəsi: sinfin ümumi rəqəmləri + adlı sıralama.
///
/// Şagird: lövhəni müəllim açıbsa görür. Adlı sıralama qarşılıqlıdır — yalnız özü «məni göstər»
/// razılığını veribsə orada görünür və başqalarını görür (server bunu yoxlayır,
/// `20261209120000_lisany_class_board.sql`). Razılıq verən şagird siyahını «Sıralamaya bax» deyəndə
/// görür: o vaxta qədər (səhvən açıbsa) paylaşmanı dərhal bağlaya bilər, baxıbsa — 1 gün sonra.
/// Müəllim: şagirdlərin nə gördüyünü görür.
class ClassBoardScreen extends StatefulWidget {
  final String classId, name;

  /// Şagirdin indiki razılığı (lövhə bağlı olanda serverdən gəlmir).
  final bool showName;

  /// Müəllimin baxışı: razılıq açarı yoxdur.
  final bool teacher;
  const ClassBoardScreen({
    super.key,
    required this.classId,
    required this.name,
    this.showName = false,
    this.teacher = false,
  });

  static Future<void> open(
    BuildContext context, {
    required String classId,
    required String name,
    bool showName = false,
    bool teacher = false,
  }) => Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => ClassBoardScreen(
        classId: classId,
        name: name,
        showName: showName,
        teacher: teacher,
      ),
    ),
  );

  @override
  State<ClassBoardScreen> createState() => _ClassBoardScreenState();
}

/// Razılıq mətni — ekranda və qoşulma razılığında eyni.
const classmatesSee =
    'Adın, keçdiyin dərs, XP, ardıcıl günlər və bu gün oxuyub-oxumadığın';
const classmatesNote =
    'Razı olmasan, sən də sinif yoldaşlarının adını görmürsən — yalnız sinfin ümumi rəqəmlərini. '
    'Səhvlərin və sözlərin yalnız müəllimdə qalır.';
const classmatesRevoke =
    'Fikrini dəyişsən: sıralamaya baxmamısansa dərhal bağlaya bilərsən, baxmısansa — 1 gün sonra.';

/// Kilidin bitmə vaxtı: «bu gün 18:40» / «sabah 09:05».
String unlockText(DateTime until, {DateTime? now}) {
  final n = now ?? DateTime.now();
  final day = DateTime(
    until.year,
    until.month,
    until.day,
  ).difference(DateTime(n.year, n.month, n.day)).inDays;
  final hm =
      '${until.hour.toString().padLeft(2, '0')}:${until.minute.toString().padLeft(2, '0')}';
  return switch (day) {
    0 => 'bu gün $hm',
    1 => 'sabah $hm',
    _ => '${until.day}.${until.month.toString().padLeft(2, '0')} $hm',
  };
}

class _ClassBoardScreenState extends State<ClassBoardScreen> {
  ClassBoard? _board;
  bool _off = false, _busy = false;
  late bool _showName = widget.showName;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool names = false}) async {
    try {
      final b = await accountService.classroom.board(
        widget.classId,
        names: names,
      );
      if (!mounted) return;
      setState(() {
        _board = b;
        _off = false;
        _error = null;
        if (!widget.teacher) _showName = b.showName;
      });
    } on AccountException catch (e) {
      if (!mounted) return;
      setState(() {
        _off = e.code == 'board_off';
        _error = _off ? null : classroomErrorText(e, accountErrorText);
      });
    } catch (e) {
      if (mounted) setState(() => _error = accountErrorText(e));
    }
  }

  Future<void> _setShow(bool on) async {
    setState(() {
      _busy = true;
      _showName = on;
    });
    try {
      await accountService.classroom.showMe(widget.classId, on);
      await _load();
    } catch (e) {
      final msg = classroomErrorText(e, accountErrorText);
      await _load();
      if (mounted) {
        setState(() {
          _showName = !on;
          _error = msg;
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Sıralamaya ilk baxış. Siyahıda başqası varsa paylaşma 1 gün kilidlənir — əvvəl xəbərdar et.
  Future<void> _peek(int others) async {
    if (others > 0) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (d) => AlertDialog(
          backgroundColor: C.surface,
          title: Text(
            'Sıralamaya baxırsan?',
            style: ui(18, weight: FontWeight.w700),
          ),
          content: Text(
            'Baxandan sonra paylaşmanı 1 gün bağlaya bilməyəcəksən — sinif yoldaşlarını görüb '
            'dərhal gizlənmək olmur. Səhvən açmısansa, baxma: açarı indi söndürə bilərsən.',
            style: ui(14, color: C.muted, height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(d, false),
              child: Text('Ləğv et', style: ui(14, color: C.muted)),
            ),
            TextButton(
              key: const Key('board-peek-confirm'),
              onPressed: () => Navigator.pop(d, true),
              child: Text(
                'Bax',
                style: ui(14, color: P.gold, weight: FontWeight.w700),
              ),
            ),
          ],
        ),
      );
      if (ok != true || !mounted) return;
    }
    setState(() => _busy = true);
    try {
      await _load(names: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = _board;
    final locked = !widget.teacher && _showName ? b?.lockedUntil : null;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.name, style: ui(18, weight: FontWeight.w700)),
      ),
      body: RefreshIndicator(
        color: C.accent,
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            if (_error != null) ...[
              Text(_error!, style: ui(13, color: C.danger, height: 1.4)),
              const SizedBox(height: 12),
            ],
            if (_off)
              const _OffNote()
            else if (b == null && _error == null)
              const Padding(
                padding: EdgeInsets.only(top: 40),
                child: Center(
                  child: CircularProgressIndicator(color: C.accent),
                ),
              )
            else if (b != null) ...[
              if (widget.teacher && !b.board) ...[
                Text(
                  'Lövhə şagirdlərə hələ bağlıdır — aşağıdakı onların görəcəyidir.',
                  style: ui(13, color: C.gold, height: 1.4),
                ),
                const SizedBox(height: 12),
              ],
              _Totals(board: b),
            ],
            if (!widget.teacher) ...[
              const SizedBox(height: 16),
              _ShowMe(
                value: _showName,
                busy: _busy,
                lockedUntil: locked,
                peeked: b != null && !b.namesHidden,
                onChanged: _setShow,
              ),
            ],
            if (b != null && !_off) ...[
              const SizedBox(height: 24),
              const SectionLabel('Sıralama'),
              if (!b.seesNames)
                _Locked(shown: b.shown)
              else if (b.namesHidden)
                _Peek(others: b.shown - 1, busy: _busy, onPeek: _peek)
              else if (b.students.isEmpty)
                Text(
                  widget.teacher
                      ? 'Hələ heç bir şagird adını göstərməyə razılıq verməyib.'
                      : 'Hələ siyahıda heç kim yoxdur.',
                  style: ui(14, color: C.muted, height: 1.4),
                )
              else ...[
                for (final (i, e) in b.students.indexed)
                  _Row(rank: i + 1, entry: e),
                if (b.total > b.shown)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '${b.total - b.shown} nəfər adını göstərmir — ümumi rəqəmlərdə var.',
                      style: ui(12, color: C.faint, height: 1.4),
                    ),
                  ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _OffNote extends StatelessWidget {
  const _OffNote();

  @override
  Widget build(BuildContext context) => Panel(
    child: Column(
      children: [
        const Icon(Icons.leaderboard_outlined, color: C.faint, size: 36),
        const SizedBox(height: 10),
        Text(
          'Müəllim sinif lövhəsini hələ açmayıb',
          textAlign: TextAlign.center,
          style: ui(15, weight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          'Açanda burada sinfin statistikası görünəcək.',
          textAlign: TextAlign.center,
          style: ui(13, color: C.muted, height: 1.4),
        ),
      ],
    ),
  );
}

class _Totals extends StatelessWidget {
  final ClassBoard board;
  const _Totals({required this.board});

  @override
  Widget build(BuildContext context) {
    final b = board;
    Widget stat(String v, String l, {Color color = C.text}) => Expanded(
      child: Column(
        children: [
          Text(
            v,
            style: ui(20, color: color, weight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(
            l,
            textAlign: TextAlign.center,
            style: ui(11.5, color: C.muted),
          ),
        ],
      ),
    );
    final avg = b.avgLessons == b.avgLessons.roundToDouble()
        ? b.avgLessons.toStringAsFixed(0)
        : b.avgLessons.toStringAsFixed(1);
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              stat('${b.total}', 'şagird'),
              stat('${b.today}', 'bu gün oxuyub', color: C.accent),
              stat(avg, 'orta dərs'),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              key: const Key('board-today'),
              value: b.total == 0 ? 0 : b.today / b.total,
              minHeight: 8,
              backgroundColor: C.surface2,
              color: C.accent,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Son 7 gündə ${b.week} nəfər oxuyub · sinfin cəmi ${b.xp} XP',
            style: ui(12.5, color: C.muted),
          ),
        ],
      ),
    );
  }
}

class _ShowMe extends StatelessWidget {
  final bool value, busy;

  /// Sıralamaya baxıb: bu vaxta qədər bağlaya bilmir.
  final DateTime? lockedUntil;

  /// Sıralamanı görüb (baxmayıbsa «dərhal bağlaya bilərsən» deyilir).
  final bool peeked;
  final ValueChanged<bool> onChanged;
  const _ShowMe({
    required this.value,
    required this.busy,
    required this.lockedUntil,
    required this.peeked,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Panel(
    padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
    borderColor: value ? P.gold.withValues(alpha: 0.5) : C.border,
    child: Row(
      children: [
        const Icon(Icons.how_to_reg_rounded, color: P.gold, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Sinif yoldaşlarım məni görsün',
                style: ui(15, weight: FontWeight.w600),
              ),
              const SizedBox(height: 2),
              Text(
                '$classmatesSee. $classmatesNote',
                style: ui(12, color: C.muted, height: 1.35),
              ),
              const SizedBox(height: 4),
              Text(
                key: const Key('board-show-me-status'),
                switch ((value, lockedUntil)) {
                  (true, final DateTime u) =>
                    'Sıralamaya baxmısan. Paylaşmanı bağlamaq mümkün olacaq: ${unlockText(u)}.',
                  (true, null) when !peeked => 'Sıralamaya hələ baxmamısan — fikrini dəyişsən, indi bağlaya bilərsən.',
                  (true, null) => 'İstədiyin vaxt bağlaya bilərsən.',
                  (false, _) => classmatesRevoke,
                },
                style: ui(
                  12,
                  color: lockedUntil != null ? P.gold : C.faint,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
        Switch(
          key: const Key('board-show-me'),
          value: value,
          activeThumbColor: P.gold,
          // Kilidli açar sönük çəkilməsin (bağlı kimi görünürdü) — toxunanda izah edilir.
          onChanged: busy
              ? null
              : lockedUntil != null
              ? (_) => ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(
                        'Sıralamaya baxdığın üçün paylaşmanı 1 gün bağlaya bilməzsən. '
                        'Bağlamaq mümkün olacaq: ${unlockText(lockedUntil!)}.',
                      ),
                    ),
                  )
              : onChanged,
        ),
      ],
    ),
  );
}

class _Locked extends StatelessWidget {
  final int shown;
  const _Locked({required this.shown});

  @override
  Widget build(BuildContext context) => Panel(
    child: Row(
      children: [
        const Icon(Icons.lock_outline_rounded, color: C.faint, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            shown == 0
                ? 'Sıralama yalnız adını göstərənlər arasındadır. Yuxarıdakı açarı yandırsan, sən də orada olacaqsan.'
                : '$shown sinif yoldaşın sıralamadadır. Onları görmək üçün özün də razılıq ver — yuxarıdakı açar.',
            style: ui(13, color: C.muted, height: 1.4),
          ),
        ),
      ],
    ),
  );
}

class _Peek extends StatelessWidget {
  /// Siyahıda məndən başqa neçə nəfər var.
  final int others;
  final bool busy;
  final ValueChanged<int> onPeek;
  const _Peek({required this.others, required this.busy, required this.onPeek});

  @override
  Widget build(BuildContext context) => Panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          others <= 0
              ? 'Sıralamada hələ yalnız sənsən.'
              : '$others sinif yoldaşın sıralamadadır.',
          style: ui(14, weight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Text(
          'Baxandan sonra paylaşmanı 1 gün bağlaya bilməyəcəksən.',
          style: ui(12.5, color: C.muted, height: 1.4),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          key: const Key('board-peek'),
          onPressed: busy ? null : () => onPeek(others),
          icon: const Icon(Icons.leaderboard_rounded, color: P.gold, size: 20),
          label: Text(
            'Sıralamaya bax',
            style: ui(14, color: P.gold, weight: FontWeight.w700),
          ),
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: P.gold.withValues(alpha: 0.6)),
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
        ),
      ],
    ),
  );
}

class _Row extends StatelessWidget {
  final int rank;
  final BoardEntry entry;
  const _Row({required this.rank, required this.entry});

  @override
  Widget build(BuildContext context) {
    final e = entry;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Panel(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        color: e.me ? P.gold.withValues(alpha: 0.10) : C.surface,
        borderColor: e.me ? P.gold.withValues(alpha: 0.55) : C.border,
        child: Row(
          children: [
            SizedBox(
              width: 26,
              child: Text(
                '$rank',
                style: ui(
                  15,
                  color: rank <= 3 ? P.gold : C.muted,
                  weight: FontWeight.w800,
                ),
              ),
            ),
            Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.only(right: 10),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: e.today ? C.accent : C.border,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '@${e.username}',
                          style: ui(15, weight: FontWeight.w700),
                        ),
                        if (e.me)
                          TextSpan(
                            text: '  SƏN',
                            style: ui(
                              11,
                              color: P.gold,
                              weight: FontWeight.w800,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Text(
                    '${e.lessonsDone} dərs keçib'
                    '${e.streak > 0 ? ' · ${e.streak} gün ardıcıl' : ''}'
                    '${e.today ? ' · bu gün oxuyub' : ''}',
                    style: ui(12, color: C.muted),
                  ),
                ],
              ),
            ),
            Text(
              '${e.xp} XP',
              style: ui(
                14,
                color: e.me ? P.gold : C.text,
                weight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
