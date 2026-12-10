import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../theme.dart';
import 'common.dart';
import 'motion.dart';

// Təmrin ekranlarının ortaq hissələri (dərs təmrinləri və Quran məşqi).

enum OptState { idle, selected, right, wrong, dim }

class OptionTile extends StatelessWidget {
  final Widget child;
  final OptState state;
  final VoidCallback? onTap;

  /// Sıradakı yeri — pilləli giriş animasiyası üçün.
  final int index;

  /// Sol tərəfdə nömrə nişanı (Azərbaycanca variantlar).
  final String? badge;

  /// Ərəbcə variant: hündür, ortalanmış kart.
  final bool tall;
  const OptionTile({
    super.key,
    required this.child,
    required this.state,
    this.onTap,
    this.index = 0,
    this.badge,
    this.tall = false,
  });

  @override
  Widget build(BuildContext context) {
    final fun = appState.playful;
    final c = switch (state) {
      OptState.selected => fun ? P.blue : C.accent,
      OptState.right => fun ? P.green : C.accent,
      OptState.wrong => fun ? P.red : C.danger,
      _ => C.border,
    };
    final active = c != C.border;
    final content = ConstrainedBox(
      constraints: BoxConstraints(minHeight: tall ? 76 : 40),
      child: badge == null
          ? Center(child: child)
          : Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: active ? c : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: active ? c : C.border, width: 2),
                  ),
                  child: state == OptState.right
                      ? const Icon(
                          Icons.check_rounded,
                          size: 18,
                          color: Colors.white,
                        )
                      : state == OptState.wrong
                      ? const Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: Colors.white,
                        )
                      : Text(
                          badge!,
                          style: ui(
                            14,
                            color: active ? Colors.white : C.muted,
                            weight: FontWeight.w800,
                          ),
                        ),
                ),
                const SizedBox(width: 14),
                Expanded(child: child),
              ],
            ),
    );
    final pad = EdgeInsets.symmetric(
      vertical: tall ? 10 : 14,
      horizontal: badge == null ? 12 : 14,
    );
    final Widget tile = fun
        ? Chunky(
            onTap: onTap,
            color: active ? tint(c, 0.16) : C.surface,
            border: c,
            shadow: c,
            radius: const BorderRadius.all(Radius.circular(R.tile)),
            padding: pad,
            child: content,
          )
        : Panel(
            onTap: onTap,
            color: active ? c.withValues(alpha: 0.12) : C.surface,
            borderColor: c,
            padding: pad,
            child: content,
          );
    return FadeSlideIn(
      delay: Duration(milliseconds: 90 + 60 * index),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 220),
        opacity: state == OptState.dim ? 0.4 : 1,
        child: Shake(
          trigger: state == OptState.wrong ? state : null,
          child: Pop(
            trigger: state == OptState.selected || state == OptState.right
                ? state
                : null,
            scale: state == OptState.right ? 1.05 : 1.025,
            child: tile,
          ),
        ),
      ),
    );
  }
}

/// Üst irəliləyiş zolağı: yumşaq dolur, üstündə parıltı xətti var.
class QuizProgressBar extends StatelessWidget {
  final double value;

  /// Zolağın rəngi (təkrarda narıncı); verilməyibsə üsluba görə yaşıl.
  final Color? color;
  const QuizProgressBar(this.value, {super.key, this.color});

  @override
  Widget build(BuildContext context) {
    final fun = appState.playful;
    final h = fun ? 18.0 : 8.0;
    final color = this.color ?? (fun ? P.green : C.accent);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: value.clamp(0.0, 1.0)),
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutCubic,
      builder: (_, v, _) => Container(
        height: h,
        decoration: BoxDecoration(
          color: C.surface2,
          borderRadius: BorderRadius.circular(99),
        ),
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: v,
          heightFactor: 1,
          child: v <= 0
              ? null
              : Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(99),
                    gradient: LinearGradient(
                      colors: [darken(color, 0.06), color],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: 0.35),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  alignment: Alignment.topCenter,
                  padding: EdgeInsets.fromLTRB(h * 0.5, h * 0.22, h * 0.5, 0),
                  child: fun
                      ? Container(
                          height: h * 0.22,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(99),
                          ),
                        )
                      : null,
                ),
        ),
      ),
    );
  }
}

