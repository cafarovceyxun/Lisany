import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/account/account_service.dart';
import '../data/app_state.dart';
import '../data/reminders.dart';
import '../theme.dart';
import '../widgets/class_demo.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';
import '../widgets/reminder_ui.dart';
import 'account_screen.dart';

/// İlk açılış: üstünlüklər → bildiriş icazəsi → hesab (istəyə bağlı) → müəllimsən? →
/// (bəli) müəllim modunun tanıtımı. Bitəndə [AppState.finishOnboarding].
///
/// Artıq edilmiş addım atlanır: xatırlatma açıqdırsa bildiriş, hesab yoxdursa (backend
/// URL-i verilməyib) və ya daxil olubsa hesab addımı göstərilmir.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

enum _Step { intro, notify, account, teacher, teacherMode, studentMode }

class _OnboardingScreenState extends State<OnboardingScreen> {
  _Step _step = _Step.intro;
  final _history = <_Step>[];

  bool get _showAccount => accountService.supported && !accountService.signedIn;

  /// Nöqtələr üçün: göstəriləcək addımlar (müəllim modu "müəllim" nöqtəsinə aiddir).
  List<_Step> get _dots => [
    _Step.intro,
    if (!dailyReminder.enabled || _history.contains(_Step.notify)) _Step.notify,
    if (_showAccount || _history.contains(_Step.account)) _Step.account,
    _Step.teacher,
  ];

  _Step? _after(_Step s) => switch (s) {
    _Step.intro =>
      !dailyReminder.enabled
          ? _Step.notify
          : _showAccount
          ? _Step.account
          : _Step.teacher,
    _Step.notify => _showAccount ? _Step.account : _Step.teacher,
    _Step.account => _Step.teacher,
    _Step.teacher => null,
    _Step.teacherMode => null,
    _Step.studentMode => null,
  };

  void _go(_Step? next) {
    if (next == null) return _finish();
    setState(() {
      _history.add(_step);
      _step = next;
    });
  }

  void _next() => _go(_after(_step));

  void _back() {
    if (_history.isEmpty) return;
    setState(() => _step = _history.removeLast());
  }

  void _finish({bool teacher = false}) {
    if (teacher) appState.setTeacherMode(true);
    appState.finishOnboarding();
  }

  Future<void> _askNotifications() async {
    await enableReminder(context);
    // Saat seçilmədisə (dialoq bağlandı) bu addımda qalırıq; icazə istənibsə — davam.
    if (!mounted) return;
    if (dailyReminder.enabled || dailyReminder.permissionDenied) _next();
  }

  Future<void> _openAccount() async {
    await AccountScreen.open(context);
    if (mounted && accountService.signedIn) _next();
  }

  Widget _page() => switch (_step) {
    _Step.intro => _IntroPage(onStart: _next),
    _Step.notify => _InfoPage(
      icon: Icons.notifications_active_rounded,
      color: C.accent,
      title: 'Hər gün xatırladaq?',
      body:
          'Seçdiyin saatda bir bildiriş gəlir — o gün dərs keçmisənsə, gəlmir. '
          'Başqa heç nə göndərmirik.',
      primary: 'Bildirişlərə icazə ver',
      onPrimary: _askNotifications,
      secondary: 'Sonra',
      onSecondary: _next,
    ),
    _Step.account => _InfoPage(
      icon: Icons.cloud_sync_rounded,
      color: P.blue,
      title: 'Hesab açmaq istəyirsən?',
      body:
          'İstəyə bağlıdır. Hesabla irəliləyişin başqa telefona keçir, dostlarınla '
          'bölüşə və müəllimin sinfinə qoşula bilərsən.\n\n'
          'E-poçt lazım deyil. İrəliləyiş telefonunda şifrələnib göndərilir — '
          'server onu oxuya bilmir. Hesabın varsa, orada daxil ol.',
      primary: 'Hesab aç',
      onPrimary: _openAccount,
      secondary: 'Hesabsız davam et',
      onSecondary: _next,
    ),
    _Step.teacher => _TeacherQuestion(
      onYes: () {
        appState.markTeacher();
        _go(_Step.teacherMode);
      },
      // Sinif (hesab backend-i) varsa şagirdə də sinif demosu; yoxsa birbaşa dərslərə.
      onNo: accountService.supported ? () => _go(_Step.studentMode) : _finish,
      classes: accountService.supported,
    ),
    _Step.teacherMode => _TeacherModePage(
      onActivate: () => _finish(teacher: true),
      onSkip: _finish,
    ),
    _Step.studentMode => _StudentPage(onStart: _finish),
  };

