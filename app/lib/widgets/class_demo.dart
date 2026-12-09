import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'common.dart';
import 'motion.dart';

/// Sinif axınının «video» demosu, iki variantda:
/// * müəllim ([ClassDemo.new]): sinif yaratmaq → kodu vermək → şagird kodu yazır → razılıq verir →
///   siyahıda görünür → müəllim onun işini və səhvlərini görür → sinif lövhəsini şagirdlərə açır;
/// * şagird ([ClassDemo.student]): müəllimdən kod → kodu yaz → razılıq (sinif yoldaşları ilə də) →
///   sinif lövhəsi → müəllim səhvlərini görür və birlikdə işləyirsiniz.
///
/// Real şəbəkə/hesab işlətmir — hamısı animasiyalı maketdir. Məlumat uydurmadır
/// (ad, kod, rəqəmlər), amma axın və mətnlər real ekranlardakı kimidir
/// (`teacher_screen.dart`, `class_join_screen.dart`). Axını dəyişəndə demonu da yenilə.
///
/// Avtomatik oynayır və təkrarlanır; «Hərəkəti azalt» açıqdırsa fasilədə başlayır.
class ClassDemo extends StatefulWidget {
  const ClassDemo({super.key}) : student = false;

  /// Şagird üçün variant: «sən» şagirdsən, sinfinlə və müəlliminlə birlikdə.
  const ClassDemo.student({super.key}) : student = true;

  final bool student;

  /// Bir səhnənin uzunluğu (3.8 s tez idi — istifadəçi rəyi, 2026-12-09).
  static const scene = Duration(milliseconds: 4800);

  @override
  State<ClassDemo> createState() => _ClassDemoState();
}