class QuizFooter extends StatelessWidget {
  final bool checked, right, ready, hideCheck, partial;
  final String? hint, correctText, partialNote, praise;

  /// «Yoxla»dan sonra cümlənin tərcüməsi (düz və səhv cavabda).
  final String? translation;
  final int combo;
  final VoidCallback onCheck, onNext;
  const QuizFooter({
    super.key,
    required this.checked,
    required this.right,
    required this.ready,
    required this.hideCheck,
    required this.onCheck,
    required this.onNext,
    this.hint,
    this.translation,
    this.correctText,
    this.partial = false,
    this.partialNote,
    this.praise,
    this.combo = 0,
  });

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: const Duration(milliseconds: 320),
    switchInCurve: Curves.easeOutCubic,
    switchOutCurve: Curves.easeIn,
    transitionBuilder: (child, a) => SizeTransition(
      sizeFactor: a,
      alignment: Alignment.topCenter,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.35),
          end: Offset.zero,
        ).animate(a),
        child: FadeTransition(opacity: a, child: child),
      ),
    ),
    child: KeyedSubtree(key: ValueKey(checked), child: _content(context)),
  );

  Widget _content(BuildContext context) {
    if (!checked) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
        child: hideCheck
            ? SizedBox(
                height: 54,
                child: Center(
                  child: Text(
                    'Ərəb sözünə, sonra mənasına toxun',
                    style: ui(13, color: C.muted),
                  ),
                ),
              )
            : PrimaryButton('Yoxla', onPressed: ready ? onCheck : null),
      );
    }
    final fun = appState.playful;
    final color = fun
        ? (right ? P.green : (partial ? P.gold : P.red))
        : (right ? C.accent : (partial ? C.gold : C.danger));
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
      decoration: BoxDecoration(
        color: tint(color, 0.10),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: color.withValues(alpha: 0.5))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PopIn(
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    right || partial
                        ? Icons.check_rounded
                        : Icons.close_rounded,
                    color: C.bg,
                    size: 24,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                right
                    ? (fun ? (praise ?? 'Əla!') : 'Əla!')
                    : (partial ? 'Tamamlandı' : 'Düz deyil'),
                style: ui(fun ? 22 : 18, color: color, weight: FontWeight.w800),
              ),
              if (fun && right && combo >= 2) ...[
                const Spacer(),
                PopIn(
                  delay: const Duration(milliseconds: 150),
                  child: Pill(
                    '$combo ardıcıl',
                    icon: Icons.local_fire_department_rounded,
                    color: P.orange,
                  ),
                ),
              ],
            ],
          ),
          if (partial && partialNote != null) ...[
            const SizedBox(height: 4),
            Text(partialNote!, style: ui(14, color: C.muted)),
          ],
          if (!right && correctText != null) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Text('Düzgün cavab: ', style: ui(14, color: C.muted)),
                Flexible(
                  child: correctText!.contains(RegExp(r'[؀-ۿ]'))
                      ? ArabicText(
                          correctText!,
                          style: ar(20, color: C.text).copyWith(height: 1.4),
                        )
                      : Text(
                          correctText!,
                          style: ui(14, weight: FontWeight.w600),
                        ),
                ),
              ],
            ),
          ],
          if (translation != null) ...[
            const SizedBox(height: 6),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'Tərcümə: ',
                    style: ui(14, color: C.muted),
                  ),
                  TextSpan(
                    text: translation,
                    style: ui(14, weight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ],
          if (hint != null) ...[
            const SizedBox(height: 4),
            Text(hint!, style: ui(14, color: C.muted)),
          ],
          const SizedBox(height: 14),
          PrimaryButton('Davam et', onPressed: onNext, color: color),
        ],
      ),
    );
  }
}