  @override
  Widget build(BuildContext context) {
    final dots = _dots;
    final at = dots.indexOf(switch (_step) {
      _Step.teacherMode || _Step.studentMode => _Step.teacher,
      final s => s,
    });
    final instant = reduceMotion(context);
    return PopScope(
      canPop: _history.isEmpty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        backgroundColor: C.bg,
        body: SafeArea(
          child: Column(
            children: [
              SizedBox(
                height: 52,
                width: double.infinity,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (_history.isNotEmpty)
                      Positioned(
                        left: 4,
                        child: IconButton(
                          key: const Key('onboarding-back'),
                          tooltip: 'Geri',
                          onPressed: _back,
                          icon: const Icon(
                            Icons.arrow_back_rounded,
                            color: C.muted,
                          ),
                        ),
                      ),
                    _Dots(count: dots.length, at: at),
                  ],
                ),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: instant
                      ? Duration.zero
                      : const Duration(milliseconds: 320),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, a) => FadeTransition(
                    opacity: a,
                    child: SlideTransition(
                      position: Tween(
                        begin: const Offset(0.06, 0),
                        end: Offset.zero,
                      ).animate(a),
                      child: child,
                    ),
                  ),
                  child: KeyedSubtree(key: ValueKey(_step), child: _page()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  final int count, at;
  const _Dots({required this.count, required this.at});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < count; i++)
        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: i == at ? 22 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: i <= at ? C.accent : C.surface2,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
    ],
  );
}

/// Addımın ortaq çərçivəsi: sürüşən məzmun + aşağıda bərkidilmiş düymələr.
class _Frame extends StatelessWidget {
  final List<Widget> children;
  final Widget primary;
  final Widget? secondary;
  const _Frame({required this.children, required this.primary, this.secondary});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Column(
          children: [
            primary,
            if (secondary != null) ...[const SizedBox(height: 6), secondary!],
          ],
        ),
      ),
    ],
  );
}

class _SecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  const _SecondaryButton(this.label, this.onPressed);

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    height: 48,
    child: TextButton(
      onPressed: onPressed,
      child: Text(
        label,
        style: ui(15, color: C.muted, weight: FontWeight.w600),
      ),
    ),
  );
}

// ---------------------------------------------------------------- 1. üstünlüklər

typedef _Perk = (IconData icon, String title, String sub);

const _perks = <_Perk>[
  (
    Icons.money_off_rounded,
    'Reklamsız və pulsuz',
    'Reklam, abunə və ödəniş yoxdur',
  ),
  (Icons.code_rounded, 'Açıq mənbəli', 'Kodu hər kəs görə və yoxlaya bilər'),
  (
    Icons.lock_rounded,
    'Verilərin şifrəlidir',
    'İrəliləyişini server də oxuya bilmir',
  ),
  (
    Icons.visibility_off_rounded,
    'Heç bir məlumat toplanmır',
    'İzləmə, analitika, reklam ID-si yoxdur',
  ),
];

class _IntroPage extends StatelessWidget {
  final VoidCallback onStart;
  const _IntroPage({required this.onStart});

