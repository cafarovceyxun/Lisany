import 'dart:math';

import 'package:flutter/services.dart' show HapticFeedback;
import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../screens/path_units.dart';
import '../theme.dart';
import 'common.dart';
import 'motion.dart';

/// Bölmənin son dərsi bitəndə bir dəfə göstərilir: səkkizguşəli ulduz açılır,
/// ətrafına dalğalar yayılır və «مَا شَاءَ اللَّهُ، لَا قُوَّةَ إِلَّا بِاللَّهِ» yazılır.
///
/// Animasiya bir dəfə oynayır (dövr yoxdur — `pumpAndSettle` bitsin) və
/// «Hərəkəti azalt» ayarında dərhal son vəziyyətdə göstərilir.
class UnitCelebrationScreen extends StatefulWidget {
  final PathUnit unit;

  /// «Davam»dan sonra açılacaq ekran; null → əvvəlki ekrana qayıt.
  final WidgetBuilder? then;
  const UnitCelebrationScreen({super.key, required this.unit, this.then});

  static const mashallah = 'مَا شَاءَ اللَّهُ';
  static const laQuwwata = 'لَا قُوَّةَ إِلَّا بِاللَّهِ';

  @override
  State<UnitCelebrationScreen> createState() => _UnitCelebrationScreenState();
}

class _UnitCelebrationScreenState extends State<UnitCelebrationScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_c.status != AnimationStatus.dismissed) return;
    if (reduceMotion(context)) {
      _c.value = 1;
    } else {
      HapticFeedback.mediumImpact();
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// Animasiyanın [a]..[b] aralığındakı irəliləyişi (0..1, [curve] ilə).
  double _step(double a, double b, [Curve curve = Curves.easeOut]) =>
      curve.transform(((_c.value - a) / (b - a)).clamp(0.0, 1.0));

  /// Aşağıdan yumşaq sürüşərək və aydınlaşaraq gələn hissə.
  Widget _in(double a, double b, Widget child) => AnimatedBuilder(
    animation: _c,
    builder: (_, child) {
      final t = _step(a, b, Curves.easeOutCubic);
      return Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 18 * (1 - t)),
          child: child,
        ),
      );
    },
    child: child,
  );

  void _continue() {
    final then = widget.then;
    if (then == null) {
      Navigator.pop(context);
    } else {
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: then));
    }
  }

  @override
  Widget build(BuildContext context) {
    final u = widget.unit;
    final glow = Color.lerp(P.gold, u.color, 0.35)!;
    return Scaffold(
      body: Stack(
        children: [
          // Fonda bölmənin rəngində yumşaq işıq.
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _c,
              builder: (_, _) => DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -0.38),
                    radius: 0.95,
                    colors: [
                      glow.withValues(alpha: 0.22 * _step(0, 0.5)),
                      C.bg,
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Spacer(),
                  SizedBox(
                    height: 210,
                    child: AnimatedBuilder(
                      animation: _c,
                      builder: (_, _) => CustomPaint(
                        painter: _StarPainter(
                          t: _c.value,
                          grow: _step(0, 0.4, Curves.elasticOut),
                          color: P.gold,
                          accent: u.color,
                        ),
                        child: Center(
                          child: Opacity(
                            opacity: _step(0.15, 0.4),
                            child: Icon(
                              Icons.verified_rounded,
                              size: 54,
                              color: Colors.white.withValues(alpha: 0.95),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _in(
                    0.22,
                    0.5,
                    ArabicText(
                      UnitCelebrationScreen.mashallah,
                      style: ar(46, color: P.gold, weight: FontWeight.w700),
                      align: TextAlign.center,
                    ),
                  ),
                  _in(
                    0.36,
                    0.62,
                    ArabicText(
                      UnitCelebrationScreen.laQuwwata,
                      style: ar(30, weight: FontWeight.w600),
                      align: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _in(
                    0.5,
                    0.74,
                    Column(
                      children: [
                        Text(
                          'Maşallah! Lə quvvətə illə billəh.',
                          textAlign: TextAlign.center,
                          style: ui(17, weight: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Allahın dilədiyi oldu; qüvvət yalnız Allahdandır.',
                          textAlign: TextAlign.center,
                          style: ui(13, color: C.muted, height: 1.4),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  _in(
                    0.62,
                    0.86,
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: tint(u.color, 0.16),
                          borderRadius: BorderRadius.circular(R.chip),
                          border: Border.all(
                            color: u.color.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              azUpper('${u.label} tamamlandı'),
                              textAlign: TextAlign.center,
                              style: ui(
                                12,
                                color: u.color,
                                weight: FontWeight.w800,
                              ).copyWith(letterSpacing: 1),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              u.title,
                              textAlign: TextAlign.center,
                              style: ui(15, weight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const Spacer(flex: 2),
                  _in(
                    0.72,
                    0.95,
                    PrimaryButton('Davam', color: P.gold, onPressed: _continue),
                  ),
                ],
              ),
            ),
          ),
          if (appState.playful)
            Positioned.fill(
              child: Confetti(
                count: 90,
                colors: [P.gold, u.color, P.green, Colors.white],
              ),
            ),
        ],
      ),
    );
  }
}

/// Səkkizguşəli ulduz (iki üst-üstə kvadrat), açılarkən 45° fırlanır;
/// ətrafına üç dalğa yayılır.
class _StarPainter extends CustomPainter {
  final double t, grow;
  final Color color, accent;
  const _StarPainter({
    required this.t,
    required this.grow,
    required this.color,
    required this.accent,
  });

  @override
  void paint(Canvas canvas, Size s) {
    final c = s.center(Offset.zero);
    final r = s.shortestSide * 0.34;

    // Dalğalar.
    for (var i = 0; i < 3; i++) {
      final p = ((t - 0.12 - i * 0.12) / 0.55).clamp(0.0, 1.0);
      if (p <= 0 || p >= 1) continue;
      canvas.drawCircle(
        c,
        r * (0.8 + p * 0.9),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3 * (1 - p)
          ..color = (i.isEven ? color : accent).withValues(
            alpha: 0.55 * (1 - p),
          ),
      );
    }
    if (grow <= 0) return;

    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.scale(grow);
    canvas.rotate(
      pi / 4 * Curves.easeOutCubic.transform(t.clamp(0, 0.6) / 0.6),
    );

    final star = Path();
    for (var i = 0; i < 16; i++) {
      final a = -pi / 2 + i * pi / 8;
      final rr = i.isEven ? r : r * 0.8;
      final o = Offset(cos(a) * rr, sin(a) * rr);
      i == 0 ? star.moveTo(o.dx, o.dy) : star.lineTo(o.dx, o.dy);
    }
    star.close();

    canvas.drawShadow(star, color.withValues(alpha: 0.6), 14, false);
    canvas.drawPath(
      star,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color, Color.lerp(color, accent, 0.55)!],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: r)),
    );
    // İçəridəki iki kvadratın xətti — ۞ naxışı.
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = Colors.white.withValues(alpha: 0.35);
    final sq = r * 0.62;
    for (final rot in [0.0, pi / 4]) {
      canvas.save();
      canvas.rotate(rot);
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset.zero,
          width: sq * 2,
          height: sq * 2,
        ).deflate(sq * 0.29),
        line,
      );
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_StarPainter o) => o.t != t || o.grow != grow;
}
