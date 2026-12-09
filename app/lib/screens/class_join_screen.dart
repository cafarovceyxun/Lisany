import 'package:material_ui/material_ui.dart';

import '../data/account/account_service.dart';
import '../data/account/classroom.dart';
import '../theme.dart';
import '../widgets/class_demo.dart';
import '../widgets/common.dart';
import 'class_board_screen.dart';

/// Şagird: müəllimin kodu ilə sinfə qoşulmaq (razılıq), sinif lövhəsi və razılığı geri götürmək.
class ClassJoinScreen extends StatefulWidget {
  const ClassJoinScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const ClassJoinScreen()));

  @override
  State<ClassJoinScreen> createState() => _ClassJoinScreenState();
}

String _err(Object e) => classroomErrorText(e, accountErrorText);

/// Müəllimin görəcəyi və görməyəcəyi — razılıq ekranında və testdə eyni mətn.
const teacherSees = [
  'Adın (@ad), keçdiyin dərslər və səviyyələr, XP, ardıcıl günlər',
  'Hər gün neçə tapşırıq və təkrar etdiyin, düzgün cavab faizi, məşq vaxtı',
  'Səhv etdiyin suallar və sözlər',
];
const teacherNeverSees = 'Bərpa kodun, parolun, giriş açarların və dostların';

/// Uçdan-uca şifrə barədə qeyd (razılıq ekranında).
const teacherE2eNote =
    'Bu məlumat müəllimin açarı ilə telefonunda şifrələnir — server onu oxuya bilmir, '
    'yalnız müəllimin telefonu açır.';

class _ClassJoinScreenState extends State<ClassJoinScreen> {
  final _code = TextEditingController();
  List<JoinedClass>? _mine;
  ClassPreview? _preview;
  bool _agree = false, _classmates = false, _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadMine();
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _loadMine() async {
    try {
      final m = await accountService.classroom.myClasses();
      if (mounted) setState(() => _mine = m);
    } catch (e) {
      if (mounted) setState(() => _mine = const []);
    }
  }

