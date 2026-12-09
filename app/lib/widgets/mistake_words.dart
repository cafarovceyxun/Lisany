import 'package:material_ui/material_ui.dart';

import '../data/exercises.dart';
import '../theme.dart';
import 'common.dart';

/// Səhv edilən sözlərin siyahısı: ərəbcə · məna · qısa izah.
class WordGlossList extends StatelessWidget {
  final List<String> words;
  final bool compact;
  const WordGlossList(this.words, {super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return Directionality(
        textDirection: TextDirection.rtl,
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [for (final w in words) _MiniChip(w)],
        ),
      );
    }
    return Column(
      children: [
        for (final (i, w) in words.indexed) ...[
          _GlossRow(w),
          if (i < words.length - 1) const Divider(color: C.border, height: 1),
        ],
      ],
    );
  }
}

class _GlossRow extends StatelessWidget {
  final String word;
  const _GlossRow(this.word);
  @override
  Widget build(BuildContext context) {
    final g = gloss(word);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(g?.$1 ?? '—', style: ui(16, weight: FontWeight.w700)),
                if (g != null) ...[
                  const SizedBox(height: 2),
                  Text(g.$2, style: ui(13, color: C.muted, height: 1.35)),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          ArabicText(word, style: ar(28).copyWith(height: 1.5)),
        ],
      ),
    );
  }
}

class _MiniChip extends StatelessWidget {
  final String word;
  const _MiniChip(this.word);
  @override
  Widget build(BuildContext context) {
    final g = gloss(word);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: tint(P.red, 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: P.red.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ArabicText(word, style: ar(20).copyWith(height: 1.5)),
          if (g != null) ...[
            const SizedBox(width: 6),
            Text(g.$1, style: ui(13, color: C.muted)),
          ],
        ],
      ),
    );
  }
}
