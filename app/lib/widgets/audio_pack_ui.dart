import 'package:material_ui/material_ui.dart';

import '../data/audio_packs/audio_packs.dart';
import '../data/demo_data.dart' show book1Lessons;
import '../data/update/update_models.dart' show formatMb;
import '../theme.dart';
import 'common.dart';

/// Kitab 2–4 səs paketinin UI-ı (2026-12-11):
///  - [AudioPackOffer] — Kitab 1-in son dərsinin nəticə ekranında bir dəfəlik təklif (ölçü ilə);
///  - [AudioPackLessonRow] — Kitab 2–4 dərsində səs yoxdursa sakit sətir;
///  - [AudioPackTile] — ayarlar sətri (yüklə / davam et / sil).
/// Backend-siz build-də və ya server manifest verməyəndə heç biri görünmür — ölü düymə olmasın.

/// «Kitab 2–4» — manifestdəki kitablardan.
String audioPackTitle(AudioPackManifest? m) {
  final b = m?.books ?? const [2, 3, 4];
  if (b.isEmpty) return 'Kitab 2–4';
  return b.first == b.last ? 'Kitab ${b.first}' : 'Kitab ${b.first}–${b.last}';
}

/// Endirmə gedir: «Yüklənir · 34% · 31 / 93 MB».
String _progressText(AudioPacks p) {
  final pct = ((p.progress ?? 0) * 100).floor();
  return 'Yüklənir · $pct% · ${formatMb(p.received)} / ${formatMb(p.total)}';
}

/// Nəticə ekranında: Kitab 1 bitdi, Kitab 2–4 səslərini yükləyək?
class AudioPackOffer extends StatefulWidget {
  const AudioPackOffer({super.key});

  /// Bu dərsin nəticəsində təklif yeri varmı (sinxron yoxlama — manifest sonra gəlir).
  static bool wants(int lesson) {
    final p = audioPacks;
    return lesson == book1Lessons &&
        p.supported &&
        (p.downloading || (!p.dismissed && !p.complete));
  }

  @override
  State<AudioPackOffer> createState() => _AudioPackOfferState();
}

class _AudioPackOfferState extends State<AudioPackOffer> {
  /// Bu ekranda «Yüklə» basıldı — bitəndə «yükləndi» göstərilir.
  bool _started = false;

  @override
  void initState() {
    super.initState();
    audioPacks.refresh();
  }

  void _download() {
    setState(() => _started = true);
    audioPacks.download();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: audioPacks,
    builder: (context, _) {
      final p = audioPacks;
      final m = p.manifest;
      final missing = p.missingBytes;
      final done = p.complete && _started;
      if (!done && !p.downloading) {
        if (p.dismissed) return const SizedBox.shrink();
        if (p.error == null && (missing == null || missing == 0)) {
          return const SizedBox.shrink();
        }
      }
      final (String title, String sub, Color color) = switch (p) {
        _ when done => (
          'Səslər yükləndi',
          '${audioPackTitle(m)} dərslərində səs hazırdır',
          C.accent,
        ),
        AudioPacks(downloading: true) => (
          '${audioPackTitle(m)} səsləri',
          _progressText(p),
          C.accent,
        ),
        AudioPacks(error: final e?) => ('Yükləmə dayandı', e, C.danger),
        _ => (
          '${audioPackTitle(m)} səslərini yükləyək?',
          'Dərs cümlələri və qari səsi · ${formatMb(missing ?? 0)}. Wi-Fi ilə yükləmək yaxşıdır.',
          C.accent,
        ),
      };
      return Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Panel(
          key: const Key('audio-pack-offer'),
          padding: const EdgeInsets.fromLTRB(16, 10, 6, 10),
          borderColor: color.withValues(alpha: 0.35),
          child: Row(
            children: [
              Icon(
                done ? Icons.check_circle_rounded : Icons.headphones_rounded,
                color: color,
                size: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: ui(15, weight: FontWeight.w600)),
                    Text(sub, style: ui(12, color: C.muted)),
                    if (p.downloading) ...[
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: p.progress,
                          minHeight: 4,
                          color: C.accent,
                          backgroundColor: C.surface2,
                        ),
                      ),
                      const SizedBox(height: 4),
                    ],
                  ],
                ),
              ),
              if (!done && !p.downloading) ...[
                TextButton(
                  onPressed: _download,
                  child: Text(
                    p.error != null ? 'Yenidən' : 'Yüklə',
                    style: ui(15, color: C.accent, weight: FontWeight.w700),
                  ),
                ),
                IconButton(
                  tooltip: 'İndi yox',
                  onPressed: p.dismissOffer,
                  icon: const Icon(
                    Icons.close_rounded,
                    color: C.faint,
                    size: 20,
                  ),
                ),
              ] else
                const SizedBox(width: 10),
            ],
          ),
        ),
      );
    },
  );
}

