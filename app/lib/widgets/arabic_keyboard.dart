import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../theme.dart';

/// App-ın öz ərəb klaviaturası (yazma təmrini üçün): telefonda ərəb
/// klaviaturası quraşdırmaq lazım deyil. Düzülüş standart ərəb klaviaturasına
/// yaxındır (ض ص ث ق … soldan sağa). Hərəkə yoxdur — müqayisə hərəkəsizdir.
class ArabicKeyboard extends StatelessWidget {
  final ValueChanged<String> onKey;
  final VoidCallback onBackspace;
  const ArabicKeyboard({
    super.key,
    required this.onKey,
    required this.onBackspace,
  });

  static const rows = [
    ['ض', 'ص', 'ث', 'ق', 'ف', 'غ', 'ع', 'ه', 'خ', 'ح', 'ج'],
    ['ش', 'س', 'ي', 'ب', 'ل', 'ا', 'ت', 'ن', 'م', 'ك', 'ط'],
    ['ذ', 'ء', 'ؤ', 'ر', 'ى', 'ة', 'و', 'ز', 'ظ', 'د', 'ئ'],
  ];

  /// Alt sıra: həmzəli əliflər və silmə.
  static const hamza = ['أ', 'إ', 'آ'];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 6),
      decoration: const BoxDecoration(
        color: C.surface,
        border: Border(top: BorderSide(color: C.border)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final row in rows)
            Row(
              children: [for (final k in row) _Key(k, onTap: () => onKey(k))],
            ),
          Row(
            children: [
              for (final k in hamza) _Key(k, onTap: () => onKey(k)),
              // Boşluq düyməsi yoxdur: yazılan sözlər tək sözdür.
              _Key(
                '⌫',
                flex: 8,
                icon: Icons.backspace_outlined,
                onTap: onBackspace,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Key extends StatelessWidget {
  final String text;
  final int flex;
  final IconData? icon;
  final VoidCallback onTap;
  const _Key(this.text, {required this.onTap, this.flex = 1, this.icon});

  @override
  Widget build(BuildContext context) {
    final fun = appState.playful;
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(2.5),
        child: Material(
          color: C.surface2,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border(
                  bottom: BorderSide(
                    color: fun ? const Color(0xFF0E1013) : C.border,
                    width: 2.5,
                  ),
                ),
              ),
              child: icon != null
                  ? Icon(icon, color: C.muted, size: 22, semanticLabel: 'sil')
                  : Text(
                      text,
                      textDirection: TextDirection.rtl,
                      style: ar(22, color: C.text).copyWith(height: 1.3),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
