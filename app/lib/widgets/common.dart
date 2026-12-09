import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../data/audio.dart';
import '../theme.dart';

/// Lisany nişanı (لساني + qələm ucu, şəffaf fon). Mənbə: content/branding/lisany_icon.svg,
/// PNG `content/tools/build_brand_icons.py` ilə yaranır — onu əl ilə redaktə etmə.
class LisanyMark extends StatelessWidget {
  final double size;
  const LisanyMark({super.key, required this.size});

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/branding/lisany_mark.png',
    width: size,
    height: size,
    filterQuality: FilterQuality.medium,
    semanticLabel: 'Lisany',
  );
}

class Panel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color borderColor;
  final VoidCallback? onTap;
  const Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.color = C.surface,
    this.borderColor = C.border,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(R.card);
    // Standart kart: yuxarıdan bir az işıqlı qradiyent + yumşaq kölgə.
    final plain = color == C.surface;
    final card = DecoratedBox(
      decoration: BoxDecoration(borderRadius: r, boxShadow: softShadow(0.6)),
      child: Material(
        color: plain ? Colors.transparent : color,
        shape: RoundedRectangleBorder(
          borderRadius: r,
          side: BorderSide(color: borderColor),
        ),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: plain
              ? const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [C.surfaceHi, C.surface],
                  ),
                )
              : null,
          child: InkWell(
            onTap: onTap,
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
    return onTap == null ? card : PressScale(child: card);
  }
}

/// Basılı saxlayanda bir az kiçilir — toxunuşun "hiss olunması" üçün.
class PressScale extends StatefulWidget {
  final Widget child;
  final double scale;
  const PressScale({super.key, required this.child, this.scale = 0.97});
  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _down = false;
  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) => _set(true),
    onPointerUp: (_) => _set(false),
    onPointerCancel: (_) => _set(false),
    child: AnimatedScale(
      scale: _down ? widget.scale : 1,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOut,
      child: widget.child,
    ),
  );
}

class ArabicText extends StatelessWidget {
  final String text;
  final TextStyle style;
  final TextAlign align;
  const ArabicText(
    this.text, {
    super.key,
    required this.style,
    this.align = TextAlign.right,
  });

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: style,
    textAlign: align,
    textDirection: TextDirection.rtl,
  );
}

class SectionLabel extends StatelessWidget {
  final String text;
  const SectionLabel(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(
      azUpper(text),
      style: ui(
        12,
        color: C.muted,
        weight: FontWeight.w700,
      ).copyWith(letterSpacing: 1.4),
    ),
  );
}

class Pill extends StatelessWidget {
  final String text;
  final IconData? icon;
  final Color color;
  const Pill(this.text, {super.key, this.icon, this.color = C.muted});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(99),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
        ],
        Text(
          text,
          style: ui(12, color: color, weight: FontWeight.w600),
        ),
      ],
    ),
  );
}

/// Audio düyməsi. [asset] verilibsə real səs oxunur (Quran qiraəti);
/// verilməyibsə (dərs cümlələri — səs hələ yoxdur) yalnız animasiya göstərilir.
class PlayButton extends StatefulWidget {
  final double size;
  final Color color;
  final double speed;
  final String? asset;
  const PlayButton({
    super.key,
    this.size = 36,
    this.color = C.accent,
    this.speed = 1.0,
    this.asset,
  });
  @override
  State<PlayButton> createState() => _PlayButtonState();
}

class _PlayButtonState extends State<PlayButton> {
  bool _fake = false;
  Timer? _t;

  void _play() {
    if (widget.asset case final a?) {
      AppAudio.instance.toggle(a, speed: widget.speed);
      return;
    }
    _t?.cancel();
    setState(() => _fake = true);
    _t = Timer(Duration(milliseconds: (1400 / widget.speed).round()), () {
      if (mounted) setState(() => _fake = false);
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    return ValueListenableBuilder<String?>(
      valueListenable: AppAudio.instance.playing,
      builder: (context, now, _) {
        final playing = _fake || (widget.asset != null && now == widget.asset);
        return GestureDetector(
          onTap: _play,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: s,
            height: s,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: widget.color.withValues(alpha: playing ? 0.25 : 0.12),
            ),
            child: Icon(
              playing ? Icons.graphic_eq_rounded : Icons.play_arrow_rounded,
              size: s * 0.55,
              color: widget.color,
            ),
          ),
        );
      },
    );
  }
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final Color textColor;
  const PrimaryButton(
    this.label, {
    super.key,
    this.onPressed,
    this.color = C.accent,
    this.textColor = C.onAccent,
  });

  @override
  Widget build(BuildContext context) {
    if (appState.playful) {
      final on = onPressed != null;
      return SizedBox(
        width: double.infinity,
        child: Chunky(
          onTap: onPressed,
          color: on ? color : C.surface2,
          shadow: on ? darken(color) : const Color(0xFF15171A),
          padding: const EdgeInsets.symmetric(vertical: 18),
          radius: const BorderRadius.all(Radius.circular(R.tile)),
          child: Center(
            child: Text(
              azUpper(label),
              style: ui(
                16,
                color: on ? textColor : C.faint,
                weight: FontWeight.w800,
              ).copyWith(letterSpacing: 0.8),
            ),
          ),
        ),
      );
    }
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: color,
          foregroundColor: textColor,
          disabledBackgroundColor: C.surface2,
          disabledForegroundColor: C.faint,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(R.tile),
          ),
          textStyle: ui(17, weight: FontWeight.w600),
        ),
        child: Text(label),
      ),
    );
  }
}

