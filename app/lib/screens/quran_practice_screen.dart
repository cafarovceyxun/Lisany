import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../data/audio.dart';
import '../data/course.dart';
import '../data/quran_practice.dart';
import '../data/quran_repo.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';
import '../widgets/quiz_parts.dart';
import 'exercise_screen.dart' show ReviewResultScreen;

/// Bölmənin Quran məşqi: öyrənilən sözləri real ayələrin içində tanımaq.
/// Ürək aparmır; nəticədə XP (və 70%+ olsa ürək) verir — təkrar hissəsi kimi.
class QuranPracticeScreen extends StatefulWidget {
  /// Bölmənin təkrarsız açarı (günlük qeyd: `quran_u<unit>`).
  final int unit;

  /// Nəticə ekranındakı ad ("Bölmə 3", "Kitab 2 · Bölmə 1").
  final String title;
  final List<Lesson> lessons;

  /// Yeni başlayan üçün yüngül məşq (Kitab 1): yalnız keçilmiş sözü ayədə
  /// tanımaq, səsdən ayə tapmaq və ayə tərcüməsi yoxdur.
  final bool easy;

  /// Testlər üçün: hazır suallar (verilməyibsə ayələrdən qurulur).
  final List<QuranQ>? questions;
  const QuranPracticeScreen({
    super.key,
    required this.unit,
    required this.title,
    required this.lessons,
    required this.easy,
    this.questions,
  });

  @override
  State<QuranPracticeScreen> createState() => _QuranPracticeScreenState();
}

class _QuranPracticeScreenState extends State<QuranPracticeScreen> {
  final _rng = Random();
  List<QuranQ>? _qs;
  Object? _error;

  int _i = 0, _correct = 0, _combo = 0;
  int? _selected; // variant indeksi və ya ayədəki söz indeksi
  bool _checked = false, _isRight = false;

  static const _praise = ['Əla!', 'Afərin!', 'Bərəkallah!', 'Mükəmməl!'];
  Timer? _later;
  final _qWatch = Stopwatch()..start(); // gündəlik aktiv vaxt

  @override
  void dispose() {
    _later?.cancel();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    AppAudio.instance.warmUpSfx();
    if (widget.questions != null) {
      _qs = widget.questions;
    } else {
      QuranRepo.load().then(
        (repo) {
          if (!mounted) return;
          final qs =
              buildQuranPractice(
                repo,
                widget.lessons,
                _rng,
                size: widget.easy ? 8 : 10,
                easy: widget.easy,
              )..removeWhere(
                (q) => switch (_audioOf(q)) {
                  final a? => !_has(a),
                  null => false,
                },
              );
          setState(() => _qs = qs);
        },
        onError: (Object e) {
          if (mounted) setState(() => _error = e);
        },
      );
    }
  }

  bool _has(String asset) => AppAudio.instance.hasAsset(asset);

  /// Sualın qari səsi (yalnız dinləmə növlərində).
  static String? _audioOf(QuranQ q) => switch (q.kind) {
    QuranKind.listenWord => AppAudio.wordAsset(
      q.ref.surah,
      q.ref.ayah,
      q.ref.highlight + 1,
    ),
    QuranKind.listenAyah => AppAudio.ayahAsset(q.ref.surah, q.ref.ayah),
    _ => null,
  };

  QuranQ get _q => _qs![_i];

  void _check() {
    final q = _q;
    final right = q.tapsWord ? q.isTarget(_selected!) : _selected == q.answer;
    final streak = right && appState.playful ? _combo + 1 : 0;
    AppAudio.instance.playFeedback(right, streak: streak);
    appState.recordAnswer(right: right, review: true, took: _qWatch.elapsed);
    setState(() {
      _checked = true;
      _isRight = right;
      if (right) {
        _correct++;
        _combo++;
      } else {
        _combo = 0;
      }
    });
    // Sözü tapanda qari onu oxuyur — səs ilə yazı birləşsin.
    if (q.kind == QuranKind.findWord || q.kind == QuranKind.spotWord) {
      final a = AppAudio.wordAsset(
        q.ref.surah,
        q.ref.ayah,
        q.ref.highlight + 1,
      );
      if (_has(a)) {
        _later?.cancel();
        _later = Timer(const Duration(milliseconds: 600), () {
          if (mounted) AppAudio.instance.toggle(a);
        });
      }
    }
  }