/// Demonu dialoqda açır (Müəllim modu / Sinfə qoşul ekranındakı ▶ düyməsi).
Future<void> showClassDemo(BuildContext context, {bool student = false}) =>
    showDialog<void>(
      context: context,
      builder: (c) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            student ? const ClassDemo.student() : const ClassDemo(),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(c),
              child: Text(
                'Bağla',
                style: ui(15, color: C.text, weight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );

enum _Role { teacher, student }

typedef _SceneSpec = (
  String title,
  String sub,
  _Role role,
  Widget Function(double t) build,
);

final List<_SceneSpec> _teacherScenes = [
  (
    'Sinif yarat',
    'Ad ver — sinif və onun kodu hazırdır',
    _Role.teacher,
    _create,
  ),
  (
    'Kodu şagirdlərə ver',
    'Hər sinfin 8 simvolluq kodu var — lövhəyə yaz və ya göndər',
    _Role.teacher,
    _shareCode,
  ),
  (
    'Şagird kodu yazır',
    'Öz telefonunda: Hesab → «Sinfə qoşul»',
    _Role.student,
    _join,
  ),
  (
    'Şagird razılıq verir',
    'Nəyi görəcəyini oxuyur və özü qoşulur',
    _Role.student,
    _consent,
  ),
  (
    'Şagird siyahına düşür',
    'Bu gün kim oxuyub — bir baxışda',
    _Role.teacher,
    _students,
  ),
  (
    'İrəliləyişi və səhvləri izlə',
    'Gündəlik iş, düzgün cavab faizi, səhv etdiyi sözlər',
    _Role.teacher,
    _detail,
  ),
  (
    'Sinif lövhəsini aç',
    'İstəsən sinfin statistikasını şagirdlər də görür',
    _Role.teacher,
    _boardOn,
  ),
];

final List<_SceneSpec> _studentScenes = [
  (
    'Müəllimindən kod al',
    'Müəllim sinif yaradır və kodu sinifdə paylaşır',
    _Role.teacher,
    _shareCode,
  ),
  ('Kodu yaz', 'Hesab → «Sinfə qoşul»', _Role.student, _join),
  (
    'Nəyi paylaşacağını özün seç',
    'Müəllim irəliləyişini görür; sinif yoldaşları — yalnız razı olsan',
    _Role.student,
    _consent,
  ),
  (
    'Sinfinlə birlikdə oxu',
    'Bu gün kim oxuyub, sinfin ortası, sıralama — hamı birlikdə irəliləyir',
    _Role.student,
    _board,
  ),
  (
    'Müəllimin səninlə işləyir',
    'Səhv etdiyin sözləri görür və dərsdə onların üzərində dayanır',
    _Role.teacher,
    _detail,
  ),
];

class _ClassDemoState extends State<ClassDemo>
    with SingleTickerProviderStateMixin {
  late final List<_SceneSpec> _scenes = widget.student
      ? _studentScenes
      : _teacherScenes;
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: ClassDemo.scene * _scenes.length,
  );
  bool _playing = false, _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!reduceMotion(context)) _play();
  }

  void _play() {
    _c.repeat();
    setState(() => _playing = true);
  }

  void _pause() {
    _c.stop();
    setState(() => _playing = false);
  }

  void _toggle() => _playing ? _pause() : _play();

  void _jump(int i) {
    _c.value = i / _scenes.length;
    if (_playing) _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n = _scenes.length;
    return Semantics(
      label:
          '${widget.student ? 'Sinif' : 'Müəllim modu'} demosu: ${[for (final (i, s) in _scenes.indexed) '${i + 1}. ${s.$1}'].join(', ')}',
      child: Container(
        decoration: BoxDecoration(
          color: C.surface,
          borderRadius: BorderRadius.circular(R.card),
          border: Border.all(color: C.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final pos = _c.value * n;
            final i = pos.floor().clamp(0, n - 1);
            final t = (pos - i).clamp(0.0, 1.0);
            final (title, sub, role, build) = _scenes[i];
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: _toggle,
                  child: _Stage(
                    key: const Key('class-demo-stage'),
                    index: i,
                    role: role,
                    you: widget.student,
                    paused: !_playing,
                    child: build(t),
                  ),
                ),
                _Caption(index: i, title: title, sub: sub),
                _Controls(
                  playing: _playing,
                  value: _c.value,
                  scenes: n,
                  onToggle: _toggle,
                  onJump: _jump,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- çərçivə

class _Stage extends StatelessWidget {
  final int index;
  final _Role role;

  /// Şagird demosu: şagirdin telefonu «sənin telefonun»dur.
  final bool you;
  final bool paused;
  final Widget child;
  const _Stage({
    super.key,
    required this.index,
    required this.role,
    required this.you,
    required this.paused,
    required this.child,
  });

  static const height = 330.0;

  @override
  Widget build(BuildContext context) {
    final teacher = role == _Role.teacher;
    final roleColor = teacher ? P.blue : C.accent;
    return SizedBox(
      height: height,
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.6),
                  radius: 1.2,
                  colors: [roleColor.withValues(alpha: 0.10), C.bg],
                ),
              ),
            ),
          ),
          // Telefon ekranı (səhnə dəyişəndə yumşaq keçid; rol dəyişəndə yana sürüşür).
          Positioned(
            left: 16,
            right: 16,
            top: 40,
            bottom: 0,
            // Yeni ekran sağdan gəlib köhnəni örtür (şəffaf üst-üstə düşmə olmasın).
            child: ClipRect(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 420),
                transitionBuilder: (c, a) => c.key == ValueKey(index)
                    ? SlideTransition(
                        position:
                            Tween(
                              begin: const Offset(1.05, 0),
                              end: Offset.zero,
                            ).animate(
                              CurvedAnimation(
                                parent: a,
                                curve: Curves.easeOutCubic,
                              ),
                            ),
                        child: c,
                      )
                    : c,
                child: KeyedSubtree(
                  key: ValueKey(index),
                  child: Container(
                    decoration: BoxDecoration(
                      color: C.surface,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(22),
                      ),
                      border: Border.all(
                        color: roleColor.withValues(alpha: 0.35),
                        width: 1.5,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: child,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 16,
            top: 10,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: _RolePill(
                key: ValueKey(role),
                label: teacher
                    ? 'MÜƏLLİMİN TELEFONU'
                    : (you ? 'SƏNİN TELEFONUN' : 'ŞAGİRDİN TELEFONU'),
                teacher: teacher,
                color: roleColor,
              ),
            ),
          ),
          Positioned(
            right: 16,
            top: 10,
            child: paused ? const _PausedBadge() : const _DemoBadge(),
          ),
        ],
      ),
    );
  }
}