Color darken(Color c, [double amount = 0.16]) {
  final h = HSLColor.fromColor(c);
  return h.withLightness((h.lightness - amount).clamp(0.0, 1.0)).toColor();
}

Color lighten(Color c, [double amount = 0.08]) {
  final h = HSLColor.fromColor(c);
  return h.withLightness((h.lightness + amount).clamp(0.0, 1.0)).toColor();
}

/// Qeyri-şəffaf "tint": rəngi fonun üstündə qarışdırır (3D düymədə kölgə görünməsin deyə).
Color tint(Color c, [double alpha = 0.14]) =>
    Color.alphaBlend(c.withValues(alpha: alpha), C.bg);

/// Oyunvari 3D düymə: alt kənarda "qalınlıq" var, basanda aşağı enir.
class Chunky extends StatefulWidget {
  final Widget child;
  final Color color;
  final Color? shadow;
  final Color? border;
  final VoidCallback? onTap;
  final double depth;
  final BorderRadius radius;
  final EdgeInsetsGeometry padding;
  const Chunky({
    super.key,
    required this.child,
    required this.color,
    this.shadow,
    this.border,
    this.onTap,
    this.depth = 4,
    this.radius = const BorderRadius.all(Radius.circular(16)),
    this.padding = const EdgeInsets.all(14),
  });

  @override
  State<Chunky> createState() => _ChunkyState();
}

class _ChunkyState extends State<Chunky> {
  bool _down = false;

  void _set(bool v) {
    if (widget.onTap != null && _down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.depth;
    final pressed = _down && widget.onTap != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      onTap: widget.onTap == null
          ? null
          : () {
              HapticFeedback.selectionClick();
              widget.onTap!();
            },
      child: AnimatedPadding(
        duration: const Duration(milliseconds: 70),
        curve: Curves.easeOut,
        padding: EdgeInsets.only(top: pressed ? d : 0),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 70),
          curve: Curves.easeOut,
          padding: EdgeInsets.only(bottom: pressed ? 0 : d),
          decoration: BoxDecoration(
            color: widget.shadow ?? darken(widget.color),
            borderRadius: widget.radius,
          ),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            padding: widget.padding,
            decoration: BoxDecoration(
              color: widget.color,
              // Üst kənarda zərif işıq — səth düz rəngdən canlı görünür.
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [lighten(widget.color, 0.035), widget.color],
              ),
              borderRadius: widget.radius,
              border: widget.border == null
                  ? null
                  : Border.all(color: widget.border!, width: 2),
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// Oyunvari rejimin əlavə rəngləri.
class P {
  static const green = Color(0xFF4CC38A);
  static const blue = Color(0xFF4FA3F7);
  static const purple = Color(0xFFA78BFA);
  static const orange = Color(0xFFFF9F43);
  static const red = Color(0xFFF06A6A);
  static const gold = Color(0xFFF2B84B);
  static const locked = Color(0xFF2A2E33);
}

/// "Səhv bildir" — real app-da Supabase content_reports cədvəlinə düşür.
void showReportSheet(BuildContext context, String contentRef) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        MediaQuery.of(ctx).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Səhv bildir', style: ui(18, weight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(contentRef, style: ui(12, color: C.muted)),
          const SizedBox(height: 16),
          TextField(
            maxLines: 3,
            maxLength: 1000,
            style: ui(15),
            decoration: InputDecoration(
              hintText: 'Hərəkə, tərcümə və ya səs səhvini qısaca yaz…',
              hintStyle: ui(14, color: C.faint),
              filled: true,
              fillColor: C.surface2,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 8),
          PrimaryButton(
            'Göndər',
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Təşəkkürlər! Bildiriş qeydə alındı.'),
                ),
              );
            },
          ),
        ],
      ),
    ),
  );
}

/// Dialoqun controller-lərini dialoqla birlikdə silir.
///
/// `await showDialog(...); ctl.dispose();` YAZMA: `showDialog` pop anında qayıdır, bağlanma
/// animasiyası isə hələ gedir və sahə silinmiş controller ilə yenidən qurulur (debug-da
/// `_dependents.isEmpty` qırmızı ekranı — hesabı siləndə çıxırdı). Bu widget route tam
/// çıxanda dispose olunur.
class DisposeWith extends StatefulWidget {
  final List<ChangeNotifier> notifiers;
  final Widget child;
  const DisposeWith(this.notifiers, {super.key, required this.child});

  @override
  State<DisposeWith> createState() => _DisposeWithState();
}

class _DisposeWithState extends State<DisposeWith> {
  @override
  void dispose() {
    for (final n in widget.notifiers) {
      n.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