  @override
  Widget build(BuildContext context) => _Frame(
    primary: PrimaryButton('Başla', onPressed: onStart),
    children: [
      const SizedBox(height: 8),
      const Center(child: PopIn(child: LisanyMark(size: 84))),
      const SizedBox(height: 14),
      FadeSlideIn(
        delay: const Duration(milliseconds: 120),
        child: Column(
          children: [
            Text('Lisany', style: ui(34, weight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(
              'Mədinə kitabları ilə ərəb dili',
              textAlign: TextAlign.center,
              style: ui(15, color: C.muted),
            ),
          ],
        ),
      ),
      const SizedBox(height: 28),
      const FadeSlideIn(
        delay: Duration(milliseconds: 260),
        child: _PerkHighlights(perks: _perks),
      ),
    ],
  );
}

/// Üstünlüklər siyahısı: düymə görünüşlü (3D) vurğu hər 2 saniyədən bir sürüşərək
/// növbəti bəndin arxasına keçir. Bəndə toxunanda vurğu ora keçir və sayğac yenidən başlayır.
class _PerkHighlights extends StatefulWidget {
  final List<_Perk> perks;
  const _PerkHighlights({required this.perks});

  /// Vurğu bu qədər vaxtdan bir növbəti bəndə keçir.
  static const every = Duration(seconds: 2);

  static const rowHeight = 68.0;
  static const gap = 10.0;
  static const depth = 4.0;

  @override
  State<_PerkHighlights> createState() => _PerkHighlightsState();
}

class _PerkHighlightsState extends State<_PerkHighlights> {
  int _active = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _restart();
  }

  void _restart() {
    _timer?.cancel();
    _timer = Timer.periodic(_PerkHighlights.every, (_) {
      if (mounted) {
        setState(() => _active = (_active + 1) % widget.perks.length);
      }
    });
  }

  void _pick(int i) {
    if (i == _active) return;
    HapticFeedback.selectionClick();
    setState(() => _active = i);
    _restart();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const h = _PerkHighlights.rowHeight, gap = _PerkHighlights.gap;
    const d = _PerkHighlights.depth;
    final n = widget.perks.length;
    final instant = reduceMotion(context);
    const move = Duration(milliseconds: 520);
    const radius = BorderRadius.all(Radius.circular(R.tile));
    return SizedBox(
      height: n * h + (n - 1) * gap + d,
      child: Stack(
        children: [
          // Sakit bəndlərin zəif fonu.
          for (var i = 0; i < n; i++)
            Positioned(
              top: i * (h + gap),
              left: 0,
              right: 0,
              height: h,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  color: C.surface,
                  borderRadius: radius,
                  border: Border.fromBorderSide(BorderSide(color: C.border)),
                ),
              ),
            ),
          // Sürüşən "düymə": alt kənarda qalınlıq, üstdə zərif işıq (Chunky kimi).
          AnimatedPositioned(
            key: const Key('perk-highlight'),
            duration: instant ? Duration.zero : move,
            curve: Curves.easeInOutBack,
            top: _active * (h + gap),
            left: 0,
            right: 0,
            height: h + d,
            child: IgnorePointer(
              child: Container(
                padding: const EdgeInsets.only(bottom: d),
                decoration: BoxDecoration(
                  color: darken(C.accent, 0.2),
                  borderRadius: radius,
                  boxShadow: [
                    BoxShadow(
                      color: C.accent.withValues(alpha: 0.28),
                      blurRadius: 18,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: radius,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [lighten(C.accent, 0.04), C.accent],
                    ),
                  ),
                ),
              ),
            ),
          ),
          for (var i = 0; i < n; i++)
            Positioned(
              top: i * (h + gap),
              left: 0,
              right: 0,
              height: h,
              child: _PerkRow(
                perk: widget.perks[i],
                active: i == _active,
                duration: instant ? Duration.zero : move,
                onTap: () => _pick(i),
              ),
            ),
        ],
      ),
    );
  }
}