  Future<void> _run(Future<void> Function() f) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await f();
    } catch (e) {
      if (mounted) setState(() => _error = _err(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _find() => _run(() async {
    final p = await accountService.classroom.preview(_code.text);
    if (!mounted) return;
    setState(() {
      _preview = p;
      _agree = false;
      _classmates = false;
      if (p.self) _error = 'Bu sənin öz sinfindir.';
      if (p.joined) _error = 'Bu sinfə artıq qoşulmusan.';
    });
  });

  Future<void> _join() => _run(() async {
    final shown = await accountService.joinClass(
      _code.text,
      _preview!,
      showName: _classmates,
    );
    final name = _preview?.name;
    _code.clear();
    if (!mounted) return;
    setState(() {
      _preview = null;
      _agree = false;
      _classmates = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          shown
              ? '«$name» sinfinə qoşuldun.'
              : '«$name» sinfinə qoşuldun. Sinif yoldaşları razılığı yazılmadı — sinfin lövhəsində yenidən aç.',
        ),
      ),
    );
    await _loadMine();
  });

  Future<void> _leave(JoinedClass c) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        backgroundColor: C.surface,
        title: Text(
          '«${c.name}» sinfindən ayrılırsan?',
          style: ui(18, weight: FontWeight.w700),
        ),
        content: Text(
          'Müəllim${c.teacher == null ? '' : ' @${c.teacher}'} artıq irəliləyişini görməyəcək. '
          'Yenidən qoşulmaq üçün kodu təkrar yazmalısan.',
          style: ui(14, color: C.muted, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d, false),
            child: Text('Ləğv et', style: ui(14, color: C.muted)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(d, true),
            child: Text(
              'Ayrıl',
              style: ui(14, color: C.danger, weight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await _run(() async {
      await accountService.leaveClass(c.id);
      await _loadMine();
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = _preview;
    final canJoin = p != null && !p.self && !p.joined;
    final needName = accountService.profile.username == null;
    return Scaffold(
      appBar: AppBar(
        title: Text('Sinfə qoşul', style: ui(18, weight: FontWeight.w700)),
        actions: [
          IconButton(
            key: const Key('class-join-demo'),
            tooltip: 'Necə işləyir',
            onPressed: () => showClassDemo(context, student: true),
            icon: const Icon(Icons.play_circle_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Text(
            'Müəllimin sənə verdiyi 8 simvolluq kodu yaz. Qoşulmazdan əvvəl müəllimin nəyi '
            'görəcəyini göstərəcəyik.',
            style: ui(14, color: C.muted, height: 1.4),
          ),
          if (needName) ...[
            const SizedBox(height: 10),
            Text(
              'Əvvəl Hesab ekranında özünə ad seç — müəllim səni adınla görəcək.',
              style: ui(13, color: C.gold, height: 1.4),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('class-code'),
                  controller: _code,
                  enabled: !_busy,
                  textCapitalization: TextCapitalization.characters,
                  autocorrect: false,
                  style: ui(
                    20,
                    weight: FontWeight.w700,
                  ).copyWith(letterSpacing: 2),
                  decoration: InputDecoration(
                    hintText: 'ABCD-EFGH',
                    hintStyle: ui(
                      20,
                      color: C.faint,
                    ).copyWith(letterSpacing: 2),
                  ),
                  onChanged: (_) {
                    if (_preview != null || _error != null) {
                      setState(() {
                        _preview = null;
                        _error = null;
                      });
                    }
                  },
                  onSubmitted: (_) => _find(),
                ),
              ),
              const SizedBox(width: 10),
              TextButton(
                onPressed: _busy ? null : _find,
                child: Text(
                  'Tap',
                  style: ui(15, color: C.accent, weight: FontWeight.w700),
                ),
              ),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(_error!, style: ui(13, color: C.danger, height: 1.4)),
          ],
          if (p != null && canJoin) ...[
            const SizedBox(height: 20),
            _Consent(
              preview: p,
              agree: _agree,
              onAgree: (v) => setState(() => _agree = v),
              classmates: _classmates,
              onClassmates: (v) => setState(() => _classmates = v),
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              'Razıyam, qoşul',
              onPressed: _agree && !_busy ? _join : null,
            ),
          ],
          const SizedBox(height: 32),
          const SectionLabel('Qoşulduğun siniflər'),
          if (_mine == null)
            const Center(child: CircularProgressIndicator(color: C.accent))
          else if (_mine!.isEmpty) ...[
            Text(
              'Hələ heç bir sinfə qoşulmamısan.',
              style: ui(14, color: C.muted),
            ),
            const SizedBox(height: 12),
            Panel(
              key: const Key('class-join-demo-card'),
              onTap: () => showClassDemo(context, student: true),
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              borderColor: P.gold.withValues(alpha: 0.4),
              child: Row(
                children: [
                  const Icon(
                    Icons.play_circle_fill_rounded,
                    color: P.gold,
                    size: 34,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sinfinlə birlikdə necə oxuyursan',
                          style: ui(15, weight: FontWeight.w700),
                        ),
                        Text(
                          'Qısa demo: kod, razılıq, sinif lövhəsi',
                          style: ui(12, color: C.muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ] else
            for (final c in _mine!)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Panel(
                  padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                  onTap: () async {
                    await ClassBoardScreen.open(
                      context,
                      classId: c.id,
                      name: c.name,
                      showName: c.showName,
                    );
                    await _loadMine();
                  },
                  child: Row(
                    children: [
                      const Icon(
                        Icons.groups_rounded,
                        color: C.accent,
                        size: 22,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              c.name,
                              style: ui(15, weight: FontWeight.w600),
                            ),
                            Text(
                              c.teacher == null
                                  ? 'Müəllim irəliləyişini görür'
                                  : 'Müəllim @${c.teacher} irəliləyişini görür',
                              style: ui(12, color: C.muted),
                            ),
                            Text(
                              c.board
                                  ? (c.showName
                                        ? 'Sinif lövhəsi açıqdır · sıralamadasan'
                                        : 'Sinif lövhəsi açıqdır')
                                  : 'Sinif lövhəsi bağlıdır',
                              style: ui(12, color: c.board ? P.gold : C.faint),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: _busy ? null : () => _leave(c),
                        child: Text(
                          'Ayrıl',
                          style: ui(
                            14,
                            color: C.danger,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

class _Consent extends StatelessWidget {
  final ClassPreview preview;
  final bool agree, classmates;
  final ValueChanged<bool> onAgree, onClassmates;
  const _Consent({
    required this.preview,
    required this.agree,
    required this.onAgree,
    required this.classmates,
    required this.onClassmates,
  });

  @override
  Widget build(BuildContext context) {
    Widget line(IconData i, Color c, String t) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(i, color: c, size: 18),
          const SizedBox(width: 10),
          Expanded(child: Text(t, style: ui(13, height: 1.4))),
        ],
      ),
    );
    return Panel(
      borderColor: C.accent.withValues(alpha: 0.35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(preview.name, style: ui(18, weight: FontWeight.w700)),
          Text(
            preview.teacher == null
                ? 'Müəllim'
                : 'Müəllim: @${preview.teacher}',
            style: ui(13, color: C.muted),
          ),
          const SizedBox(height: 16),
          Text('Müəllim görəcək:', style: ui(13, weight: FontWeight.w700)),
          const SizedBox(height: 8),
          for (final t in teacherSees)
            line(Icons.visibility_rounded, C.accent, t),
          const SizedBox(height: 4),
          Text('Heç vaxt görməyəcək:', style: ui(13, weight: FontWeight.w700)),
          const SizedBox(height: 8),
          line(Icons.visibility_off_rounded, C.muted, teacherNeverSees),
          line(Icons.lock_rounded, C.accent, teacherE2eNote),
          const SizedBox(height: 4),
          Text(
            'İstədiyin vaxt bu ekrandan sinifdən ayrıla bilərsən — onda müəllim heç nə görmür.',
            style: ui(12, color: C.muted, height: 1.4),
          ),
          const SizedBox(height: 8),
          CheckboxListTile(
            key: const Key('class-consent'),
            value: agree,
            onChanged: (v) => onAgree(v ?? false),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            activeColor: C.accent,
            title: Text(
              'Müəllimin bu məlumatı görməsinə razıyam',
              style: ui(14, weight: FontWeight.w600),
            ),
          ),
          const Divider(height: 20),
          Text(
            'İstəyə bağlı — sinif lövhəsi:',
            style: ui(13, weight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            'Müəllim lövhəni açsa, sinif yoldaşların görəcək: $classmatesSee. '
            '$classmatesNote $classmatesRevoke',
            style: ui(12, color: C.muted, height: 1.4),
          ),
          CheckboxListTile(
            key: const Key('class-consent-classmates'),
            value: classmates,
            onChanged: (v) => onClassmates(v ?? false),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            activeColor: P.gold,
            title: Text(
              'Sinif yoldaşlarım da məni görsün',
              style: ui(14, weight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
