import 'package:material_ui/material_ui.dart';

import '../data/course.dart';
import '../data/demo_data.dart';
import '../data/audio.dart';
import '../data/audio_packs/audio_packs.dart';
import '../data/quran_repo.dart';
import '../data/tts.dart';
import '../theme.dart';
import '../data/vocab_images.dart';
import '../widgets/audio_pack_ui.dart';
import '../widgets/common.dart';
import '../widgets/vocab_image.dart';
import 'exercise_screen.dart';

class LessonScreen extends StatefulWidget {
  final Lesson lesson;
  const LessonScreen({super.key, required this.lesson});
  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  final _pc = PageController();
  int _page = 0;
  bool _harakat = true;
  bool _translation = true;
  double _speed = 1.0;

  static const _steps = ['İzah', 'Nümunələr', 'Quranda', 'Sözlər'];

  void _next() {
    if (_page < _steps.length - 1) {
      _pc.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ExerciseScreen(lesson: widget.lesson.n),
        ),
      );
    }
  }

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 20, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, color: C.muted),
                  ),
                  Expanded(
                    child: Row(
                      children: [
                        for (var i = 0; i < _steps.length; i++) ...[
                          Expanded(
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              height: 4,
                              decoration: BoxDecoration(
                                color: i <= _page ? C.accent : C.surface2,
                                borderRadius: BorderRadius.circular(99),
                              ),
                            ),
                          ),
                          if (i < _steps.length - 1) const SizedBox(width: 6),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
              child: Row(
                children: [
                  Text(widget.lesson.label, style: ui(13, color: C.muted)),
                  Text('  ·  ', style: ui(13, color: C.faint)),
                  Text(_steps[_page], style: ui(13, weight: FontWeight.w600)),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pc,
                onPageChanged: (p) => setState(() => _page = p),
                children: [
                  _StructurePage(widget.lesson),
                  _ExamplesPage(
                    lessonN: widget.lesson.n,
                    examples: widget.lesson.examples,
                    harakat: _harakat,
                    translation: _translation,
                    speed: _speed,
                    onHarakat: (v) => setState(() => _harakat = v),
                    onTranslation: (v) => setState(() => _translation = v),
                    onSpeed: (v) => setState(() => _speed = v),
                  ),
                  _QuranPage(widget.lesson),
                  _VocabPage(widget.lesson.vocab),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: PrimaryButton(
                _page == _steps.length - 1 ? 'Təmrinlərə keç' : 'Davam',
                onPressed: _next,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────── 1. İzah ─────────────────────────

class _StructurePage extends StatelessWidget {
  final Lesson l;
  const _StructurePage(this.l);

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      children: [
        Center(
          child: ArabicText(
            l.ar,
            style: ar(
              l.ar.length > 14 ? 42 : (l.ar.length > 8 ? 54 : 72),
              weight: FontWeight.w600,
            ),
            align: TextAlign.center,
          ),
        ),
        Center(
          child: Text(
            l.az,
            textAlign: TextAlign.center,
            style: ui(16, color: C.muted),
          ),
        ),
        const SizedBox(height: 28),
        const SectionLabel('Bu dərsdə'),
        for (final o in l.objectives)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 6),
                  child: Icon(Icons.circle_outlined, size: 10, color: C.accent),
                ),
                const SizedBox(width: 10),
                Expanded(child: _MixedText(o, size: 15)),
              ],
            ),
          ),
        const SizedBox(height: 20),
        const SectionLabel('Quruluş'),
        Panel(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
          child: Column(
            children: [
              Directionality(
                textDirection: TextDirection.rtl,
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 18,
                  runSpacing: 12,
                  children: [
                    _Part(l.diagram.$1, l.diagramLabels.$1, C.accent),
                    _Part(l.diagram.$2, l.diagramLabels.$2, C.gold),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(l.diagram.$3, style: ui(14, color: C.muted)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _MixedText(l.structure, size: 15, color: C.text, height: 1.6),
        const SizedBox(height: 20),
        SectionLabel(l.keyTitle),
        Panel(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (final (i, k) in l.keyWords.indexed) ...[
                if (i > 0) const Divider(height: 1, color: C.border),
                _QRow(k.$1, k.$2, k.$3),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Part extends StatelessWidget {
  final String word, label;
  final Color color;
  const _Part(this.word, this.label, this.color);
  @override
  Widget build(BuildContext context) => Column(
    children: [
      ArabicText(
        word,
        style: ar(38, color: color),
        align: TextAlign.center,
      ),
      Container(
        margin: const EdgeInsets.only(top: 2),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: color.withValues(alpha: 0.5), width: 2),
          ),
        ),
        child: Text(
          label,
          style: ui(12, color: color, weight: FontWeight.w600),
        ),
      ),
    ],
  );
}

class _QRow extends StatelessWidget {
  final String ar_, az, note;
  const _QRow(this.ar_, this.az, this.note);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    child: Row(
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 72, maxWidth: 124),
          child: ArabicText(
            ar_,
            style: ar(ar_.length > 10 ? 20 : 25),
            align: TextAlign.center,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(az, style: ui(14.5, weight: FontWeight.w600)),
              if (note.isNotEmpty) Text(note, style: ui(12.5, color: C.muted)),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Azərbaycan mətni içində ərəb sözlərini ərəb şrifti ilə göstərir.
class _MixedText extends StatelessWidget {
  final String text;
  final double size;
  final Color color;
  final double height;
  const _MixedText(
    this.text, {
    this.size = 15,
    this.color = C.text,
    this.height = 1.5,
  });

  static final _arabicRun = RegExp(r'[؀-ۿ]+(?:[ ،/][؀-ۿ]+)*');

  @override
  Widget build(BuildContext context) {
    final spans = <InlineSpan>[];
    var last = 0;
    for (final m in _arabicRun.allMatches(text)) {
      if (m.start > last) {
        spans.add(TextSpan(text: text.substring(last, m.start)));
      }
      spans.add(
        TextSpan(
          text: '\u2067${m.group(0)}\u2069',
          style: ar(size * 1.35, color: C.gold).copyWith(height: 1.2),
        ),
      );
      last = m.end;
    }
    if (last < text.length) spans.add(TextSpan(text: text.substring(last)));
    return Text.rich(
      TextSpan(
        style: ui(size, color: color, height: height),
        children: spans,
      ),
    );
  }
}

// ───────────────────────── 2. Nümunələr ─────────────────────────

class _ExamplesPage extends StatelessWidget {
  final int lessonN;
  final List<Example> examples;
  final bool harakat, translation;
  final double speed;
  final ValueChanged<bool> onHarakat, onTranslation;
  final ValueChanged<double> onSpeed;
  const _ExamplesPage({
    required this.lessonN,
    required this.examples,
    required this.harakat,
    required this.translation,
    required this.speed,
    required this.onHarakat,
    required this.onTranslation,
    required this.onSpeed,
  });

  // Kitab 2–4 səsi endiriləndə düymələr dərhal çıxsın.
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: audioPacks,
    builder: (context, _) => _body(),
  );

  Widget _body() {
    final anyAudio = examples.any(
      (e) => AppAudio.instance.hasAsset(ttsAsset(e.ar)),
    );
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
          child: Row(
            children: [
              _Toggle('Hərəkə', harakat, () => onHarakat(!harakat)),
              const SizedBox(width: 8),
              _Toggle(
                'Tərcümə',
                translation,
                () => onTranslation(!translation),
              ),
              const Spacer(),
              if (anyAudio) _SpeedButton(speed: speed, onChanged: onSpeed),
            ],
          ),
        ),
        // Kitab 2–4-ün səsi app-da deyil (paket) — yüklənməyibsə səbəbi və «Yüklə».
        if (!anyAudio && bookOf(lessonN) > 1) const AudioPackLessonRow(),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            itemCount: examples.length,
            itemBuilder: (context, i) {
              final e = examples[i];
              final isQ = e.voice == 'm';
              return Padding(
                padding: EdgeInsets.only(bottom: isQ ? 6 : 16),
                child: Align(
                  alignment: isQ ? Alignment.centerRight : Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: 0.86,
                    child: _Bubble(
                      lessonN: lessonN,
                      example: e,
                      harakat: harakat,
                      translation: translation,
                      speed: speed,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  final int lessonN;
  final Example example;
  final bool harakat, translation;
  final double speed;
  const _Bubble({
    required this.lessonN,
    required this.example,
    required this.harakat,
    required this.translation,
    required this.speed,
  });

  @override
  Widget build(BuildContext context) {
    final isQ = example.voice == 'm';
    final audio = ttsAsset(example.ar);
    final hasAudio = AppAudio.instance.hasAsset(audio);
    final ref = 'medina1-l${lessonN.toString().padLeft(2, '0')}#${example.id}';
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 16, 10),
      decoration: BoxDecoration(
        color: isQ ? C.surface2 : C.surface,
        border: Border.all(color: isQ ? C.surface2 : C.border),
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(18),
          topRight: const Radius.circular(18),
          bottomLeft: Radius.circular(isQ ? 18 : 4),
          bottomRight: Radius.circular(isQ ? 4 : 18),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Column(
            children: [
              if (hasAudio) ...[
                PlayButton(
                  size: 34,
                  speed: speed,
                  color: isQ ? C.accent : C.muted,
                  asset: audio,
                ),
                const SizedBox(height: 4),
              ],
              GestureDetector(
                onTap: () => showReportSheet(context, ref),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(Icons.flag_outlined, size: 15, color: C.faint),
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                ArabicText(
                  harakat ? example.ar : stripHarakat(example.ar),
                  style: ar(28),
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 180),
                  child: translation
                      ? Text(example.az, style: ui(14, color: C.muted))
                      : const SizedBox(width: double.infinity),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  final String label;
  final bool on;
  final VoidCallback onTap;
  const _Toggle(this.label, this.on, this.onTap);
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: on ? C.accent.withValues(alpha: 0.12) : Colors.transparent,
        border: Border.all(color: on ? Colors.transparent : C.border),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            on ? Icons.visibility_rounded : Icons.visibility_off_rounded,
            size: 15,
            color: on ? C.accent : C.muted,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: ui(
              13,
              color: on ? C.accent : C.muted,
              weight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
}

class _SpeedButton extends StatelessWidget {
  final double speed;
  final ValueChanged<double> onChanged;
  const _SpeedButton({required this.speed, required this.onChanged});
  static const _speeds = [1.0, 0.8, 0.6];
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () =>
        onChanged(_speeds[(_speeds.indexOf(speed) + 1) % _speeds.length]),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        border: Border.all(color: C.border),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.speed_rounded, size: 15, color: C.muted),
          const SizedBox(width: 6),
          Text(
            '${speed.toStringAsFixed(1)}×',
            style: ui(13, weight: FontWeight.w600),
          ),
        ],
      ),
    ),
  );
}

// ───────────────────────── 3. Quranda ─────────────────────────

class _QuranPage extends StatefulWidget {
  final Lesson l;
  const _QuranPage(this.l);
  @override
  State<_QuranPage> createState() => _QuranPageState();
}

class _QuranPageState extends State<_QuranPage> {
  final Future<QuranRepo> _repo = QuranRepo.load();
  String? _sel; // 'ref#i' — seçilmiş söz

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<QuranRepo>(
      future: _repo,
      builder: (context, snap) {
        final repo = snap.data;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
          children: [
            Row(
              children: [
                const Icon(Icons.auto_stories_rounded, color: C.gold, size: 20),
                const SizedBox(width: 8),
                Text('Quranda', style: ui(20, weight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: 8),
            Text.rich(
              TextSpan(
                style: ui(15, color: C.muted, height: 1.5),
                children: [
                  const TextSpan(text: 'Öyrəndiyin '),
                  TextSpan(
                    text: '\u2067${widget.l.quranWord}\u2069',
                    style: ar(20, color: C.gold).copyWith(height: 1.2),
                  ),
                  const TextSpan(
                    text: ' Quranda da işlənir. Sözə toxun — mənasını gör.',
                  ),
                ],
              ),
            ),
            if (widget.l.quranNote case final note?) ...[
              const SizedBox(height: 14),
              Panel(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                borderColor: C.accent.withValues(alpha: 0.3),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Icon(
                        Icons.lightbulb_outline_rounded,
                        size: 18,
                        color: C.accent,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _MixedText(
                        note,
                        size: 14,
                        color: C.muted,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            if (snap.hasError)
              Text(
                'Quran mətni yüklənmədi: ${snap.error}',
                style: ui(13, color: C.danger),
              )
            else if (repo == null)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator(color: C.gold)),
              )
            else
              for (final q in widget.l.quranRefs)
                if (repo.ayah(q.surah, q.ayah) case final ayah?) ...[
                  _ayahCard(q, ayah),
                  const SizedBox(height: 12),
                ],
            const SizedBox(height: 4),
            Text(
              repo == null
                  ? ''
                  : 'Mətn: ${repo.meta['text']} · Tərcümə: ${repo.meta['translation']} · Sözbəsöz: ${repo.meta['wbw']}',
              style: ui(11, color: C.faint, height: 1.5),
            ),
          ],
        );
      },
    );
  }

  Widget _ayahCard(QuranRef q, Ayah ayah) {
    final selIdx = _sel != null && _sel!.startsWith('${q.ref}#')
        ? int.parse(_sel!.split('#').last)
        : null;
    return Panel(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      borderColor: C.gold.withValues(alpha: 0.25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Pill('${q.surahAz} · ${q.ref}', color: C.gold),
              const Spacer(),
              if (AppAudio.instance.hasAsset(
                AppAudio.ayahAsset(q.surah, q.ayah),
              ))
                PlayButton(
                  size: 32,
                  color: C.gold,
                  asset: AppAudio.ayahAsset(q.surah, q.ayah),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Directionality(
            textDirection: TextDirection.rtl,
            child: Wrap(
              spacing: 4,
              runSpacing: 0,
              children: [
                for (final (i, w) in ayah.words.indexed)
                  GestureDetector(
                    onTap: () {
                      final on = _sel != '${q.ref}#$i';
                      setState(() => _sel = on ? '${q.ref}#$i' : null);
                      // Söz səsi yalnız söz bölgüsü Quran.com ilə uyğun
                      // gələndə (wbw != null) — əks halda nömrələr sürüşür.
                      final word = AppAudio.wordAsset(q.surah, q.ayah, i + 1);
                      if (on &&
                          ayah.wbw != null &&
                          AppAudio.instance.hasAsset(word)) {
                        AppAudio.instance.toggle(word);
                      }
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: selIdx == i
                            ? C.gold.withValues(alpha: 0.28)
                            : (i == q.highlight
                                  ? C.gold.withValues(alpha: 0.12)
                                  : Colors.transparent),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        w,
                        textDirection: TextDirection.rtl,
                        style: quranStyle(
                          26,
                          color: i == q.highlight ? C.gold : C.text,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 180),
            child: selIdx == null
                ? const SizedBox(width: double.infinity)
                : _WordMeaning(
                    word: ayah.words[selIdx],
                    meaning: ayah.wbw?[selIdx],
                    position: '${q.ref}:${selIdx + 1}',
                    audio:
                        ayah.wbw == null ||
                            !AppAudio.instance.hasAsset(
                              AppAudio.wordAsset(q.surah, q.ayah, selIdx + 1),
                            )
                        ? null
                        : AppAudio.wordAsset(q.surah, q.ayah, selIdx + 1),
                  ),
          ),
          const SizedBox(height: 10),
          Text(ayah.az, style: ui(14, color: C.muted, height: 1.5)),
        ],
      ),
    );
  }
}

/// Seçilmiş Quran sözünün söz-söz mənası.
class _WordMeaning extends StatelessWidget {
  final String word, position;
  final (String, String)? meaning;
  final String? audio;
  const _WordMeaning({
    required this.word,
    required this.meaning,
    required this.position,
    this.audio,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(
        color: C.gold.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: C.gold.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          if (audio != null) ...[
            PlayButton(size: 30, color: C.gold, asset: audio),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meaning?.$1 ?? 'Bu söz üçün məna yoxdur',
                  style: ui(17, weight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    if (meaning != null && meaning!.$2.isNotEmpty) meaning!.$2,
                    position,
                  ].join(' · '),
                  style: ui(12, color: C.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            word,
            textDirection: TextDirection.rtl,
            style: quranStyle(30, color: C.gold),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── 4. Sözlər ─────────────────────────

class _VocabPage extends StatefulWidget {
  final List<Vocab> vocab;
  const _VocabPage(this.vocab);
  @override
  State<_VocabPage> createState() => _VocabPageState();
}

class _VocabPageState extends State<_VocabPage> {
  // Hər dəfə başqa sıra — sözlər yerinə görə yox, özünə görə yadda qalsın.
  late final _words = List.of(widget.vocab)..shuffle();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      children: [
        Text('Yeni sözlər', style: ui(20, weight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(
          '${widget.vocab.length} söz təkrar kartlarına əlavə olunacaq.',
          style: ui(14, color: C.muted),
        ),
        const SizedBox(height: 16),
        for (final v in _words) ...[
          Panel(
            padding: const EdgeInsets.fromLTRB(12, 10, 16, 10),
            child: Row(
              children: [
                if (vocabImages[v.id] case final img?) ...[
                  VocabImage(img, size: 60, word: v.ar, meaning: v.az),
                  const SizedBox(width: 12),
                ],
                if (AppAudio.instance.hasAsset(ttsAsset(v.ar))) ...[
                  PlayButton(size: 34, asset: ttsAsset(v.ar)),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(v.az, style: ui(16, weight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Pill('Quranda ${v.quranCount}×', color: C.gold),
                          if (v.root != '—') ...[
                            const SizedBox(width: 6),
                            Text('kök: ', style: ui(12, color: C.faint)),
                            ArabicText(
                              v.root,
                              style: ar(
                                14,
                                color: C.muted,
                              ).copyWith(height: 1.2),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    ArabicText(v.ar, style: ar(30)),
                    if (v.plural != null)
                      ArabicText(
                        'ج: ${v.plural}',
                        style: ar(15, color: C.muted).copyWith(height: 1.3),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}