  void _next() {
    final qs = _qs!;
    if (_i == qs.length - 1) {
      final r = appState.completeReviewPart(
        'quran_u${widget.unit}',
        _correct,
        qs.length,
      );
      AppAudio.instance.playComplete();
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ReviewResultScreen(
            kicker: 'Quran məşqi',
            title: widget.title,
            correct: _correct,
            total: qs.length,
            xp: r.xp,
            heart: r.heart,
            missed: const [],
          ),
        ),
      );
      return;
    }
    _qWatch.reset();
    setState(() {
      _i++;
      _selected = null;
      _checked = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final qs = _qs;
    return Scaffold(
      body: SafeArea(
        child: qs == null
            ? _loading()
            : qs.isEmpty
            ? _empty()
            : Column(
                children: [
                  _header(qs),
                  Expanded(child: _page()),
                  _footer(),
                ],
              ),
      ),
    );
  }

  Widget _loading() => Column(
    children: [
      Align(
        alignment: Alignment.centerLeft,
        child: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close_rounded, color: C.muted),
        ),
      ),
      Expanded(
        child: Center(
          child: _error != null
              ? Text(
                  'Quran mətni yüklənmədi: $_error',
                  style: ui(14, color: C.danger),
                )
              : const CircularProgressIndicator(color: C.gold),
        ),
      ),
    ],
  );

  Widget _empty() => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Bu bölmənin ayələri hələ hazır deyil.',
          textAlign: TextAlign.center,
          style: ui(17, weight: FontWeight.w600),
        ),
        const SizedBox(height: 20),
        PrimaryButton('Geri', onPressed: () => Navigator.pop(context)),
      ],
    ),
  );

  Widget _header(List<QuranQ> qs) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 4, 20, 0),
    child: Row(
      children: [
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close_rounded, color: C.muted),
        ),
        Expanded(child: QuizProgressBar((_i + (_checked ? 1 : 0)) / qs.length)),
        const SizedBox(width: 12),
        Text(
          '${_i + 1}/${qs.length}',
          style: ui(14, color: C.muted, weight: FontWeight.w700),
        ),
      ],
    ),
  );

  Widget _page() => AnimatedSwitcher(
    duration: const Duration(milliseconds: 360),
    switchInCurve: Curves.easeOutCubic,
    switchOutCurve: Curves.easeInCubic,
    layoutBuilder: (cur, prev) =>
        Stack(alignment: Alignment.topCenter, children: [...prev, ?cur]),
    transitionBuilder: (child, a) {
      final incoming = child.key == ValueKey(_i);
      return FadeTransition(
        opacity: a,
        child: SlideTransition(
          position: Tween(
            begin: Offset(incoming ? 0.22 : -0.22, 0),
            end: Offset.zero,
          ).animate(a),
          child: child,
        ),
      );
    },
    child: ListView(
      key: ValueKey(_i),
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
      children: _body(_q),
    ),
  );

  String _title(QuranQ q) => switch (q.kind) {
    QuranKind.spotWord => 'Keçdiyin sözü ayədə tap',
    QuranKind.listenWord => 'Dinlə və sözü ayədə tap',
    QuranKind.findWord => 'Ayədə «${q.meaning}» sözünü tap',
    QuranKind.wordMeaning => 'İşarələnmiş sözün mənası nədir?',
    QuranKind.listenAyah => 'Dinlə və ayəni tanı',
    QuranKind.ayahMeaning => 'Ayənin tərcüməsini seç',
  };

  List<Widget> _body(QuranQ q) {
    final gold = appState.playful ? P.gold : C.gold;
    final audio = _audioOf(q);
    return [
      Align(
        alignment: Alignment.centerLeft,
        child: FadeSlideIn(
          from: const Offset(-0.15, 0),
          child: Pill(
            azUpper('Quran · ${q.ref.surahAz}'),
            icon: Icons.auto_stories_rounded,
            color: gold,
          ),
        ),
      ),
      const SizedBox(height: 10),
      Text(_title(q), style: ui(24, weight: FontWeight.w800, height: 1.25)),
      const SizedBox(height: 22),
      if (audio != null) ...[
        Center(child: _Speaker(audio, key: ValueKey('$_i$audio'))),
        const SizedBox(height: 10),
        Center(
          child: Text(
            q.kind == QuranKind.listenAyah
                ? 'Qiraət: Abdullah Bəsfər · toxun və təkrar dinlə'
                : 'Söz-söz qiraət (Quran.com) · toxun və təkrar dinlə',
            style: ui(12, color: C.muted),
          ),
        ),
        const SizedBox(height: 18),
      ],
      if (q.kind == QuranKind.spotWord) ...[
        Center(child: _TargetWord(q)),
        const SizedBox(height: 18),
      ],
      if (q.kind != QuranKind.listenAyah) ...[
        _AyahCard(
          q: q,
          selected: _selected,
          checked: _checked,
          onTap: q.tapsWord && !_checked
              ? (i) => setState(() => _selected = i)
              : null,
        ),
        const SizedBox(height: 22),
      ],
      if (!q.tapsWord)
        for (final (i, o) in q.options.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: OptionTile(
              index: i,
              badge: '${i + 1}',
              state: _optState(i, q.answer),
              onTap: _checked ? null : () => setState(() => _selected = i),
              child: q.kind == QuranKind.listenAyah
                  ? Text(
                      q.ayahs[o]!.text,
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.right,
                      style: quranStyle(22).copyWith(height: 2),
                    )
                  : Text(
                      o,
                      style: ui(
                        q.kind == QuranKind.ayahMeaning ? 15 : 18,
                        weight: FontWeight.w600,
                        height: 1.4,
                      ),
                    ),
            ),
          ),
    ];
  }

  OptState _optState(int i, int answer) {
    if (!_checked) return _selected == i ? OptState.selected : OptState.idle;
    if (i == answer) return OptState.right;
    if (i == _selected) return OptState.wrong;
    return OptState.dim;
  }

  Widget _footer() {
    final q = _q;
    final wbw = q.ayah.wbw?[q.ref.highlight];
    final hint = switch (q.kind) {
      QuranKind.listenAyah ||
      QuranKind.ayahMeaning => '${q.ref.surahAz} surəsi, ${q.ref.ref}',
      _ when wbw != null =>
        'Söz-söz: ${wbw.$1}${wbw.$2.isEmpty ? '' : ' · ${wbw.$2}'}',
      _ => null,
    };
    return QuizFooter(
      checked: _checked,
      right: _isRight,
      ready: _selected != null,
      hideCheck: false,
      hint: hint,
      correctText: q.kind == QuranKind.wordMeaning ? q.options[q.answer] : null,
      combo: _combo,
      praise: _praise[_i % _praise.length],
      onCheck: _check,
      onNext: _next,
    );
  }
}