class _PerkRow extends StatelessWidget {
  final _Perk perk;
  final bool active;
  final Duration duration;
  final VoidCallback onTap;
  const _PerkRow({
    required this.perk,
    required this.active,
    required this.duration,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final (icon, title, sub) = perk;
    final fg = active ? C.onAccent : C.text;
    return Semantics(
      button: false,
      label: '$title. $sub',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              AnimatedContainer(
                duration: duration,
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: active
                      ? C.onAccent.withValues(alpha: 0.12)
                      : C.accent.withValues(alpha: 0.12),
                ),
                child: TweenAnimationBuilder<Color?>(
                  tween: ColorTween(end: active ? C.onAccent : C.accent),
                  duration: duration,
                  builder: (_, c, _) => Icon(icon, size: 21, color: c),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnimatedDefaultTextStyle(
                      duration: duration,
                      style: ui(
                        14.5,
                        color: fg,
                        weight: FontWeight.w800,
                      ).copyWith(letterSpacing: 0.6),
                      child: Text(
                        azUpper(title),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(height: 2),
                    AnimatedDefaultTextStyle(
                      duration: duration,
                      style: ui(
                        12.5,
                        color: active
                            ? C.onAccent.withValues(alpha: 0.75)
                            : C.muted,
                      ),
                      child: Text(
                        sub,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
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
}

// ---------------------------------------------------------------- 2–3. bildiriş, hesab

class _InfoPage extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title, body, primary, secondary;
  final VoidCallback onPrimary, onSecondary;
  const _InfoPage({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.onSecondary,
  });

  @override
  Widget build(BuildContext context) => _Frame(
    primary: PrimaryButton(primary, onPressed: onPrimary),
    secondary: _SecondaryButton(secondary, onSecondary),
    children: [
      const SizedBox(height: 40),
      Center(child: PopIn(child: _BigIcon(icon, color))),
      const SizedBox(height: 28),
      Text(
        title,
        textAlign: TextAlign.center,
        style: ui(26, weight: FontWeight.w800),
      ),
      const SizedBox(height: 12),
      Text(
        body,
        textAlign: TextAlign.center,
        style: ui(15, color: C.muted, height: 1.5),
      ),
    ],
  );
}

class _BigIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  const _BigIcon(this.icon, this.color);

  @override
  Widget build(BuildContext context) => Breathe(
    child: Container(
      width: 104,
      height: 104,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.14),
        border: Border.all(color: color.withValues(alpha: 0.35), width: 2),
      ),
      child: Icon(icon, size: 50, color: color),
    ),
  );
}

// ---------------------------------------------------------------- 4. müəllimsən?

class _TeacherQuestion extends StatelessWidget {
  final VoidCallback onYes, onNo;

  /// Sinif imkanı var — «Xeyr» şagird demosuna aparır.
  final bool classes;
  const _TeacherQuestion({
    required this.onYes,
    required this.onNo,
    required this.classes,
  });

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 40),
        const Center(
          child: PopIn(child: _BigIcon(Icons.school_rounded, P.gold)),
        ),
        const SizedBox(height: 28),
        Text(
          'Müəllimsən?',
          textAlign: TextAlign.center,
          style: ui(26, weight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        Text(
          'Ərəb dili dərsi keçirsənsə, sənin üçün ayrıca rejim var.',
          textAlign: TextAlign.center,
          style: ui(15, color: C.muted, height: 1.5),
        ),
        const SizedBox(height: 32),
        FadeSlideIn(
          delay: const Duration(milliseconds: 100),
          child: _Choice(
            key: const Key('onboarding-teacher-yes'),
            icon: Icons.co_present_rounded,
            color: P.blue,
            title: 'Bəli, müəlliməm',
            sub: 'Müəllim modu ilə tanış ol',
            onTap: onYes,
          ),
        ),
        const SizedBox(height: 12),
        FadeSlideIn(
          delay: const Duration(milliseconds: 180),
          child: _Choice(
            key: const Key('onboarding-teacher-no'),
            icon: Icons.person_rounded,
            color: C.accent,
            title: 'Xeyr, öyrənirəm',
            sub: classes ? 'Sinfinlə birlikdə öyrən' : 'Birbaşa dərslərə keç',
            onTap: onNo,
          ),
        ),
      ],
    ),
  );
}

class _Choice extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title, sub;
  final VoidCallback onTap;
  const _Choice({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.sub,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Chunky(
    onTap: onTap,
    color: C.surface2,
    shadow: C.border,
    border: color.withValues(alpha: 0.55),
    radius: const BorderRadius.all(Radius.circular(R.tile)),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    child: Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withValues(alpha: 0.16),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: ui(16, weight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(sub, style: ui(13, color: C.muted)),
            ],
          ),
        ),
        const Icon(Icons.chevron_right_rounded, color: C.faint),
      ],
    ),
  );
}

// ---------------------------------------------------------------- 5. müəllim modu

class _TeacherModePage extends StatelessWidget {
  final VoidCallback onActivate, onSkip;
  const _TeacherModePage({required this.onActivate, required this.onSkip});

