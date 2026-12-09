import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// Animasiya köməkçiləri. Hamısı sistemin "Hərəkəti azalt" ayarına
/// (MediaQuery.disableAnimations) hörmət edir — o halda dərhal son vəziyyət.
bool reduceMotion(BuildContext context) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// Görünəndə bir dəfə aşağıdan yumşaq sürüşərək və aydınlaşaraq gəlir.
/// [delay] siyahıda pilləli (stagger) giriş üçündür.
class FadeSlideIn extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;
  final Offset from;
  const FadeSlideIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 380),
    this.from = const Offset(0, 0.18),
  });

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final Animation<double> _t = CurvedAnimation(
    parent: _c,
    curve: Curves.easeOutCubic,
  );
  Timer? _wait;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_c.status != AnimationStatus.dismissed) return;
    if (reduceMotion(context)) {
      _c.value = 1;
    } else if (widget.delay == Duration.zero) {
      _c.forward();
    } else {
      _wait ??= Timer(widget.delay, () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _wait?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _t,
    child: SlideTransition(
      position: Tween(begin: widget.from, end: Offset.zero).animate(_t),
      child: widget.child,
    ),
  );
}

/// [trigger] dəyişəndə üfüqi silkələnir (səhv cavab).
class Shake extends StatefulWidget {
  final Widget child;
  final Object? trigger;
  final bool enabled;
  const Shake({
    super.key,
    required this.child,
    required this.trigger,
    this.enabled = true,
  });

  @override
  State<Shake> createState() => _ShakeState();
}

class _ShakeState extends State<Shake> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  @override
  void didUpdateWidget(Shake old) {
    super.didUpdateWidget(old);
    if (widget.enabled &&
        widget.trigger != old.trigger &&
        widget.trigger != null &&
        !reduceMotion(context)) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (_, child) {
      final t = _c.value;
      final dx = sin(t * pi * 5) * 9 * (1 - t);
      return Transform.translate(offset: Offset(dx, 0), child: child);
    },
    child: widget.child,
  );
}

/// [trigger] dəyişəndə qısa "sıçrayış" (böyüyüb geri qayıdır).
class Pop extends StatefulWidget {
  final Widget child;
  final Object? trigger;
  final double scale;
  const Pop({
    super.key,
    required this.child,
    required this.trigger,
    this.scale = 1.06,
  });

  @override
  State<Pop> createState() => _PopState();
}

class _PopState extends State<Pop> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  );

  @override
  void didUpdateWidget(Pop old) {
    super.didUpdateWidget(old);
    if (widget.trigger != old.trigger &&
        widget.trigger != null &&
        !reduceMotion(context)) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (_, child) {
      final s = 1 + (widget.scale - 1) * sin(_c.value * pi);
      return Transform.scale(scale: s, child: child);
    },
    child: widget.child,
  );
}

/// İlk dəfə görünəndə 0-dan elastik böyüyür (nişan, kubok, ikon).
class PopIn extends StatelessWidget {
  final Widget child;
  final Duration duration;
  final Duration delay;
  const PopIn({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 650),
    this.delay = Duration.zero,
  });

  @override
  Widget build(BuildContext context) {
    if (reduceMotion(context)) return child;
    final total = duration + delay;
    final start = delay.inMilliseconds / total.inMilliseconds;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      builder: (_, v, child) {
        final t = start >= 1
            ? 1.0
            : ((v - start) / (1 - start)).clamp(0.0, 1.0);
        final s = Curves.elasticOut.transform(t);
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.scale(scale: s, child: child),
        );
      },
      child: child,
    );
  }
}

/// Daimi yumşaq "nəfəs" — diqqəti cari elementə çəkmək üçün.
class Breathe extends StatefulWidget {
  final Widget child;
  final double amount;
  final Duration period;
  const Breathe({
    super.key,
    required this.child,
    this.amount = 0.04,
    this.period = const Duration(milliseconds: 1600),
  });

  @override
  State<Breathe> createState() => _BreatheState();
}

class _BreatheState extends State<Breathe> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.period,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotion(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (_, child) => Transform.scale(
      scale: 1 + widget.amount * Curves.easeInOut.transform(_c.value),
      child: child,
    ),
    child: widget.child,
  );
}

/// Ədədi 0-dan (və ya [from]-dan) sayaraq göstərir.
class CountUp extends StatelessWidget {
  final int value;
  final int from;
  final String prefix, suffix;
  final TextStyle style;
  final Duration duration;
  const CountUp(
    this.value, {
    super.key,
    required this.style,
    this.from = 0,
    this.prefix = '',
    this.suffix = '',
    this.duration = const Duration(milliseconds: 900),
  });

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: from.toDouble(), end: value.toDouble()),
    duration: reduceMotion(context) ? Duration.zero : duration,
    curve: Curves.easeOutCubic,
    builder: (_, v, _) => Text('$prefix${v.round()}$suffix', style: style),
  );
}

/// Nəticə ekranı üçün yüngül konfetti (bir dəfə yağır, sonra itir).
class Confetti extends StatefulWidget {
  final List<Color> colors;
  final int count;
  const Confetti({super.key, required this.colors, this.count = 70});

  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );
  late final List<_Bit> _bits;

  @override
  void initState() {
    super.initState();
    final r = Random();
    _bits = [
      for (var i = 0; i < widget.count; i++)
        _Bit(
          x: r.nextDouble(),
          vx: (r.nextDouble() - 0.5) * 0.5,
          vy: 0.55 + r.nextDouble() * 0.6,
          spin: (r.nextDouble() - 0.5) * 14,
          size: 5 + r.nextDouble() * 6,
          delay: r.nextDouble() * 0.25,
          color: widget.colors[i % widget.colors.length],
          round: r.nextBool(),
        ),
    ];
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!reduceMotion(context) && _c.status == AnimationStatus.dismissed) {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _ConfettiPainter(_c, _bits),
      ),
    ),
  );
}

class _Bit {
  final double x, vx, vy, spin, size, delay;
  final Color color;
  final bool round;
  const _Bit({
    required this.x,
    required this.vx,
    required this.vy,
    required this.spin,
    required this.size,
    required this.delay,
    required this.color,
    required this.round,
  });
}

class _ConfettiPainter extends CustomPainter {
  final Animation<double> a;
  final List<_Bit> bits;
  _ConfettiPainter(this.a, this.bits) : super(repaint: a);

  @override
  void paint(Canvas canvas, Size s) {
    if (a.value == 0 || a.value == 1) return;
    final p = Paint();
    for (final b in bits) {
      final t = ((a.value - b.delay) / (1 - b.delay)).clamp(0.0, 1.0);
      if (t <= 0) continue;
      final x = (b.x + b.vx * t) * s.width;
      // Yuxarıdan başlayır, cazibə ilə sürətlənir.
      final y = -20 + (b.vy * t + 0.6 * t * t) * s.height;
      p.color = b.color.withValues(alpha: (1 - t * t).clamp(0.0, 1.0));
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(b.spin * t);
      if (b.round) {
        canvas.drawCircle(Offset.zero, b.size / 2, p);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: b.size,
              height: b.size * 0.5,
            ),
            const Radius.circular(1.5),
          ),
          p,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter o) => false;
}