class _RolePill extends StatelessWidget {
  final String label;
  final bool teacher;
  final Color color;
  const _RolePill({
    super.key,
    required this.label,
    required this.teacher,
    required this.color,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.16),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          teacher ? Icons.co_present_rounded : Icons.smartphone_rounded,
          size: 14,
          color: color,
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: ui(
            10.5,
            color: color,
            weight: FontWeight.w800,
          ).copyWith(letterSpacing: 0.6),
        ),
      ],
    ),
  );
}

class _DemoBadge extends StatelessWidget {
  const _DemoBadge();

  @override
  Widget build(BuildContext context) => Breathe(
    amount: 0.06,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: P.red.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: const BoxDecoration(
              color: P.red,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            'DEMO',
            style: ui(
              10.5,
              color: P.red,
              weight: FontWeight.w800,
            ).copyWith(letterSpacing: 0.8),
          ),
        ],
      ),
    ),
  );
}

class _PausedBadge extends StatelessWidget {
  const _PausedBadge();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: C.surface2,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      'FASİLƏ',
      style: ui(
        10.5,
        color: C.muted,
        weight: FontWeight.w800,
      ).copyWith(letterSpacing: 0.8),
    ),
  );
}

class _Caption extends StatelessWidget {
  final int index;
  final String title, sub;
  const _Caption({required this.index, required this.title, required this.sub});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
    // Sabit hündürlük: alt yazı 1 və ya 2 sətir olanda kart (və altındakılar) tullanmasın.
    child: SizedBox(
      height: 60,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        reverseDuration: Duration.zero,
        layoutBuilder: (cur, prev) =>
            Stack(alignment: Alignment.topLeft, children: [...prev, ?cur]),
        child: Row(
          key: ValueKey(index),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: P.blue.withValues(alpha: 0.16),
              ),
              child: Text(
                '${index + 1}',
                style: ui(13, color: P.blue, weight: FontWeight.w800),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: ui(15, weight: FontWeight.w700)),
                  Text(
                    sub,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: ui(12.5, color: C.muted, height: 1.35),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Controls extends StatelessWidget {
  final bool playing;
  final double value;
  final int scenes;
  final VoidCallback onToggle;
  final ValueChanged<int> onJump;
  const _Controls({
    required this.playing,
    required this.value,
    required this.scenes,
    required this.onToggle,
    required this.onJump,
  });

  static String _clock(int s) =>
      '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final total = ClassDemo.scene.inMilliseconds * scenes ~/ 1000;
    final now = (value * total).floor();
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 14, 6),
      child: Row(
        children: [
          IconButton(
            key: const Key('class-demo-play'),
            tooltip: playing ? 'Fasilə' : 'Oynat',
            onPressed: onToggle,
            icon: Icon(
              playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
              color: C.text,
            ),
          ),
          Expanded(
            child: Row(
              children: [
                for (var i = 0; i < scenes; i++)
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onJump(i),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 2,
                          vertical: 14,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(2),
                          child: LinearProgressIndicator(
                            value: (value * scenes - i).clamp(0.0, 1.0),
                            minHeight: 4,
                            backgroundColor: C.surface2,
                            color: P.blue,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '${_clock(now)} / ${_clock(total)}',
            style: ui(
              11.5,
              color: C.muted,
            ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- köməkçilər

/// [t]-nin [a]..[b] aralığındakı yeri (0..1), əyri ilə.
double _seg(double t, double a, double b, [Curve c = Curves.easeOutCubic]) =>
    c.transform(((t - a) / (b - a)).clamp(0.0, 1.0));

/// Yazılır effekti: mətnin [p] qədəri + yanıb-sönən kursor.
String _typed(String s, double p, double t) {
  final n = (s.length * p).floor().clamp(0, s.length);
  final caret = p < 1 && (t * 12).floor().isEven ? '|' : '';
  return s.substring(0, n) + caret;
}

/// Barmaq toxunuşu: [t] 0..1 arasında olanda uşağın üstündə dalğa, uşaq bir az basılır.
class _Touch extends StatelessWidget {
  final double t;
  final Widget child;
  const _Touch({required this.t, required this.child});

  @override
  Widget build(BuildContext context) {
    final on = t > 0 && t < 1;
    final press = on ? sin(t * pi) : 0.0;
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        Transform.scale(scale: 1 - 0.05 * press, child: child),
        // Dalğa düzülüşə təsir etməsin (52 px-lik dairə alçaq sətri böyüdüb səhnəni daşırırdı).
        if (on)
          Positioned.fill(
            child: IgnorePointer(
              child: OverflowBox(
                minWidth: 0,
                minHeight: 0,
                maxWidth: 60,
                maxHeight: 60,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 18 + 34 * t,
                      height: 18 + 34 * t,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.55 * (1 - t)),
                          width: 2,
                        ),
                      ),
                    ),
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(
                          alpha: 0.5 * press + 0.1,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Mini app çubuğu.
class _Bar extends StatelessWidget {
  final String title;
  final bool back;
  const _Bar(this.title, {this.back = true});

  @override
  Widget build(BuildContext context) => Container(
    height: 42,
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: C.border)),
    ),
    child: Row(
      children: [
        if (back) ...[
          const Icon(Icons.arrow_back_rounded, size: 17, color: C.muted),
          const SizedBox(width: 10),
        ],
        Text(title, style: ui(14, weight: FontWeight.w700)),
      ],
    ),
  );
}

class _Box extends StatelessWidget {
  final Widget child;
  final Color? border;
  final EdgeInsetsGeometry padding;
  const _Box({
    required this.child,
    this.border,
    this.padding = const EdgeInsets.all(12),
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: C.surface2,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: border ?? C.border),
    ),
    child: child,
  );
}

class _Btn extends StatelessWidget {
  final String label;
  final bool on;
  const _Btn(this.label, {this.on = true});

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 200),
    height: 38,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: on ? C.accent : C.surface2,
      borderRadius: BorderRadius.circular(12),
      border: Border(
        bottom: BorderSide(
          color: on ? darken(C.accent, 0.18) : C.border,
          width: 3,
        ),
      ),
    ),
    child: Text(
      azUpper(label),
      style: ui(
        12,
        color: on ? C.onAccent : C.faint,
        weight: FontWeight.w800,
      ).copyWith(letterSpacing: 0.6),
    ),
  );
}

const _demoCode = 'K7M2-QX9P';

/// Görünüb-böyüyən element (0 → gizli).
Widget _appear(double p, Widget child, {Offset from = const Offset(0, 12)}) =>
    Opacity(
      opacity: p.clamp(0.0, 1.0),
      child: Transform.translate(offset: from * (1 - p), child: child),
    );

// ---------------------------------------------------------------- səhnələr

/// 1. Müəllim «Yeni sinif» → ad yazır → sinif kartı görünür.
Widget _create(double t) {
  final fabTap = _seg(t, 0.14, 0.32, Curves.linear);
  final sheet = _seg(t, 0.30, 0.40) * (1 - _seg(t, 0.80, 0.88));
  final name = _seg(t, 0.40, 0.66, Curves.linear);
  final createTap = _seg(t, 0.68, 0.84, Curves.linear);
  final card = _seg(t, 0.84, 0.98, Curves.easeOutBack);
  return Stack(
    children: [
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _Bar('Müəllim modu', back: false),
          Padding(
            padding: const EdgeInsets.all(14),
            child: card == 0
                ? Padding(
                    padding: const EdgeInsets.only(top: 40),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.groups_outlined,
                          size: 36,
                          color: C.faint,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Hələ sinif yoxdur',
                          style: ui(13, color: C.muted),
                        ),
                      ],
                    ),
                  )
                : Transform.scale(
                    scale: 0.6 + 0.4 * card,
                    child: Opacity(
                      opacity: card.clamp(0.0, 1.0),
                      child: _Box(
                        border: P.blue.withValues(alpha: 0.5),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.groups_rounded,
                              color: C.accent,
                              size: 24,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '7-A sinfi',
                                    style: ui(14, weight: FontWeight.w700),
                                  ),
                                  Text(
                                    'Hələ şagird yoxdur · kod $_demoCode',
                                    style: ui(11.5, color: C.muted),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right_rounded,
                              color: C.faint,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
      Positioned(
        right: 14,
        bottom: 14,
        child: _Touch(
          t: fabTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: C.accent,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.add_rounded, color: C.onAccent, size: 18),
                const SizedBox(width: 6),
                Text(
                  'Yeni sinif',
                  style: ui(13, color: C.onAccent, weight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ),
      ),
      if (sheet > 0) ...[
        Positioned.fill(
          child: ColoredBox(
            color: Colors.black.withValues(alpha: 0.45 * sheet),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: -170 * (1 - sheet),
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            decoration: const BoxDecoration(
              color: C.surface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
              border: Border(top: BorderSide(color: C.border)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Yeni sinif', style: ui(14, weight: FontWeight.w700)),
                const SizedBox(height: 10),
                _Box(
                  border: C.accent,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Text(
                    name == 0 ? 'Sinfin adı' : _typed('7-A sinfi', name, t),
                    style: ui(14, color: name == 0 ? C.faint : C.text),
                  ),
                ),
                const SizedBox(height: 12),
                _Touch(
                  t: createTap,
                  child: _Btn('Yarat', on: name >= 1),
                ),
              ],
            ),
          ),
        ),
      ],
    ],
  );
}

/// 2. Sinif kodu böyük göstərilir, müəllim kopyalayır.
Widget _shareCode(double t) {
  final glow = 0.5 + 0.5 * sin(t * pi * 4);
  final copyTap = _seg(t, 0.32, 0.5, Curves.linear);
  final copied = _seg(t, 0.48, 0.58);
  final hint = _seg(t, 0.6, 0.75);
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const _Bar('7-A sinfi'),
      Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              decoration: BoxDecoration(
                color: C.surface2,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: P.blue.withValues(alpha: 0.6)),
                boxShadow: [
                  BoxShadow(
                    color: P.blue.withValues(alpha: 0.12 + 0.18 * glow),
                    blurRadius: 18,
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    'SİNİF KODU',
                    style: ui(
                      10.5,
                      color: C.muted,
                      weight: FontWeight.w800,
                    ).copyWith(letterSpacing: 1),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _demoCode,
                    style: ui(
                      26,
                      weight: FontWeight.w800,
                    ).copyWith(letterSpacing: 3),
                  ),
                  const SizedBox(height: 10),
                  _Touch(
                    t: copyTap,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: copied > 0
                            ? C.accent.withValues(alpha: 0.18)
                            : C.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: C.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            copied > 0
                                ? Icons.check_rounded
                                : Icons.copy_rounded,
                            size: 15,
                            color: copied > 0 ? C.accent : C.muted,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            copied > 0 ? 'Kopyalandı' : 'Kopyala',
                            style: ui(
                              12,
                              color: copied > 0 ? C.accent : C.text,
                              weight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _appear(
              hint,
              Row(
                children: [
                  const Icon(Icons.campaign_rounded, color: P.gold, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Lövhəyə yaz və ya sinif qrupuna göndər',
                      style: ui(12.5, color: C.muted, height: 1.35),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Şagirdlər (0)',
              style: ui(12, color: C.faint, weight: FontWeight.w600),
            ),
          ],
        ),
      ),
    ],
  );
}

/// 3. Şagird «Sinfə qoşul»-da kodu yazır.
Widget _join(double t) {
  final typed = _seg(t, 0.12, 0.62, Curves.linear);
  final tap = _seg(t, 0.74, 0.92, Curves.linear);
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const _Bar('Sinfə qoşul'),
      Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Müəllimin verdiyi kodu yaz',
              style: ui(15, weight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              'Qoşulmazdan əvvəl müəllimin nəyi görəcəyini göstərəcəyik.',
              style: ui(12, color: C.muted, height: 1.35),
            ),
            const SizedBox(height: 14),
            _Box(
              border: typed > 0 ? C.accent : C.border,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Text(
                typed == 0 ? 'ABCD-EFGH' : _typed(_demoCode, typed, t),
                style: ui(
                  20,
                  color: typed == 0 ? C.faint : C.text,
                  weight: FontWeight.w700,
                ).copyWith(letterSpacing: 2.5),
              ),
            ),
            const SizedBox(height: 16),
            _Touch(
              t: tap,
              child: _Btn('Davam et', on: typed >= 1),
            ),
          ],
        ),
      ),
    ],
  );
}

/// Kiçik işarə qutusu (demo).
Widget _check(bool on, String label, {Color color = C.accent}) => Row(
  children: [
    AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: on ? color : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: on ? color : C.muted, width: 2),
      ),
      child: on
          ? const Icon(Icons.check_rounded, size: 14, color: C.onAccent)
          : null,
    ),
    const SizedBox(width: 10),
    Expanded(
      child: Text(label, style: ui(12.5, weight: FontWeight.w600)),
    ),
  ],
);