/// Kitab 2–4 dərsinin nümunələrində: səs yüklənməyibsə sakit sətir (təklifi rədd edənə də —
/// bu, pəncərə deyil, səsin niyə olmadığını izah edir).
class AudioPackLessonRow extends StatefulWidget {
  const AudioPackLessonRow({super.key});

  @override
  State<AudioPackLessonRow> createState() => _AudioPackLessonRowState();
}

class _AudioPackLessonRowState extends State<AudioPackLessonRow> {
  @override
  void initState() {
    super.initState();
    if (audioPacks.supported) audioPacks.refresh();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: audioPacks,
    builder: (context, _) {
      final p = audioPacks;
      final missing = p.missingBytes;
      if (!p.supported) return const SizedBox.shrink();
      if (!p.downloading && (missing == null || missing == 0)) {
        return const SizedBox.shrink();
      }
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
        child: Row(
          key: const Key('audio-pack-lesson-row'),
          children: [
            const Icon(Icons.headphones_rounded, color: C.faint, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                p.downloading
                    ? _progressText(p)
                    : (p.error ?? 'Bu dərsin səsi yüklənməyib'),
                style: ui(
                  12,
                  color: p.error != null && !p.downloading ? C.danger : C.muted,
                ),
              ),
            ),
            if (!p.downloading)
              TextButton(
                onPressed: p.download,
                child: Text(
                  'Yüklə · ${formatMb(missing!)}',
                  style: ui(13, color: C.accent, weight: FontWeight.w700),
                ),
              ),
          ],
        ),
      );
    },
  );
}

/// Ayarlar sətri (İrəliləyiş ekranı). Backend-siz build-də, server paket verməyəndə görünmür.
class AudioPackTile extends StatefulWidget {
  const AudioPackTile({super.key});

  @override
  State<AudioPackTile> createState() => _AudioPackTileState();
}

class _AudioPackTileState extends State<AudioPackTile> {
  @override
  void initState() {
    super.initState();
    if (audioPacks.supported) audioPacks.refresh();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: audioPacks,
    builder: (context, _) {
      final p = audioPacks;
      if (!p.supported) return const SizedBox.shrink();
      final m = p.manifest;
      final missing = p.missingBytes;
      // Server cavab verməyib və heç nə yüklənməyib — təklif ediləcək bir şey yoxdur.
      if (m == null && !p.hasAny && !p.downloading) {
        return const SizedBox.shrink();
      }
      final (String sub, Color color, VoidCallback? onTap) = switch (p) {
        AudioPacks(downloading: true) => (_progressText(p), C.accent, null),
        AudioPacks(error: final e?) => (e, C.danger, p.download),
        AudioPacks(complete: true) => (
          'Yüklənib · ${formatMb(p.installedBytes)}',
          C.muted,
          () => _confirmRemove(context),
        ),
        _ when missing != null && p.hasAny => (
          'Yarımçıq — davam et · ${formatMb(missing)}',
          C.gold,
          p.download,
        ),
        _ when missing != null => (
          'Yüklə · ${formatMb(missing)}',
          C.accent,
          p.download,
        ),
        _ => ('Yoxlanılır…', C.muted, null),
      };
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Panel(
          key: const Key('audio-pack-tile'),
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.headphones_rounded,
                    color: p.complete ? C.muted : C.accent,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${audioPackTitle(m)} səsləri',
                          style: ui(15, weight: FontWeight.w500),
                        ),
                        Text(sub, style: ui(12, color: color)),
                      ],
                    ),
                  ),
                  if (p.downloading)
                    TextButton(
                      onPressed: p.cancel,
                      child: Text(
                        'Dayandır',
                        style: ui(13, color: C.muted, weight: FontWeight.w700),
                      ),
                    )
                  else if (onTap != null)
                    Icon(
                      p.complete
                          ? Icons.delete_outline_rounded
                          : Icons.download_rounded,
                      color: C.faint,
                      size: 20,
                    ),
                ],
              ),
              if (p.downloading) ...[
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: p.progress,
                    minHeight: 4,
                    color: C.accent,
                    backgroundColor: C.surface2,
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    },
  );

  static Future<void> _confirmRemove(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: C.surface,
        title: Text('Səslər silinsin?', style: ui(18, weight: FontWeight.w700)),
        content: Text(
          '${formatMb(audioPacks.installedBytes)} yer boşalacaq. ${audioPackTitle(audioPacks.manifest)} '
          'dərslərində səs olmayacaq — istədiyin vaxt yenidən yükləyə bilərsən. İrəliləyişə toxunulmur.',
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
              'Sil',
              style: ui(14, color: C.danger, weight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
    if (ok == true) await audioPacks.remove();
  }
}