/// Ayə kartı: sözlərə toxunmaq olar (sözü tap növləri), hədəf söz
/// lazım olanda işarələnir. Mətn Tanzil-dən olduğu kimi göstərilir.
class _AyahCard extends StatelessWidget {
  final QuranQ q;
  final int? selected;
  final bool checked;
  final ValueChanged<int>? onTap;
  const _AyahCard({
    required this.q,
    required this.selected,
    required this.checked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fun = appState.playful;
    final gold = fun ? P.gold : C.gold;
    final blue = fun ? P.blue : C.accent;
    final green = fun ? P.green : C.accent;
    final red = fun ? P.red : C.danger;
    final showTarget =
        q.kind == QuranKind.wordMeaning || (checked && q.tapsWord);

    Color? colorOf(int i) {
      if (q.tapsWord && checked) {
        if (q.isTarget(i)) return green;
        if (i == selected) return red;
        return null;
      }
      if (q.tapsWord && i == selected) return blue;
      if (showTarget && i == q.ref.highlight) return gold;
      return null;
    }

    return Panel(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
      borderColor: gold.withValues(alpha: 0.3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Directionality(
            textDirection: TextDirection.rtl,
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final (i, w) in q.ayah.words.indexed)
                  _word(i, w, colorOf(i)),
              ],
            ),
          ),
          if (q.kind != QuranKind.ayahMeaning) ...[
            const SizedBox(height: 10),
            Text(
              '${q.ref.surahAz} · ${q.ref.ref}',
              textAlign: TextAlign.center,
              style: ui(12, color: C.muted),
            ),
          ],
        ],
      ),
    );
  }

  Widget _word(int i, String w, Color? c) {
    final tappable = onTap != null;
    final box = AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color:
            c?.withValues(alpha: 0.18) ??
            (tappable ? C.surface2 : Colors.transparent),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: c ?? (tappable ? C.border : Colors.transparent),
          width: 1.5,
        ),
      ),
      child: Text(
        w,
        textDirection: TextDirection.rtl,
        style: quranStyle(28, color: c ?? C.text).copyWith(height: 2),
      ),
    );
    final wrong = checked && c != null && i == selected && !q.isTarget(i);
    return Shake(
      trigger: wrong ? 'wrong' : null,
      child: Pop(
        trigger: c,
        scale: 1.08,
        child: tappable
            ? GestureDetector(onTap: () => onTap!(i), child: box)
            : box,
      ),
    );
  }
}