  @override
  Widget build(BuildContext context) {
    final rows = <(IconData, String, String)>[
      (
        Icons.lock_open_rounded,
        'Bütün dərslər açıqdır',
        'Sıra ilə keçmək məcburi deyil — istənilən dərsə, istənilən səviyyəyə gir.',
      ),
      (
        Icons.fact_check_rounded,
        'Bütün sualları və testləri incələ',
        'Bitirmədən baxıb çıxa bilərsən. İstəsən dərsləri adi qaydada da tamamla.',
      ),
      (
        Icons.favorite_rounded,
        'Ürək itmir',
        'Səhv cavab heç nəyi bağlamır — rahat yoxla.',
      ),
      if (accountService.supported)
        (
          Icons.groups_rounded,
          'Sinif yarat',
          'Şagirdlər kodla qoşulur, razılıqları ilə gündəlik işlərini və səhvlərini '
              'görürsən; istəsən sinif lövhəsini şagirdlərə də açarsan. '
              'Hesab lazımdır: Hesab → Müəllim modu.',
        ),
      (
        Icons.tune_rounded,
        'İstədiyin vaxt dəyiş',
        'İrəliləyiş → «Müəllim baxışı» açarı.',
      ),
    ];
    return _Frame(
      primary: PrimaryButton(
        'Müəllim modunu aktivləşdir',
        key: const Key('onboarding-teacher-activate'),
        onPressed: onActivate,
        color: P.blue,
        textColor: const Color(0xFF06121F),
      ),
      secondary: _SecondaryButton('İndi yox', onSkip),
      children: [
        // Sinif varsa (hesab backend-i qoşulub) əsas özəllik — sinif demosu — ikonun yerinə.
        if (!accountService.supported) ...[
          const SizedBox(height: 16),
          const Center(
            child: PopIn(child: _BigIcon(Icons.co_present_rounded, P.blue)),
          ),
          const SizedBox(height: 20),
        ] else
          const SizedBox(height: 4),
        Text(
          'Müəllim modu',
          textAlign: TextAlign.center,
          style: ui(26, weight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(
          accountService.supported
              ? 'Sinif yarat, şagirdlərin irəliləyişini izlə.'
              : 'Kursu şagird kimi keçmədən bütövlükdə gör.',
          textAlign: TextAlign.center,
          style: ui(15, color: C.muted),
        ),
        const SizedBox(height: 18),
        if (accountService.supported) ...[
          const FadeSlideIn(child: ClassDemo()),
          const SizedBox(height: 24),
        ],
        for (final (i, (icon, title, sub)) in rows.indexed)
          FadeSlideIn(
            delay: Duration(milliseconds: 80 + 70 * i),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: P.blue.withValues(alpha: 0.14),
                    ),
                    child: Icon(icon, color: P.blue, size: 19),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: ui(15, weight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text(sub, style: ui(13, color: C.muted, height: 1.4)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------- 5b. şagird: sinfinlə birlikdə

class _StudentPage extends StatelessWidget {
  final VoidCallback onStart;
  const _StudentPage({required this.onStart});

  @override
  Widget build(BuildContext context) {
    final rows = <(IconData, Color, String, String)>[
      (
        Icons.co_present_rounded,
        P.blue,
        'Müəllimin səninlə işləyir',
        'Səhv etdiyin sözləri görür və dərsdə onların üzərində dayanır.',
      ),
      (
        Icons.leaderboard_rounded,
        P.gold,
        'Sinfinlə birlikdə irəlilə',
        'Müəllim lövhəni açsa: bu gün kim oxuyub, sinfin ortası, sıralama.',
      ),
      (
        Icons.how_to_reg_rounded,
        C.accent,
        'Nəyi paylaşacağını özün seçirsən',
        'Sinif yoldaşların səni yalnız razı olsan görür — razı olmasan, sən də onların adını '
            'görmürsən. İstədiyin vaxt sinifdən ayrıla bilərsən.',
      ),
    ];
    return _Frame(
      primary: PrimaryButton(
        'Başla',
        key: const Key('onboarding-student-start'),
        onPressed: onStart,
      ),
      children: [
        const SizedBox(height: 4),
        Text(
          'Sinfinlə birlikdə',
          textAlign: TextAlign.center,
          style: ui(26, weight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(
          'Müəllimin kod versə, Hesab → «Sinfə qoşul».',
          textAlign: TextAlign.center,
          style: ui(15, color: C.muted),
        ),
        const SizedBox(height: 18),
        const FadeSlideIn(child: ClassDemo.student()),
        const SizedBox(height: 24),
        for (final (i, (icon, color, title, sub)) in rows.indexed)
          FadeSlideIn(
            delay: Duration(milliseconds: 80 + 70 * i),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color.withValues(alpha: 0.14),
                    ),
                    child: Icon(icon, color: color, size: 19),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: ui(15, weight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text(sub, style: ui(13, color: C.muted, height: 1.4)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
