import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../data/account/account_service.dart';
import '../data/app_state.dart';
import '../data/demo_data.dart';
import '../theme.dart';
import '../widgets/activity_chart.dart';
import '../widgets/common.dart';
import '../widgets/mistake_words.dart';
import '../widgets/reminder_ui.dart';
import '../widgets/audio_pack_ui.dart';
import '../widgets/update_ui.dart';
import 'account_screen.dart';
import 'exercise_screen.dart';
import 'social_screen.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final cov = appState.coverage;
        final target = coverageTarget(cov);
        final done = appState.lessonScores.length;
        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              Text('İrəliləyiş', style: ui(28, weight: FontWeight.w700)),
              const SizedBox(height: 20),
              Panel(
                padding: const EdgeInsets.all(20),
                borderColor: C.gold.withValues(alpha: 0.25),
                child: Row(
                  children: [
                    SizedBox(
                      width: 112,
                      height: 112,
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(end: cov),
                        duration: const Duration(milliseconds: 900),
                        builder: (_, v, _) => CustomPaint(
                          // Dairə növbəti hədəfə qədər olan yoldur.
                          painter: _Ring(
                            max(v / (target ?? 1), v > 0 ? 0.02 : 0),
                          ),
                          child: Center(
                            child: Text(
                              '${(v * 100).toStringAsFixed(1)}%',
                              style: ui(
                                20,
                                weight: FontWeight.w700,
                                color: C.gold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Quran əhatəsi',
                            style: ui(16, weight: FontWeight.w600),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Tanıdığın sözlər Quranda ${_fmt(appState.learnedQuranOccurrences)} dəfə keçir (cəmi ${_fmt(quranTotalWords)} söz).',
                            style: ui(13, color: C.muted, height: 1.5),
                          ),
                          const SizedBox(height: 8),
                          if (target != null)
                            Text(
                              'Növbəti hədəf: ${(target * 100).round()}%',
                              style: ui(12, color: C.gold),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _Stat(
                      '$done/${lessons.length}',
                      'Dərs',
                      Icons.menu_book_rounded,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _Stat(
                      '${appState.learned.length}',
                      'Söz',
                      Icons.translate_rounded,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _Stat(
                      '${appState.streak}',
                      'Gün ardıcıl',
                      Icons.local_fire_department_rounded,
                    ),
                  ),
                ],
              ),
              const _AccountTiles(),
              const SizedBox(height: 28),
              const SectionLabel('Bu həftə · tapşırıq'),
              Panel(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ActivityBars(
                      days: appState.dailyActivity,
                      end: DateTime.now(),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Bu gün: ${activityLine(appState.todayActivity)}',
                      style: ui(13, color: C.muted),
                    ),
                    const SizedBox(height: 8),
                    const ActivityLegend(),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              SectionLabel(
                appState.learned.isEmpty
                    ? 'Öyrənilən sözlər'
                    : 'Öyrənilən sözlər · ${appState.learned.length}',
              ),
              if (appState.learned.isEmpty)
                Text(
                  'Dərs bitirəndən sonra sözlər burada görünəcək.',
                  style: ui(14, color: C.muted),
                )
              else
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final v in appState.learned)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: C.surface,
                            border: Border.all(color: C.border),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: ArabicText(v.ar, style: ar(20)),
                        ),
                    ],
                  ),
                ),
              if (appState.mistakes.isNotEmpty) ...[
                const SizedBox(height: 28),
                const SectionLabel('Səhv etdiyin sözlər'),
                for (final l in appState.lessonsWithMistakes) ...[
                  Panel(
                    borderColor: C.danger.withValues(alpha: 0.35),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Text(
                              lessonLabel(l),
                              style: ui(15, weight: FontWeight.w700),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${appState.mistakesFor(l).length} sual',
                              style: ui(13, color: C.muted),
                            ),
                            const Spacer(),
                            TextButton(
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      ExerciseScreen(lesson: l, practice: true),
                                ),
                              ),
                              child: Text(
                                'Düzəlt',
                                style: ui(
                                  14,
                                  color: C.danger,
                                  weight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        WordGlossList(appState.mistakeWords(l)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
              const SizedBox(height: 28),
              Panel(
                child: Row(
                  children: [
                    const Icon(
                      Icons.sports_esports_rounded,
                      color: C.muted,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Oyunvari görünüş',
                            style: ui(15, weight: FontWeight.w500),
                          ),
                          Text(
                            'Dərs yolu, XP, ürəklər, 3D düymələr',
                            style: ui(12, color: C.muted),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: appState.playful,
                      activeTrackColor: C.accent,
                      onChanged: appState.setPlayful,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              if (appState.isTeacher) ...[
                Panel(
                  child: Row(
                    children: [
                      Icon(
                        Icons.co_present_rounded,
                        color: appState.teacherMode ? P.blue : C.muted,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Müəllim baxışı',
                              style: ui(15, weight: FontWeight.w500),
                            ),
                            Text(
                              'Bütün dərslər və səviyyələr açıq, ürək itmir',
                              style: ui(12, color: C.muted),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        key: const Key('teacher-mode-switch'),
                        value: appState.teacherMode,
                        activeTrackColor: P.blue,
                        onChanged: appState.setTeacherMode,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
              const ReminderTile(),
              const SizedBox(height: 10),
              const UpdateTile(),
              const AudioPackTile(),
              Panel(
                onTap: () => _showAbout(context),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      color: C.muted,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Haqqında və mənbələr',
                        style: ui(15, weight: FontWeight.w500),
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: C.faint),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Panel(
                onTap: () => _confirmReset(context),
                child: Row(
                  children: [
                    const Icon(
                      Icons.restart_alt_rounded,
                      color: C.danger,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Proqresi sıfırla',
                        style: ui(15, color: C.danger, weight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  static Future<void> _confirmReset(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: C.surface,
        title: Text(
          'Proqres sıfırlansın?',
          style: ui(18, weight: FontWeight.w700),
        ),
        content: Text(
          'Dərslər, XP, ürəklər və seriya başlanğıc vəziyyətinə qayıdacaq. Bunu geri qaytarmaq olmur.',
          style: ui(14, color: C.muted, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text('Ləğv et', style: ui(14, color: C.muted)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(
              'Sıfırla',
              style: ui(14, color: C.danger, weight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
    if (ok == true) await appState.reset();
  }

  static String _fmt(int n) {
    final s = n.toString();
    final b = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write(' ');
      b.write(s[i]);
    }
    return b.toString();
  }

  void _showAbout(BuildContext context) {
    const sources = [
      ('Quran mətni', 'Tanzil.net — CC BY 3.0, dəyişdirilmədən'),
      ('Quran tərcüməsi', 'Mürşüd Yusifoğlu (AnaMuslim)'),
      ('Sözbəsöz məna', 'AnaMuslim — azərbaycanca sözbəsöz'),
      (
        'Morfologiya, söz sayları',
        'Quranic Arabic Corpus (corpus.quran.com) — GPL',
      ),
      ('Ayə qiraəti', 'Abdullah Basfar — EveryAyah.com'),
      ('Söz-söz səs', 'Quran.com'),
      ('Dərs audiosu', 'Google Cloud Text-to-Speech — sintetik səs'),
      ('Şriftlər', 'Noto Naskh Arabic, Amiri Quran — OFL'),
      ('Metod', 'Mədinə metodu ardıcıllığı; cümlələr orijinaldır'),
    ];
    showModalBottomSheet(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const LisanyMark(size: 52),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Lisany', style: ui(20, weight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text(
                        'Pulsuz və reklamsız · sədəqə-cariyə',
                        style: ui(13, color: C.accent),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            for (final s in sources)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 130,
                      child: Text(s.$1, style: ui(13, color: C.muted)),
                    ),
                    Expanded(child: Text(s.$2, style: ui(13))),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Hesab + reytinq. Backend qoşulmayıbsa (build-də URL yoxdur) heç nə göstərmir.
class _AccountTiles extends StatelessWidget {
  const _AccountTiles();

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: accountService,
    builder: (context, _) {
      final a = accountService;
      if (!a.supported) return const SizedBox.shrink();
      final name = a.profile.username;
      final (String title, String sub, Color subColor) = !a.signedIn
          ? (
              'Hesab',
              a.sessionRevoked
                  ? 'Bu telefon hesabdan çıxarıldı — yenidən daxil ol'
                  : 'İrəliləyişi başqa telefona keçir, dostlarla bölüş',
              a.sessionRevoked ? C.gold : C.muted,
            )
          : (
              name != null ? '@$name' : 'Hesab',
              switch (a.status) {
                SyncStatus.offline => 'İnternet yoxdur — sonra sinxronlanacaq',
                SyncStatus.error => 'Sinxron alınmadı',
                SyncStatus.syncing => 'Sinxronlanır…',
                SyncStatus.idle => 'İrəliləyiş hesabda şifrəli saxlanır',
                SyncStatus.locked => 'Parolunu yaz — irəliləyiş şifrəlidir, bu telefonda açılmayıb',
              },
              switch (a.status) {
                SyncStatus.offline || SyncStatus.locked => C.gold,
                SyncStatus.error => C.danger,
                _ => C.muted,
              },
            );
      return Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Row(
          children: [
            Expanded(
              child: Panel(
                onTap: () => AccountScreen.open(context),
                child: Row(
                  children: [
                    Icon(
                      a.signedIn
                          ? Icons.cloud_done_rounded
                          : Icons.person_outline_rounded,
                      color: a.signedIn ? C.accent : C.muted,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            overflow: TextOverflow.ellipsis,
                            style: ui(15, weight: FontWeight.w600),
                          ),
                          Text(
                            sub,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: ui(12, color: subColor),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Panel(
              onTap: () => SocialScreen.open(context),
              child: Column(
                children: [
                  const Icon(
                    Icons.leaderboard_rounded,
                    color: C.gold,
                    size: 22,
                  ),
                  const SizedBox(height: 2),
                  Text('Reytinq', style: ui(11, color: C.muted)),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _Stat extends StatelessWidget {
  final String value, label;
  final IconData icon;
  const _Stat(this.value, this.label, this.icon);
  @override
  Widget build(BuildContext context) => Panel(
    padding: const EdgeInsets.all(14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: C.muted),
        const SizedBox(height: 10),
        Text(value, style: ui(20, weight: FontWeight.w700)),
        Text(label, style: ui(12, color: C.muted)),
      ],
    ),
  );
}

/// Quran əhatəsinin cari dəyərdən böyük ilk mərhələsi (0..1); 100%-də `null`.
double? coverageTarget(double cov) {
  const steps = [0.05, 0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1.0];
  for (final s in steps) {
    if (cov < s) return s;
  }
  return null;
}

class _Ring extends CustomPainter {
  final double v; // 0..1
  _Ring(this.v);
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 6;
    final bg = Paint()
      ..color = C.surface2
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8;
    final fg = Paint()
      ..color = C.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(c, r, bg);
    if (v > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r),
        -pi / 2,
        2 * pi * min(v, 1),
        false,
        fg,
      );
    }
  }

  @override
  bool shouldRepaint(_Ring old) => old.v != v;
}