/// spotWord: axtarılan söz ayədəki yazılışı ilə (Tanzil, dəyişdirilmədən)
/// və mənası ilə göstərilir — öyrənən sadəcə onu ayədə tanıyır.
class _TargetWord extends StatelessWidget {
  final QuranQ q;
  const _TargetWord(this.q);

  @override
  Widget build(BuildContext context) {
    final gold = appState.playful ? P.gold : C.gold;
    return PopIn(
      child: Container(
        padding: const EdgeInsets.fromLTRB(28, 4, 28, 12),
        decoration: BoxDecoration(
          color: gold.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: gold.withValues(alpha: 0.5), width: 1.5),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              q.ayah.words[q.ref.highlight],
              textDirection: TextDirection.rtl,
              style: quranStyle(40, color: gold).copyWith(height: 1.9),
            ),
            Text(
              '«${q.meaning}»',
              style: ui(15, color: C.muted, weight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

/// Qari səsi düyməsi: açılanda bir dəfə özü oxuyur, toxunanda təkrar.
class _Speaker extends StatefulWidget {
  final String asset;
  const _Speaker(this.asset, {super.key});
  @override
  State<_Speaker> createState() => _SpeakerState();
}

class _SpeakerState extends State<_Speaker> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && AppAudio.instance.playing.value != widget.asset) {
        AppAudio.instance.toggle(widget.asset);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final gold = appState.playful ? P.gold : C.gold;
    return ValueListenableBuilder<String?>(
      valueListenable: AppAudio.instance.playing,
      builder: (context, now, _) {
        final on = now == widget.asset;
        final btn = Chunky(
          onTap: () => AppAudio.instance.toggle(widget.asset),
          color: gold,
          depth: 6,
          radius: const BorderRadius.all(Radius.circular(28)),
          padding: const EdgeInsets.all(26),
          child: Icon(
            on ? Icons.graphic_eq_rounded : Icons.volume_up_rounded,
            size: 48,
            color: C.bg,
          ),
        );
        return on ? Breathe(amount: 0.05, child: btn) : btn;
      },
    );
  }
}