/// Kiçik açar (demo): [p] 0 → bağlı, 1 → açıq.
Widget _toggle(double p, {Color color = P.blue}) => Container(
  width: 38,
  height: 22,
  padding: const EdgeInsets.all(3),
  decoration: BoxDecoration(
    color: Color.lerp(C.border, color, p),
    borderRadius: BorderRadius.circular(11),
  ),
  child: Align(
    alignment: Alignment(-1 + 2 * p, 0),
    child: Container(
      width: 16,
      height: 16,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
    ),
  ),
);

/// Rəqəm + izah (lövhə və şagird təfərrüatı).
Widget _stat(String v, String l, double p, {Color color = C.text}) => Expanded(
  child: _appear(
    p,
    Column(
      children: [
        Text(
          v,
          style: ui(15, color: color, weight: FontWeight.w800),
        ),
        Text(l, style: ui(10.5, color: C.muted)),
      ],
    ),
  ),
);

/// 4. Razılıq: müəllim nəyi görəcək / görməyəcək → «Razıyam» → (istəyə bağlı) sinif
/// yoldaşları → «Qoşul».
Widget _consent(double t) {
  Widget line(IconData i, Color c, String s, double p) => _appear(
    p,
    Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(i, size: 15, color: c),
          const SizedBox(width: 8),
          Expanded(child: Text(s, style: ui(12, height: 1.3))),
        ],
      ),
    ),
  );
  final tick = _seg(t, 0.42, 0.54, Curves.linear);
  final agreed = t >= 0.48;
  final tick2 = _seg(t, 0.56, 0.68, Curves.linear);
  final classmates = t >= 0.62;
  final joinTap = _seg(t, 0.72, 0.86, Curves.linear);
  final done = _seg(t, 0.86, 0.98, Curves.easeOutBack);
  return Stack(
    children: [
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _Bar('Sinfə qoşul'),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('7-A sinfi', style: ui(15, weight: FontWeight.w700)),
                Text('Müəllim: @muellim', style: ui(12, color: C.muted)),
                const SizedBox(height: 6),
                Text(
                  'Müəllim görəcək:',
                  style: ui(12, color: C.muted, weight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                line(
                  Icons.check_circle_rounded,
                  C.accent,
                  'Dərslər, XP, gündəlik iş, düzgün cavab faizi',
                  _seg(t, 0.05, 0.15),
                ),
                line(
                  Icons.check_circle_rounded,
                  C.accent,
                  'Səhv etdiyin suallar və sözlər',
                  _seg(t, 0.12, 0.22),
                ),
                line(
                  Icons.visibility_off_rounded,
                  C.muted,
                  'Parol, bərpa kodu, dostların — yox',
                  _seg(t, 0.19, 0.29),
                ),
                _Touch(t: tick, child: _check(agreed, 'Razıyam')),
                const SizedBox(height: 6),
                _appear(
                  _seg(t, 0.3, 0.4),
                  _Touch(
                    t: tick2,
                    child: _check(
                      classmates,
                      'Sinif yoldaşlarım da məni görsün',
                      color: P.gold,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                _Touch(
                  t: joinTap,
                  child: _Btn('Qoşul', on: agreed),
                ),
              ],
            ),
          ),
        ],
      ),
      if (done > 0)
        Positioned.fill(
          child: ColoredBox(
            color: C.surface.withValues(alpha: 0.92 * done.clamp(0.0, 1.0)),
            child: Center(
              child: Transform.scale(
                scale: done,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: C.accent.withValues(alpha: 0.18),
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        color: C.accent,
                        size: 38,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Sinfə qoşuldun',
                      style: ui(16, weight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

/// 5. Müəllimin sinfində şagirdlər bir-bir görünür.
Widget _students(double t) {
  Widget row(
    String name,
    String sub,
    bool active,
    double p, {
    bool isNew = false,
  }) => _appear(
    p,
    from: const Offset(30, 0),
    Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: _Box(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: isNew ? C.accent.withValues(alpha: 0.6) : null,
        child: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: (active ? C.accent : C.faint).withValues(
                alpha: 0.18,
              ),
              child: Text(
                name[1].toUpperCase(),
                style: ui(
                  13,
                  color: active ? C.accent : C.muted,
                  weight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: ui(13.5, weight: FontWeight.w700)),
                  Text(sub, style: ui(11.5, color: C.muted)),
                ],
              ),
            ),
            if (isNew)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: C.accent.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'YENİ',
                  style: ui(9.5, color: C.accent, weight: FontWeight.w800),
                ),
              )
            else
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: active ? C.accent : C.border,
                ),
              ),
          ],
        ),
      ),
    ),
  );
  final tap = _seg(t, 0.74, 0.92, Curves.linear);
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const _Bar('7-A sinfi'),
      Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _appear(
              _seg(t, 0.0, 0.1),
              Text(
                '3 şagird · bu gün 2 nəfər oxuyub',
                style: ui(12, color: C.muted),
              ),
            ),
            const SizedBox(height: 10),
            _Touch(
              t: tap,
              child: row(
                '@aysel',
                'Dərs 6 · bu gün 14 tapşırıq',
                true,
                _seg(t, 0.06, 0.2),
                isNew: true,
              ),
            ),
            row(
              '@murad',
              'Dərs 4 · bu gün 9 tapşırıq',
              true,
              _seg(t, 0.2, 0.34),
            ),
            row(
              '@leyla',
              'Dərs 3 · bu gün oxumayıb',
              false,
              _seg(t, 0.34, 0.48),
            ),
          ],
        ),
      ),
    ],
  );
}

