import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'common.dart';

/// Lüğət sözünün şəkli (yuvarlaq künclü kvadrat). [word] verilibsə toxunanda
/// böyüdülmüş görünüş açılır.
class VocabImage extends StatelessWidget {
  final String asset;
  final double size;
  final String? word, meaning;
  const VocabImage(
    this.asset, {
    super.key,
    this.size = 56,
    this.word,
    this.meaning,
  });

  @override
  Widget build(BuildContext context) {
    final img = ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.18),
      child: Image.asset(
        asset,
        width: size,
        height: size,
        fit: BoxFit.cover,
        cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
      ),
    );
    if (word == null) return img;
    return GestureDetector(
      onTap: () => showDialog<void>(
        context: context,
        barrierColor: Colors.black.withValues(alpha: 0.8),
        builder: (ctx) =>
            _VocabImageDialog(asset: asset, word: word!, meaning: meaning),
      ),
      child: img,
    );
  }
}

class _VocabImageDialog extends StatelessWidget {
  final String asset, word;
  final String? meaning;
  const _VocabImageDialog({
    required this.asset,
    required this.word,
    this.meaning,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: C.surface,
      insetPadding: const EdgeInsets.all(24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.pop(context),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Kvadrat şəkil qalan hündürlüyə sığır: enli/alçaq ekranda (Android-də
            // fırlanma, bölünmüş ekran) eni izləyəndə dialoq aşağıdan daşırdı.
            // 512 px — şəkil faylının öz ölçüsü, ondan böyük bulanıqlaşır.
            Flexible(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 512),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Image.asset(asset, fit: BoxFit.cover),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
              child: Column(
                children: [
                  ArabicText(word, style: ar(34), align: TextAlign.center),
                  if (meaning != null)
                    Text(
                      meaning!,
                      style: ui(16, color: C.accent, weight: FontWeight.w600),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