/// 6. Şagirdin təfərrüatı: rəqəmlər, həftə qrafiki, səhv sözlər.
Widget _detail(double t) {
  const bars = [0.45, 0.7, 0.35, 0.9, 0.6, 1.0, 0.25];
  const days = ['B.e', 'Ç.a', 'Ç', 'C.a', 'C', 'Ş', 'B'];
  const words = ['مَسْجِدٌ', 'قَلَمٌ', 'هَذِهِ', 'مِفْتَاحٌ'];
  final grow = _seg(t, 0.12, 0.5);
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const _Bar('@aysel'),
      Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _stat('Dərs 6', 'irəliləyiş', _seg(t, 0.0, 0.1)),
                _stat('86%', 'düzgün', _seg(t, 0.04, 0.14)),
                _stat('24 dəq', 'bu gün', _seg(t, 0.08, 0.18)),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Bu həftə',
              style: ui(11.5, color: C.muted, weight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 62,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < bars.length; i++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Column(
                          children: [
                            // Sütun qalan hündürlüyün payını tutur — şriftin
                            // hündürlüyü dəyişsə də Column daşmır.
                            Expanded(
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: FractionallySizedBox(
                                  heightFactor: 0.04 + 0.96 * bars[i] * grow,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: i == 5
                                          ? C.accent
                                          : P.blue.withValues(alpha: 0.6),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const SizedBox.expand(),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(days[i], style: ui(9.5, color: C.faint)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Səhv etdiyi sözlər',
              style: ui(11.5, color: C.muted, weight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              textDirection: TextDirection.rtl,
              children: [
                for (var i = 0; i < words.length; i++)
                  Transform.scale(
                    scale: _seg(
                      t,
                      0.5 + 0.08 * i,
                      0.62 + 0.08 * i,
                      Curves.easeOutBack,
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: P.red.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: P.red.withValues(alpha: 0.35),
                        ),
                      ),
                      child: ArabicText(words[i], style: ar(15, color: C.text)),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    ],
  );
}

/// Lövhə sətri (sıra, ad, dərs, XP, bu gün oxuyubmu).
Widget _boardRow(
  int rank,
  String name,
  String sub,
  int xp, {
  bool me = false,
  bool today = true,
}) => Container(
  height: 40,
  padding: const EdgeInsets.symmetric(horizontal: 10),
  decoration: BoxDecoration(
    color: me ? P.gold.withValues(alpha: 0.12) : C.surface2,
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: me ? P.gold.withValues(alpha: 0.6) : C.border),
  ),
  child: Row(
    children: [
      SizedBox(
        width: 18,
        child: Text(
          '$rank',
          style: ui(
            12.5,
            color: rank == 1 ? P.gold : C.muted,
            weight: FontWeight.w800,
          ),
        ),
      ),
      Container(
        width: 7,
        height: 7,
        margin: const EdgeInsets.only(right: 8),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: today ? C.accent : C.border,
        ),
      ),
      Expanded(
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: name,
                style: ui(12.5, weight: FontWeight.w700),
              ),
              if (me)
                TextSpan(
                  text: '  SƏN',
                  style: ui(9.5, color: P.gold, weight: FontWeight.w800),
                ),
              TextSpan(
                text: '  $sub',
                style: ui(11, color: C.muted),
              ),
            ],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      Text(
        '$xp XP',
        style: ui(
          12,
          color: me ? P.gold : C.text,
          weight: FontWeight.w800,
        ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
      ),
    ],
  ),
);

/// Şagird: sinif lövhəsi — ümumi rəqəmlər, sonra sıralama; sənin XP-n artır və birinci olursan.
Widget _board(double t) {
  final xp = 290 + (60 * _seg(t, 0.45, 0.7)).round();
  final swap = _seg(t, 0.68, 0.84, Curves.easeInOutCubic);
  const step = 46.0;
  final today = 17 + (t >= 0.6 ? 1 : 0);
  Widget slot(double y, double p, Widget child) => Positioned(
    left: 0,
    right: 0,
    top: y,
    child: _appear(p, from: const Offset(24, 0), child),
  );
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const _Bar('7-A sinfi'),
      Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _stat('24', 'şagird', _seg(t, 0.0, 0.1)),
                _stat(
                  '$today',
                  'bu gün oxuyub',
                  _seg(t, 0.04, 0.14),
                  color: C.accent,
                ),
                _stat('6.2', 'orta dərs', _seg(t, 0.08, 0.18)),
              ],
            ),
            const SizedBox(height: 8),
            _appear(
              _seg(t, 0.1, 0.2),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: today / 24,
                  minHeight: 5,
                  backgroundColor: C.surface2,
                  color: C.accent,
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: step * 3,
              child: Stack(
                children: [
                  slot(
                    step * swap,
                    _seg(t, 0.16, 0.28),
                    _boardRow(swap < 0.5 ? 1 : 2, '@murad', 'Dərs 7', 340),
                  ),
                  slot(
                    step * (1 - swap),
                    _seg(t, 0.22, 0.34),
                    _boardRow(
                      swap < 0.5 ? 2 : 1,
                      '@aysel',
                      'Dərs 6',
                      xp,
                      me: true,
                    ),
                  ),
                  slot(
                    step * 2,
                    _seg(t, 0.28, 0.4),
                    _boardRow(3, '@leyla', 'Dərs 5', 210, today: false),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

/// Müəllim: sinif lövhəsini şagirdlərə açır; şagirdlərin nə görəcəyi görünür.
Widget _boardOn(double t) {
  final tap = _seg(t, 0.2, 0.36, Curves.linear);
  final on = _seg(t, 0.28, 0.4);
  final preview = _seg(t, 0.42, 0.56);
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const _Bar('7-A sinfi'),
      Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Box(
              border: on > 0.5 ? P.blue.withValues(alpha: 0.6) : null,
              child: Row(
                children: [
                  const Icon(
                    Icons.leaderboard_rounded,
                    color: P.blue,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sinif lövhəsi',
                          style: ui(13.5, weight: FontWeight.w700),
                        ),
                        Text(
                          'Şagirdlər sinfin statistikasını görür',
                          style: ui(11, color: C.muted),
                        ),
                      ],
                    ),
                  ),
                  _Touch(t: tap, child: _toggle(on)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _appear(
              preview,
              Text(
                'Hamı görür:',
                style: ui(12, color: C.muted, weight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                _stat('24', 'şagird', preview),
                _stat(
                  '18',
                  'bu gün oxuyub',
                  _seg(t, 0.46, 0.6),
                  color: C.accent,
                ),
                _stat('6.2', 'orta dərs', _seg(t, 0.5, 0.64)),
              ],
            ),
            const SizedBox(height: 12),
            _appear(
              _seg(t, 0.62, 0.76),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.how_to_reg_rounded, color: P.gold, size: 17),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Adlı sıralamada yalnız razılıq verənlər var — onlar da bir-birini görür',
                      style: ui(11.5, color: C.muted, height: 1.35),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            _appear(
              _seg(t, 0.7, 0.84),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.lock_rounded, color: C.accent, size: 17),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Səhvlər və sözlər yalnız səndə qalır',
                      style: ui(11.5, color: C.muted, height: 1.35),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
