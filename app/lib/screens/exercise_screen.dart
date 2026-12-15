import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../data/course.dart';
import '../data/demo_data.dart';
import '../data/audio.dart';
import '../data/exercises.dart';
import '../data/review_bank.dart';
import '../data/tts.dart';
import '../theme.dart';
import 'path_units.dart';
import '../widgets/arabic_keyboard.dart';
import '../widgets/audio_pack_ui.dart';
import '../widgets/common.dart';
import '../widgets/level_sheet.dart';
import '../widgets/hearts_sheet.dart';
import '../widgets/mistake_words.dart';
import '../widgets/quiz_parts.dart';
import '../widgets/reminder_ui.dart';
import '../widgets/unit_celebration.dart';
import '../widgets/motion.dart';
import '../widgets/vocab_image.dart';

class ExerciseScreen extends StatefulWidget {
  final int lesson;

  /// true = "Səhvləri düzəlt": yalnız səhv edilən təmrinlər, əvvəl söz öyrədilir,
  /// ürək itmir, düzgün cavab itirilən ürəyi qaytarır.
  final bool practice;

  /// "Təkrar" bölməsindən açılan səhv testi: practice kimidir, amma əvvəlcədən
  /// öyrədici kart göstərilmir — sırf test.
  final bool test;

  /// "Təkrar" hissəsi: hazır suallar (review_bank.dart). Ürək itmir;
  /// səhv cavab "Səhvlər testi"nə düşür, düzgün cavab oradan silir.
  final List<Ex>? review;
  final String? reviewPart, reviewTitle;

  /// Dərsin səviyyəsi (1..5): tanışlıq, məşq, çətin, möhkəmləndirmə, ustalıq.
  final int level;
  const ExerciseScreen({
    super.key,
    this.lesson = 1,
    this.level = 1,
    this.practice = false,
    this.test = false,
    this.review,
    this.reviewPart,
    this.reviewTitle,
  });
  @override
  State<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends State<ExerciseScreen> {
  int _i = 0;
  int _correct = 0;
  int? _selected;
  List<int> _picked = [];
  String _typed = ''; // yazma təmrini
  bool _checked = false;
  bool _isRight = false;
  int _matchMistakes = 0;
  Set<String> _matchConfused = const {}; // cütləşdirmədə qarışdırılan sözlər
  int _combo = 0;

  static const _praise = [
    'Əla!',
    'Afərin!',
    'Mükəmməl!',
    'Bərəkallah!',
    'Super!',
    'Möhtəşəm!',
  ];
  Key _matchKey = UniqueKey();

  final _rng = Random();
  late final List<Ex> _queue;
  late final int _total;
  int _done = 0; // practice: düzgün cavablanan suallar
  final Map<String, List<String>> _teach = {}; // exId → öyrədiləcək sözlər
  final List<String> _fixedWords = [];
  int _fixed = 0, _heartsBack = 0;

  /// practice: səhvlər düzələndə tamamlanan səviyyə, açılan dərs, bitən bölmə.
  int? _completedLevel;
  bool _openedNext = false;
  PathUnit? _unitDone;
  bool _lastHeart = false;

  /// Sualın göstərilməsindən cavaba qədər (gündəlik aktiv vaxt, `AppState.recordAnswer`).
  final _qWatch = Stopwatch()..start();

  bool get _practice => widget.practice;
  bool get _review => widget.review != null;
  final Set<String> _missed = {}; // təkrar: səhv edilən sözlər
  int get _lesson => widget.lesson;

  /// Təkrarda suallar bütün bitmiş dərslərdəndir — səhv öz dərsinə yazılır.
  int _lessonOf(Ex ex) => _review ? lessonOfQuestion(ex.id) : _lesson;

  @override
  void initState() {
    super.initState();
    AppAudio.instance.warmUpSfx();
    final all = exercisesOf(_lesson, level: widget.level);
    // Dinləmə suallarında 4 variant: keçilmiş dərslərin başqa cümlələrindən.
    final pool = listenPool(upTo: _lesson);
    Ex more(Ex e) => withMoreOptions(e, pool, _rng);
    if (_review) {
      _queue = List.of(widget.review!);
    } else if (_practice) {
      // Səhv edilən suallar (dərs təmrini və ya təkrar sualı) + səhv sözlərin
      // "mənasını seç" sualları, qarışıq.
      final qs = <Ex>[];
      for (final m in appState.mistakesFor(_lesson)) {
        final q = questionById(_lesson, m.exId, _rng);
        if (q == null) continue;
        _teach[m.exId] = m.words;
        qs.add(more(q).shuffled(_rng));
      }
      final ids = {for (final q in qs) q.id};
      _queue = [
        ...qs,
        for (final w in wordQuiz(appState.mistakeWords(_lesson), _rng))
          if (ids.add(w.id)) w,
      ]..shuffle(_rng);
    } else {
      // Hər dəfə başqa sıra və variantların başqa yeri. 2–5-ci səviyyəyə
      // dərsin sözlərindən yazma sualları qoşulur — hər söz bu səviyyələr
      // boyu 3 dəfə ([typingFor]).
      final typing = switch (lessonByN(_lesson)) {
        final l? => typingFor(l, widget.level),
        _ => const <Ex>[],
      };
      _queue = [
        for (final e in [...all, ...typing]..shuffle(_rng))
          more(e).shuffled(_rng),
      ];
    }
    _total = _queue.length;
  }

  Ex get _ex => _queue[_i];

  double get _progress => _practice
      ? (_done / max(_total, 1))
      : (_i + (_checked ? 1 : 0)) / _queue.length;

  void _onRight(Ex ex) {
    _correct++;
    _combo++;
    if (_practice) {
      _done++;
      _lastHeart = false;
      // Yalnız yadda saxlanmış səhv düzəldilir (əlavə söz sualı deyil).
      if (!appState.hasMistake(_lesson, ex.id)) return;
      _lastHeart = appState.fixMistake(_lesson, ex.id);
      if (_lastHeart) _heartsBack++;
      _fixed++;
      _settleLevel();
      for (final w in _teach[ex.id] ?? const <String>[]) {
        if (!_fixedWords.contains(w)) _fixedWords.add(w);
      }
    } else {
      final lesson = _lessonOf(ex);
      appState.clearMistake(lesson, ex.id);
      // Təkrarda son səhv düzəldi — gözləyən səviyyə tamamlanır. Səviyyənin
      // öz gedişində yox: onun nəticəsi sonda hesablanır.
      if (_review) appState.completeFixedLevel(lesson);
    }
  }

  /// Çox səhvlə bitmiş səviyyə dərsin səhvləri düzələn kimi tamamlanır (məşq
  /// yarımçıq bağlansa da itməsin deyə dərhal, sonda yox).
  void _settleLevel({bool allFixed = false}) {
    final wasUnlocking = appState.unlocksNext(_lesson);
    final level = appState.completeFixedLevel(_lesson, allFixed: allFixed);
    if (level == null) return;
    _completedLevel = level;
    _openedNext =
        !wasUnlocking &&
        appState.unlocksNext(_lesson) &&
        lessonByN(_lesson + 1) != null;
    _unitDone = unitFinishedBy(
      _lesson,
      wasDone: wasUnlocking,
      isDone: appState.unlocksNext,
    );
  }

  void _onWrong(Ex ex, List<String> words, {bool costsHeart = true}) {
    _combo = 0;
    if (_review) {
      _missed.addAll(words);
      appState.addMistake(_lessonOf(ex), ex.id, words); // ürək itmir
    } else if (_practice) {
      _queue.add(ex.shuffled(_rng)); // sonda yenidən, başqa sırada
    } else {
      if (costsHeart && appState.playful) appState.loseHeart();
      appState.addMistake(_lesson, ex.id, words);
    }
  }

  bool get _ready => switch (_ex.kind) {
    ExKind.order => _picked.isNotEmpty,
    ExKind.match => false,
    ExKind.type => typedNorm(_typed).isNotEmpty,
    _ => _selected != null,
  };

  void _check() {
    final ex = _ex;
    final right = switch (ex.kind) {
      ExKind.order => ex.acceptsOrder(
        _picked.map((i) => ex.options[i]).join(' '),
      ),
      ExKind.type => typedNorm(_typed) == typedNorm(ex.options[ex.answer]),
      _ => _selected == ex.answer,
    };
    AppAudio.instance.playFeedback(right, streak: right ? _nextStreak : 0);
    _record(right);
    setState(() {
      _checked = true;
      _isRight = right;
      if (right) {
        _onRight(ex);
      } else {
        // Yazma çətindir — səhv yazılış ürək aparmır, söz yadda qalır.
        _onWrong(ex, ex.focus, costsHeart: ex.kind != ExKind.type);
      }
    });
  }

  /// Müəllim paneli / İrəliləyiş üçün gündəlik sayğac.
  void _record(bool right) => appState.recordAnswer(
    right: right,
    review: _review || _practice,
    took: _qWatch.elapsed,
  );

  /// Bu cavab düz olsa neçənci ardıcıl düz olacaq (kombo səsi üçün; yalnız
  /// oyun rejimində — kombo nişanı da yalnız orada görünür).
  int get _nextStreak => appState.playful ? _combo + 1 : 0;

  void _matchDone(int mistakes, Set<String> wrongWords) {
    final ex = _ex;
    // Son cütün səsi: səhvsizdirsə tam düz/kombo səsi, yoxsa adi cüt notu.
    if (mistakes == 0) {
      AppAudio.instance.playFeedback(true, streak: _nextStreak);
    } else {
      AppAudio.instance.playPair(ex.pairs!.length);
    }
    _record(mistakes == 0);
    setState(() {
      _checked = true;
      _isRight = mistakes == 0;
      _matchMistakes = mistakes;
      _matchConfused = Set.of(wrongWords);
      if (_isRight) {
        _onRight(ex);
      } else {
        // Cütləşdirmədə səhv ürək aparmır, amma qarışdırılan sözlər yadda qalır.
        _onWrong(ex, wrongWords.toList(), costsHeart: false);
      }
    });
  }

  Future<void> _outOfHearts() async {
    final nav = Navigator.of(context);
    final choice = await showHeartsSheet(context, lesson: _lesson);
    routeHeartsChoice(nav, choice, closeLesson: true);
  }

  void _next() {
    // Son sualda ürək bitsə də nəticə hesablanır (səviyyə keçilmiş ola bilər).
    if (!_practice &&
        !_review &&
        _i < _queue.length - 1 &&
        appState.outOfHearts) {
      _outOfHearts();
      return;
    }
    if (_i == _queue.length - 1 && _review) {
      final r = appState.completeReviewPart(
        widget.reviewPart!,
        _correct,
        _queue.length,
      );
      AppAudio.instance.playComplete();
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ReviewResultScreen(
            title: widget.reviewTitle ?? 'Təkrar',
            correct: _correct,
            total: _queue.length,
            xp: r.xp,
            heart: r.heart,
            missed: _missed.toList(),
          ),
        ),
      );
      return;
    }
    if (_i == _queue.length - 1) {
      if (_practice) {
        _settleLevel(allFixed: true);
        AppAudio.instance.playComplete();
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => PracticeResultScreen(
              lesson: _lesson,
              fixed: _fixed,
              heartsBack: _heartsBack,
              words: _fixedWords,
              completedLevel: _completedLevel,
              openedNext: _openedNext,
              unitDone: _unitDone,
            ),
          ),
        );
        return;
      }
      final score = (_correct / _queue.length * 100).round();
      final before = appState.coverage;
      // Çətin səviyyələr bir az çox XP verir.
      final earned = 10 + _correct * 2 + (widget.level - 1) * 5;
      // [AppState.maxLevelMistakes]-ə qədər səhvlə səviyyə keçilir; çoxdursa
      // səhvlər düzəldiləndə tamamlanır ([_settleLevel]).
      final passed = AppState.levelPassed(_correct, _queue.length);
      final firstTime = appState.levelsDone(_lesson) < widget.level;
      final wasUnlocking = appState.unlocksNext(_lesson);
      if (passed) {
        appState.completeLesson(
          _lesson,
          score,
          earnedXp: earned,
          level: widget.level,
        );
        AppAudio.instance.playComplete();
      } else {
        appState.recordLevelAttempt(
          _lesson,
          score,
          level: widget.level,
          earnedXp: earned,
        );
      }
      final opened = !wasUnlocking && appState.unlocksNext(_lesson);
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ResultScreen(
            correct: _correct,
            total: _queue.length,
            coverageBefore: before,
            lesson: _lesson,
            level: widget.level,
            passed: passed,
            levelUp: passed && firstTime,
            openedNext: opened && lessonByN(_lesson + 1) != null,
            xp: earned,
            // Bölmə bayramı: son dərsi ilə bölmə növbəti bölməni açanda.
            unitDone: !passed
                ? null
                : unitFinishedBy(
                    _lesson,
                    wasDone: wasUnlocking,
                    isDone: appState.unlocksNext,
                  ),
          ),
        ),
      );
      return;
    }
    _qWatch.reset();
    setState(() {
      _i++;
      _selected = null;
      _picked = [];
      _typed = '';
      _checked = false;
      _matchConfused = const {};
      _matchKey = UniqueKey();
    });
  }

  @override
  Widget build(BuildContext context) {
    final ex = _ex;
    return Scaffold(
      // Təkrar dərsdən görünüşcə seçilir: narıncı çalar, zolaq və başlıq.
      backgroundColor: _review ? Color.lerp(C.bg, P.orange, 0.035) : null,
      body: SafeArea(
        child: Column(
          children: [
            if (_review) _ReviewBand(widget.reviewTitle ?? 'Təkrar'),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 20, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, color: C.muted),
                  ),
                  Expanded(
                    child: QuizProgressBar(
                      _progress,
                      color: _review ? P.orange : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (appState.playful)
                    ListenableBuilder(
                      listenable: appState,
                      builder: (_, _) => Row(
                        children: [
                          Shake(
                            trigger: appState.hearts,
                            child: Pop(
                              trigger: appState.hearts,
                              scale: 1.35,
                              child: const Icon(
                                Icons.favorite_rounded,
                                color: P.red,
                                size: 26,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${appState.hearts}',
                            style: ui(
                              16,
                              color: P.red,
                              weight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Text(
                      _practice
                          ? '$_done/$_total'
                          : '${_i + 1}/${_queue.length}',
                      style: ui(13, color: C.muted),
                    ),
                ],
              ),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 360),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                layoutBuilder: (cur, prev) => Stack(
                  alignment: Alignment.topCenter,
                  children: [...prev, ?cur],
                ),
                transitionBuilder: (child, a) {
                  // Yeni sual sağdan gəlir, köhnəsi sola çəkilir.
                  final incoming = child.key == ValueKey(_i);
                  final slide = Tween(
                    begin: Offset(incoming ? 0.22 : -0.22, 0),
                    end: Offset.zero,
                  ).animate(a);
                  return FadeTransition(
                    opacity: a,
                    child: SlideTransition(position: slide, child: child),
                  );
                },
                child: ListView(
                  key: ValueKey(_i),
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
                  children: [
                    if (_practice &&
                        !widget.test &&
                        ex.kind != ExKind.word) ...[
                      _TeachCard(
                        lesson: _lesson,
                        words: _teach[ex.id] ?? ex.focus,
                      ),
                      const SizedBox(height: 24),
                    ],
                    _KindTag(ex.kind),
                    const SizedBox(height: 10),
                    Text(
                      ex.kind == ExKind.listen &&
                              ex.promptAr != null &&
                              !AppAudio.instance.hasAsset(
                                ttsAsset(ex.promptAr!),
                              )
                          ? 'Cümləni oxu və mənasını seç'
                          : ex.title,
                      style: ui(24, weight: FontWeight.w800, height: 1.25),
                    ),
                    const SizedBox(height: 22),
                    _ExImage(_imageOf(ex)),
                    _body(ex),
                  ],
                ),
              ),
            ),
            if (ex.kind == ExKind.type && !_checked)
              ArabicKeyboard(
                onKey: (k) => setState(() => _typed += k),
                onBackspace: () => setState(() {
                  if (_typed.isNotEmpty) {
                    _typed = _typed.substring(0, _typed.length - 1);
                  }
                }),
              ),
            QuizFooter(
              checked: _checked,
              right: _isRight,
              hint: _feedbackNote(ex),
              translation: translationOf(ex),
              correctText: _correctText(ex),
              ready: _ready,
              hideCheck: ex.kind == ExKind.match,
              partial: ex.kind == ExKind.match && !_isRight,
              partialNote: _review
                  ? '$_matchMistakes səhv cəhd — qarışdırdığın sözlər "Səhvlər testi"nə əlavə olundu.'
                  : _practice
                  ? '$_matchMistakes səhv cəhd — bu cütləşdirmə sonda yenidən gələcək.'
                  : '$_matchMistakes səhv cəhd — qarışdırdığın sözlər "Səhvləri düzəlt"də öyrədiləcək.',
              combo: _combo,
              praise: _practice
                  ? (_lastHeart ? 'Düzəldildi! +1 ❤️' : 'Düzəldildi!')
                  : _praise[_i % _praise.length],
              onCheck: _check,
              onNext: _next,
            ),
          ],
        ),
      ),
    );
  }

  /// Sözün şəkli (pick öz şəklini özü göstərir, match-də şəkil yoxdur).
  String? _imageOf(Ex ex) => switch (ex.kind) {
    ExKind.pick || ExKind.match || ExKind.type => null,
    ExKind.order => exerciseImage(
      ex.focus,
      const [],
      optionsArabic: true,
      checked: true,
    ),
    ExKind.choice || ExKind.ending => exerciseImage(
      ex.focus,
      ex.options,
      optionsArabic: true,
      checked: _checked,
    ),
    ExKind.listen || ExKind.word => exerciseImage(
      ex.focus,
      ex.options,
      optionsArabic: false,
      checked: _checked,
    ),
  };

  /// Cavabdan sonrakı izah: səhvdə həmişə (müəllif izahı və ya sözlərin
  /// mənası), düzdə yalnız müəllif izahı.
  String? _feedbackNote(Ex ex) {
    if (_isRight) return ex.hint;
    final explain = explainOf(ex, confused: _matchConfused);
    if (ex.kind == ExKind.match || !(_practice || _review)) return explain;
    final note = _review
        ? '"Səhvlər testi"nə əlavə olundu.'
        : 'Bu sual sonda yenidən gələcək.';
    return explain == null ? note : '$explain\n$note';
  }

  String? _correctText(Ex ex) => switch (ex.kind) {
    ExKind.order => ex.orderAnswer,
    ExKind.match => null,
    _ => ex.options[ex.answer],
  };

  Widget _body(Ex ex) {
    switch (ex.kind) {
      case ExKind.choice:
      case ExKind.ending:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Panel(
              padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 18),
              child: _BlankSentence(
                ex.promptAr!,
                fill: _selected == null ? null : ex.options[_selected!],
                color: !_checked
                    ? (appState.playful ? P.blue : C.accent)
                    : (_isRight ? C.accent : C.danger),
              ),
            ),
            const SizedBox(height: 24),
            _arabicOptions(ex),
          ],
        );

      case ExKind.listen:
        final listenAudio = ttsAsset(ex.promptAr!);
        final hasListenAudio = AppAudio.instance.hasAsset(listenAudio);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (hasListenAudio) ...[
              Center(child: _ListenSpeaker(ex.promptAr!, key: ValueKey(ex.id))),
              const SizedBox(height: 10),
              Center(
                child: Text(
                  'Toxun və dinlə — və ya mətni oxu',
                  style: ui(13, color: C.muted),
                ),
              ),
              const SizedBox(height: 8),
            ],
            // Səsə qulaq asa bilməyənlər və ya səsi olmayan dərslər üçün mətn həmişə görünür.
            Panel(
              padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 18),
              child: ArabicText(
                ex.promptAr!,
                style: ar(32, color: C.text),
                align: TextAlign.center,
              ),
            ),
            const SizedBox(height: 24),
            ..._textOptions(ex),
          ],
        );

      case ExKind.order:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Panel(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 18),
              child: Row(
                children: [
                  const Icon(
                    Icons.chat_bubble_outline_rounded,
                    color: C.muted,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      ex.promptAz!,
                      style: ui(19, weight: FontWeight.w600, height: 1.3),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              constraints: const BoxConstraints(minHeight: 96),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _checked
                    ? (_isRight ? C.accent : C.danger).withValues(alpha: 0.06)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(R.tile),
                border: Border.all(
                  color: _checked ? (_isRight ? C.accent : C.danger) : C.border,
                  width: 2,
                ),
              ),
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final i in _picked)
                      FadeSlideIn(
                        key: ValueKey('a$i'),
                        duration: const Duration(milliseconds: 220),
                        from: const Offset(0, 0.4),
                        child: _Chip(
                          ex.options[i],
                          onTap: _checked
                              ? null
                              : () => setState(() => _picked.remove(i)),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
            Directionality(
              textDirection: TextDirection.rtl,
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                // Seçilən söz bankdan silinmir — yerində boz qalır ki,
                // qalan sözlər sürüşməsin və tələsik toxunuşda səhv söz
                // seçilməsin.
                children: [
                  for (var i = 0; i < ex.options.length; i++)
                    FadeSlideIn(
                      key: ValueKey('b$i'),
                      duration: const Duration(milliseconds: 260),
                      delay: Duration(milliseconds: 40 * i),
                      child: _Chip(
                        ex.options[i],
                        used: _picked.contains(i),
                        onTap: _checked || _picked.contains(i)
                            ? null
                            : () => setState(() => _picked.add(i)),
                      ),
                    ),
                ],
              ),
            ),
          ],
        );

      case ExKind.word:
        final hasAudio = AppAudio.instance.hasAsset(ttsAsset(ex.promptAr!));
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Panel(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              child: Column(
                children: [
                  ArabicText(
                    ex.promptAr!,
                    style: ar(56, weight: FontWeight.w600),
                    align: TextAlign.center,
                  ),
                  if (hasAudio) ...[
                    const SizedBox(height: 8),
                    PlayButton(size: 40, asset: ttsAsset(ex.promptAr!)),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),
            ..._textOptions(ex),
          ],
        );

      case ExKind.pick:
        // Sözün şəkli: məna → ərəbcə sualında düzgün cavabın, cəm/kök
        // sualında soruşulan sözün şəkli (cavabı vermir).
        final pickImage = vocabImageOf(ex.promptAr ?? ex.options[ex.answer]);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (pickImage != null) ...[
              Center(child: VocabImage(pickImage, size: 150)),
              const SizedBox(height: 14),
            ],
            Panel(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              child: ex.promptAr != null
                  ? ArabicText(
                      ex.promptAr!,
                      style: ar(48, weight: FontWeight.w600),
                      align: TextAlign.center,
                    )
                  : Text(
                      ex.promptAz!,
                      textAlign: TextAlign.center,
                      style: ui(26, weight: FontWeight.w700),
                    ),
            ),
            const SizedBox(height: 24),
            _arabicOptions(ex),
          ],
        );

      case ExKind.type:
        final word = ex.options[ex.answer];
        final img = vocabImageOf(word);
        final audio = ttsAsset(word);
        final color = !_checked
            ? (appState.playful ? P.blue : C.accent)
            : (_isRight ? C.accent : C.danger);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Panel(
              padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
              child: Row(
                children: [
                  if (img != null) ...[
                    VocabImage(img, size: 76),
                    const SizedBox(width: 14),
                  ],
                  Expanded(
                    child: Text(
                      ex.promptAz!,
                      style: ui(24, weight: FontWeight.w700, height: 1.2),
                    ),
                  ),
                  if (AppAudio.instance.hasAsset(audio))
                    PlayButton(size: 40, asset: audio),
                ],
              ),
            ),
            const SizedBox(height: 16),
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              constraints: const BoxConstraints(minHeight: 84),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(R.tile),
                border: Border.all(color: color, width: 2),
              ),
              child: Shake(
                trigger: _checked && !_isRight ? 'wrong' : null,
                child: _typed.isEmpty
                    ? Text(
                        'Klaviatura ilə ərəbcə yaz…',
                        style: ui(15, color: C.faint),
                      )
                    : Text(
                        '$_typed${_checked ? '' : '|'}',
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.center,
                        style: ar(38, color: C.text).copyWith(height: 1.5),
                      ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Hərəkə yazmaq lazım deyil',
              textAlign: TextAlign.center,
              style: ui(12, color: C.muted),
            ),
          ],
        );

      case ExKind.match:
        return _MatchBoard(
          key: _matchKey,
          pairs: ex.pairs!,
          onDone: _matchDone,
        );
    }
  }

  void _pick(int i) {
    if (_checked) return;
    setState(() => _selected = i);
  }

  /// Azərbaycanca variantlar: altalta böyük kartlar, nömrə nişanı ilə.
  List<Widget> _textOptions(Ex ex) => [
    for (final (i, o) in ex.options.indexed)
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: OptionTile(
          index: i,
          badge: '${i + 1}',
          state: _optState(i, ex.answer),
          onTap: _checked ? null : () => _pick(i),
          child: Text(o, style: ui(18, weight: FontWeight.w600, height: 1.3)),
        ),
      ),
  ];

  /// Ərəbcə variantlar: 2 → yan-yana, 3 → bir sırada, 4 → 2×2 şəbəkə;
  /// uzun ifadələr (iki boşluqlu cavab) altalta.
  Widget _arabicOptions(Ex ex) {
    final n = ex.options.length;
    final long = ex.options.any((o) => o.length > 14);
    final perRow = long ? 1 : (n == 3 ? 3 : 2);
    final size = perRow == 3 ? 28.0 : 32.0;
    Widget tile(int i) => OptionTile(
      index: i,
      tall: true,
      state: _optState(i, ex.answer),
      onTap: _checked ? null : () => _pick(i),
      child: ArabicText(
        ex.options[i],
        style: ar(size, weight: FontWeight.w500).copyWith(height: 1.6),
        align: TextAlign.center,
      ),
    );
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        children: [
          for (var r = 0; r < n; r += perRow) ...[
            if (r > 0) const SizedBox(height: 12),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = r; i < r + perRow; i++) ...[
                    if (i > r) const SizedBox(width: 12),
                    Expanded(child: i < n ? tile(i) : const SizedBox()),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  OptState _optState(int i, int answer) {
    if (!_checked) return _selected == i ? OptState.selected : OptState.idle;
    if (i == answer) return OptState.right;
    if (i == _selected) return OptState.wrong;
    return OptState.dim;
  }
}

/// Təkrar seansının üst zolağı — dərsdən fərqli görünsün.
class _ReviewBand extends StatelessWidget {
  final String title;
  const _ReviewBand(this.title);

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.fromLTRB(16, 6, 16, 2),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    decoration: BoxDecoration(
      color: P.orange.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: P.orange.withValues(alpha: 0.45)),
    ),
    child: Row(
      children: [
        const Icon(Icons.replay_rounded, color: P.orange, size: 20),
        const SizedBox(width: 8),
        Text(
          'TƏKRAR',
          style: ui(
            12,
            color: P.orange,
            weight: FontWeight.w900,
          ).copyWith(letterSpacing: 1.4),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            overflow: TextOverflow.ellipsis,
            style: ui(14, weight: FontWeight.w700),
          ),
        ),
        Text('Ürək itmir', style: ui(12, color: C.muted)),
      ],
    ),
  );
}

/// Təmrinin üstündəki söz şəkli — cavabdan sonra açılanda yumşaq böyüyür.
class _ExImage extends StatelessWidget {
  final String? asset;
  const _ExImage(this.asset);

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: asset == null
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Center(child: VocabImage(asset!, size: 120)),
            ),
    );
  }
}

/// Boşluqlu cümlə. Boşluq `WidgetSpan`-dır (alt xətli qutu): əvvəl boşluq
/// simvollarından ibarət altdan xətli mətn idi, sətrin sonuna/kənarına
/// düşəndə boşluq «asılır» və xətt çəkilmirdi.
class _BlankSentence extends StatelessWidget {
  final String text;
  final String? fill;
  final Color color;
  const _BlankSentence(this.text, {this.fill, this.color = C.accent});
  @override
  Widget build(BuildContext context) {
    final parts = text.split('___');
    // İki boşluqlu cümlə: variant "X ... Y" — hər hissə öz boşluğuna.
    final fills = fill?.split(' ... ');
    String? fillAt(int i) => fills == null
        ? null
        : (fills.length == parts.length - 1 ? fills[i] : (i == 0 ? fill : ''));
    Widget blank(String? f) {
      final empty = f == null || f.isEmpty;
      final c = fill == null ? C.faint : color;
      return Container(
        key: const ValueKey('blank'),
        constraints: const BoxConstraints(minWidth: 72),
        margin: const EdgeInsets.symmetric(horizontal: 6),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: c, width: 2.5)),
        ),
        child: Text(
          empty ? ' ' : f,
          textAlign: TextAlign.center,
          textDirection: TextDirection.rtl,
          style: ar(32, color: c),
        ),
      );
    }

    return Text.rich(
      TextSpan(
        style: ar(32),
        children: [
          TextSpan(text: parts[0]),
          for (var i = 1; i < parts.length; i++) ...[
            WidgetSpan(
              alignment: PlaceholderAlignment.baseline,
              baseline: TextBaseline.alphabetic,
              child: blank(fillAt(i - 1)),
            ),
            TextSpan(text: parts[i]),
          ],
        ],
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.rtl,
    );
  }
}

/// Sualın növü — başlığın üstündə kiçik etiket.
class _KindTag extends StatelessWidget {
  final ExKind kind;
  const _KindTag(this.kind);

  @override
  Widget build(BuildContext context) {
    final (icon, text, color) = switch (kind) {
      ExKind.choice => (Icons.edit_note_rounded, 'Qrammatika', P.blue),
      ExKind.ending => (Icons.text_fields_rounded, 'Sonluq', P.purple),
      ExKind.listen => (Icons.headphones_rounded, 'Dinləmə', P.orange),
      ExKind.order => (Icons.view_week_rounded, 'Cümlə qurma', P.green),
      ExKind.match => (Icons.link_rounded, 'Lüğət', P.gold),
      ExKind.word => (Icons.translate_rounded, 'Lüğət', P.gold),
      ExKind.pick => (Icons.touch_app_rounded, 'Lüğət', P.gold),
      ExKind.type => (Icons.keyboard_rounded, 'Yazma', P.blue),
    };
    final c = appState.playful ? color : C.muted;
    return Align(
      alignment: Alignment.centerLeft,
      child: FadeSlideIn(
        from: const Offset(-0.15, 0),
        child: Pill(azUpper(text), icon: icon, color: c),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;

  /// Bankda artıq seçilmiş söz: eyni ölçüdə boz yer tutan.
  final bool used;
  const _Chip(this.text, {this.onTap, this.used = false});
  @override
  Widget build(BuildContext context) {
    // Seçilmiş söz eyni widget-lə, boz rəngdə və görünməz mətnlə çəkilir —
    // ölçüsü dəqiq eyni qalır, qonşu sözlər tərpənmir.
    final label = Opacity(
      opacity: used ? 0 : 1,
      child: ArabicText(text, style: ar(28)),
    );
    return KeyedSubtree(
      key: used ? const ValueKey('used-chip') : null,
      child: appState.playful
          ? Chunky(
              onTap: used ? null : onTap,
              color: used ? C.surface2 : C.surface,
              border: used ? C.surface2 : C.border,
              shadow: used ? C.surface2 : C.border,
              depth: 4,
              radius: const BorderRadius.all(Radius.circular(R.chip)),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
              child: label,
            )
          : Material(
              color: used ? C.border : C.surface2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: C.border),
              ),
              child: InkWell(
                onTap: used ? null : onTap,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 6,
                  ),
                  child: label,
                ),
              ),
            ),
    );
  }
}

class _MatchBoard extends StatefulWidget {
  final Map<String, String> pairs;
  final void Function(int mistakes, Set<String> wrongWords) onDone;
  const _MatchBoard({super.key, required this.pairs, required this.onDone});
  @override
  State<_MatchBoard> createState() => _MatchBoardState();
}

class _MatchBoardState extends State<_MatchBoard> {
  late final List<String> _ar = widget.pairs.keys.toList()..shuffle();
  late final List<String> _az = widget.pairs.values.toList()..shuffle();
  final _matched = <String>{};
  String? _selAr, _selAz, _wrongAr, _wrongAz;
  int _mistakes = 0;
  final _wrongWords = <String>{};

  void _tryMatch() {
    if (_selAr == null || _selAz == null) return;
    final a = _selAr!, z = _selAz!;
    if (widget.pairs[a] == z) {
      setState(() {
        _matched.add(a);
        _selAr = _selAz = null;
      });
      if (_matched.length == widget.pairs.length) {
        widget.onDone(_mistakes, _wrongWords); // son cütün səsini o verir
      } else {
        AppAudio.instance.playPair(_matched.length);
      }
    } else {
      AppAudio.instance.playFeedback(false);
      _mistakes++;
      // Hər iki söz qarışdırılıb: seçilən ərəb sözü və seçilən mənanın sahibi.
      _wrongWords.add(a);
      for (final e in widget.pairs.entries) {
        if (e.value == z) _wrongWords.add(e.key);
      }
      setState(() {
        _wrongAr = a;
        _wrongAz = z;
        _selAr = _selAz = null;
      });
      Future.delayed(const Duration(milliseconds: 450), () {
        if (mounted) setState(() => _wrongAr = _wrongAz = null);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    OptState st(bool matched, bool sel, bool wrong) => matched
        ? OptState.dim
        : wrong
        ? OptState.wrong
        : sel
        ? OptState.selected
        : OptState.idle;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            children: [
              for (final z in _az) ...[
                OptionTile(
                  index: _az.indexOf(z),
                  state: st(
                    _matched.any((a) => widget.pairs[a] == z),
                    _selAz == z,
                    _wrongAz == z,
                  ),
                  onTap: _matched.any((a) => widget.pairs[a] == z)
                      ? null
                      : () {
                          setState(() => _selAz = z);
                          _tryMatch();
                        },
                  child: SizedBox(
                    height: 48,
                    child: Center(
                      child: Text(
                        z,
                        textAlign: TextAlign.center,
                        style: ui(17, weight: FontWeight.w600),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            children: [
              for (final a in _ar) ...[
                OptionTile(
                  index: _ar.indexOf(a),
                  state: st(_matched.contains(a), _selAr == a, _wrongAr == a),
                  onTap: _matched.contains(a)
                      ? null
                      : () {
                          setState(() => _selAr = a);
                          _tryMatch();
                        },
                  child: SizedBox(
                    height: 48,
                    child: Center(
                      child: ArabicText(a, style: ar(27).copyWith(height: 1.4)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

// ───────────────────────── Nəticə ─────────────────────────

/// Nəticə ekranından çıxış: bölmə ([unit]) bitibsə əvvəl bayram ekranı, sonra
/// [next] (null → ana səhifə).
void _leaveResult(BuildContext context, PathUnit? unit, [WidgetBuilder? next]) {
  final nav = Navigator.of(context);
  if (unit != null) {
    nav.pushReplacement(
      MaterialPageRoute(
        builder: (_) => UnitCelebrationScreen(unit: unit, then: next),
      ),
    );
  } else if (next != null) {
    nav.pushReplacement(MaterialPageRoute(builder: next));
  } else {
    nav.pop();
  }
}

/// Nəticə ekranlarının əsas düyməsi altındakı mətn düyməsi.
class _TextAction extends StatelessWidget {
  final String text;
  final Color color;
  final VoidCallback onPressed;
  const _TextAction(this.text, {required this.color, required this.onPressed});

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    child: Text(
      azUpper(text),
      style: ui(
        14,
        color: color,
        weight: FontWeight.w800,
      ).copyWith(letterSpacing: 0.8),
    ),
  );
}

class ResultScreen extends StatelessWidget {
  final int correct, total, xp, lesson;
  final double coverageBefore;

  /// Oynanan səviyyə (1..5) və onun ilk dəfə keçilib-keçilmədiyi.
  final int level;
  final bool levelUp;

  /// Səviyyə keçildi ([AppState.levelPassed]). false → səhvlər düzəldiləndə
  /// tamamlanır.
  final bool passed;

  /// Bu keçidlə növbəti dərs ilk dəfə açıldı.
  final bool openedNext;

  /// Bu dərslə bölmənin bütün dərsləri bitdi — çıxanda bayram ekranı göstərilir.
  final PathUnit? unitDone;
  const ResultScreen({
    super.key,
    required this.correct,
    required this.total,
    required this.coverageBefore,
    this.xp = 0,
    this.lesson = 1,
    this.level = 1,
    this.levelUp = false,
    required this.passed,
    this.openedNext = false,
    this.unitDone,
  });

  void _leave(BuildContext context, [WidgetBuilder? next]) =>
      _leaveResult(context, unitDone, next);

  @override
  Widget build(BuildContext context) {
    final pct = (correct / total * 100).round();
    final after = appState.coverage;
    final l = lessonByN(lesson)!;
    final mastered = appState.isMastered(lesson);
    final next = appState.nextLevel(lesson);
    final title = !passed
        ? (appState.levelsDone(lesson) >= level ? 'Təkrar bitdi' : 'Az qalıb!')
        : level == 1
        ? (appState.playful ? 'Dərs tamamlandı!' : '${l.label} bitdi')
        : (mastered && levelUp
              ? 'Dərs mənimsənildi!'
              : '${levelOrdinal(level)} keçildi!');
    return Scaffold(
      body: Stack(
        children: [
          _resultBody(context, pct, after, l, mastered, next, title),
          if (appState.playful && passed)
            const Positioned.fill(
              child: Confetti(
                colors: [P.green, P.blue, P.gold, P.purple, P.orange, P.red],
              ),
            ),
        ],
      ),
    );
  }

  Widget _resultBody(
    BuildContext context,
    int pct,
    double after,
    Lesson l,
    bool mastered,
    int? next,
    String title,
  ) {
    final hasMistakes = appState.mistakesFor(lesson).isNotEmpty;
    Widget practice(BuildContext _) =>
        ExerciseScreen(lesson: lesson, practice: true);
    Widget retry(BuildContext _) =>
        ExerciseScreen(lesson: lesson, level: level);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 40, 20, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Kiçik ekranda sığmayanda sürüşür, düymələr həmişə görünür.
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  // Kubokun animasiyası/haşiyəsi kənarda kəsilməsin.
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (!passed)
                        Center(
                          child: Container(
                            width: 88,
                            height: 88,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: P.orange.withValues(alpha: 0.14),
                            ),
                            child: const Icon(
                              Icons.replay_rounded,
                              size: 48,
                              color: P.orange,
                            ),
                          ),
                        )
                      else if (appState.playful)
                        const _Trophy()
                      else
                        Center(
                          child: Container(
                            width: 88,
                            height: 88,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: C.accent.withValues(alpha: 0.12),
                            ),
                            child: const Icon(
                              Icons.check_rounded,
                              size: 48,
                              color: C.accent,
                            ),
                          ),
                        ),
                      const SizedBox(height: 20),
                      FadeSlideIn(
                        delay: const Duration(milliseconds: 250),
                        child: Text(
                          title,
                          textAlign: TextAlign.center,
                          style: ui(28, weight: FontWeight.w800),
                        ),
                      ),
                      const SizedBox(height: 4),
                      ArabicText(
                        l.ar,
                        style: ar(28, color: C.muted),
                        align: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      Center(
                        child: LevelDots(
                          appState.levelsDone(lesson),
                          size: 10,
                          color: appState.playful ? P.gold : C.accent,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _UnlockNote(
                        lesson: lesson,
                        level: level,
                        passed: passed,
                        mistakes: total - correct,
                        openedNext: openedNext,
                      ),
                      const SizedBox(height: 18),
                      if (appState.playful)
                        Row(
                          children: [
                            Expanded(
                              child: FadeSlideIn(
                                delay: const Duration(milliseconds: 450),
                                child: _FunStat(
                                  '+$xp',
                                  'XP',
                                  Icons.bolt_rounded,
                                  P.gold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: FadeSlideIn(
                                delay: const Duration(milliseconds: 550),
                                child: _FunStat(
                                  '$pct%',
                                  'Dəqiqlik',
                                  Icons.track_changes_rounded,
                                  P.green,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: FadeSlideIn(
                                delay: const Duration(milliseconds: 650),
                                child: !passed
                                    ? _FunStat(
                                        '${total - correct}',
                                        'Səhv',
                                        Icons.close_rounded,
                                        P.red,
                                      )
                                    : level == 1
                                    ? _FunStat(
                                        '+${l.vocab.length}',
                                        'Söz',
                                        Icons.translate_rounded,
                                        P.blue,
                                      )
                                    : _FunStat(
                                        '$level/${Lesson.levelCount}',
                                        'Səviyyə',
                                        Icons.workspace_premium_rounded,
                                        P.blue,
                                      ),
                              ),
                            ),
                          ],
                        )
                      else
                        Row(
                          children: [
                            Expanded(child: _Stat('$pct%', 'Nəticə', C.accent)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _Stat('$correct/$total', 'Düzgün', C.text),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: !passed
                                  ? _Stat('${total - correct}', 'Səhv', P.red)
                                  : level == 1
                                  ? _Stat(
                                      '+${l.vocab.length}',
                                      'Yeni söz',
                                      C.text,
                                    )
                                  : _Stat(
                                      '$level/${Lesson.levelCount}',
                                      'Səviyyə',
                                      C.text,
                                    ),
                            ),
                          ],
                        ),
                      const SizedBox(height: 12),
                      FadeSlideIn(
                        delay: const Duration(milliseconds: 750),
                        child: Panel(
                          borderColor: C.gold.withValues(alpha: 0.3),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.auto_stories_rounded,
                                color: C.gold,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Quran əhatəsi',
                                      style: ui(13, color: C.muted),
                                    ),
                                    const SizedBox(height: 2),
                                    TweenAnimationBuilder<double>(
                                      tween: Tween(
                                        begin: coverageBefore * 100,
                                        end: after * 100,
                                      ),
                                      duration: const Duration(
                                        milliseconds: 1400,
                                      ),
                                      curve: Curves.easeOutCubic,
                                      builder: (_, v, _) => Text(
                                        '${v.toStringAsFixed(2)}%',
                                        style: ui(
                                          22,
                                          weight: FontWeight.w700,
                                          color: C.gold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                'Quranda\n${appState.learnedQuranOccurrences} söz',
                                textAlign: TextAlign.right,
                                style: ui(12, color: C.muted, height: 1.4),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (appState.mistakesFor(lesson).isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Panel(
                          borderColor: P.red.withValues(alpha: 0.35),
                          child: Column(
                            children: [
                              Text(
                                'Dərs $lesson-də səhv etdiyin sözlər',
                                style: ui(13, color: C.muted),
                              ),
                              const SizedBox(height: 8),
                              WordGlossList(
                                appState.mistakeWords(lesson),
                                compact: true,
                              ),
                            ],
                          ),
                        ),
                      ],
                      // Kitab 1-in son dərsi: Kitab 2–4 səslərini yükləmə təklifi (xatırlatma təklifinin yerində).
                      if (AudioPackOffer.wants(lesson))
                        const AudioPackOffer()
                      else
                        const ReminderOffer(),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Keçildisə əsas addım növbəti səviyyədir, keçilmədisə səhvləri düzəltmək.
            if (passed && next != null && !appState.outOfHearts) ...[
              PrimaryButton(
                '${levelOrdinal(next)}: ${levelName(next)}',
                onPressed: () => _leave(
                  context,
                  (_) => ExerciseScreen(lesson: lesson, level: next),
                ),
              ),
              const SizedBox(height: 10),
              if (hasMistakes)
                _TextAction(
                  'Səhvləri düzəlt',
                  color: P.red,
                  onPressed: () => _leave(context, practice),
                ),
              _TextAction(
                'Ana səhifə',
                color: C.muted,
                onPressed: () => _leave(context),
              ),
            ] else if (hasMistakes) ...[
              PrimaryButton(
                'Səhvləri düzəlt',
                color: P.red,
                onPressed: () => _leave(context, practice),
              ),
              const SizedBox(height: 10),
              if (!passed && !appState.outOfHearts)
                _TextAction(
                  'Səviyyəni yenidən keç',
                  color: C.muted,
                  onPressed: () => _leave(context, retry),
                ),
              _TextAction(
                'Sonra',
                color: C.muted,
                onPressed: () => _leave(context),
              ),
            ] else
              PrimaryButton(
                'Ana səhifəyə qayıt',
                onPressed: () => _leave(context),
              ),
          ],
        ),
      ),
    );
  }
}

/// Nəticə ekranında səviyyənin dərs ardıcıllığına təsiri: nə vaxt tamamlanır,
/// növbəti dərs açıldı, və ya açılması üçün nə qalıb.
class _UnlockNote extends StatelessWidget {
  final int lesson, level, mistakes;
  final bool passed, openedNext;
  const _UnlockNote({
    required this.lesson,
    required this.level,
    required this.passed,
    required this.mistakes,
    required this.openedNext,
  });

  @override
  Widget build(BuildContext context) {
    final need = appState.requiredLevels(lesson);
    final (text, color) = !passed
        ? (
            // Artıq keçilmiş səviyyənin təkrarı heç nəyi geri almır.
            appState.levelsDone(lesson) >= level
                ? '$mistakes səhv. ${levelOrdinal(level)} əvvəldən keçilib.'
                : '$mistakes səhv. Səhvləri düzəlt — ${levelOrdinal(level)} '
                      'tamamlansın.',
            P.orange,
          )
        : openedNext
        ? ('${lessonLabel(lesson + 1)} açıldı!', P.green)
        : !appState.unlocksNext(lesson) && lessonByN(lesson + 1) != null
        ? (
            '${lessonLabel(lesson + 1)} üçün ${levelOrdinal(need)}ni keç.',
            C.muted,
          )
        : (null, C.muted);
    if (text == null) return const SizedBox.shrink();
    return Text(
      text,
      textAlign: TextAlign.center,
      style: ui(14, color: color, weight: FontWeight.w600, height: 1.35),
    );
  }
}

class _Stat extends StatelessWidget {
  final String value, label;
  final Color color;
  const _Stat(this.value, this.label, this.color);
  @override
  Widget build(BuildContext context) => Panel(
    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
    child: Column(
      children: [
        Text(
          value,
          style: ui(22, weight: FontWeight.w700, color: color),
        ),
        const SizedBox(height: 2),
        Text(label, style: ui(12, color: C.muted)),
      ],
    ),
  );
}

class _FunStat extends StatelessWidget {
  final String value, label;
  final IconData icon;
  final Color color;
  const _FunStat(this.value, this.label, this.icon, this.color);
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(16),
    ),
    padding: const EdgeInsets.all(2),
    child: Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Text(
            azUpper(label),
            style: ui(
              12,
              color: C.bg,
              weight: FontWeight.w800,
            ).copyWith(letterSpacing: 0.6),
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: C.bg,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(width: 4),
              Text(
                value,
                style: ui(20, color: color, weight: FontWeight.w800),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Nəticə ekranında böyüyərək görünən kubok.
class _Trophy extends StatelessWidget {
  const _Trophy();
  @override
  Widget build(BuildContext context) => Center(
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.3, end: 1),
      duration: const Duration(milliseconds: 700),
      curve: Curves.elasticOut,
      builder: (_, v, child) => Transform.scale(scale: v, child: child),
      child: Breathe(
        amount: 0.05,
        child: Container(
          width: 132,
          height: 132,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [tint(P.gold, 0.32), tint(P.gold, 0.12)],
            ),
            border: Border.all(color: P.gold.withValues(alpha: 0.6), width: 3),
            boxShadow: [
              BoxShadow(
                color: P.gold.withValues(alpha: 0.35),
                blurRadius: 40,
                spreadRadius: 4,
              ),
            ],
          ),
          child: const Icon(
            Icons.emoji_events_rounded,
            size: 72,
            color: P.gold,
          ),
        ),
      ),
    ),
  );
}

// ───────────────────────── Səhvləri düzəlt ─────────────────────────

/// Məşqdə hər sualın üstündə: bu sualda əvvəl səhv edilən sözlərin izahı.
class _TeachCard extends StatelessWidget {
  final int lesson;
  final List<String> words;
  const _TeachCard({required this.lesson, required this.words});

  @override
  Widget build(BuildContext context) {
    final c = appState.playful ? P.gold : C.gold;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
      decoration: BoxDecoration(
        color: tint(c, 0.10),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.withValues(alpha: 0.45), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lightbulb_rounded, color: c, size: 18),
              const SizedBox(width: 6),
              Text(
                'YADDA SAXLA · DƏRS $lesson',
                style: ui(
                  12,
                  color: c,
                  weight: FontWeight.w800,
                ).copyWith(letterSpacing: 0.8),
              ),
            ],
          ),
          WordGlossList(words),
        ],
      ),
    );
  }
}

class PracticeResultScreen extends StatelessWidget {
  final int lesson, fixed, heartsBack;
  final List<String> words;

  /// Səhvlər düzələndə tamamlanan səviyyə (null — gözləyən səviyyə yox idi).
  final int? completedLevel;
  final bool openedNext;
  final PathUnit? unitDone;
  const PracticeResultScreen({
    super.key,
    required this.lesson,
    required this.fixed,
    required this.heartsBack,
    required this.words,
    this.completedLevel,
    this.openedNext = false,
    this.unitDone,
  });

  @override
  Widget build(BuildContext context) {
    final fun = appState.playful;
    final done = completedLevel;
    final next = done == null || appState.outOfHearts
        ? null
        : appState.nextLevel(lesson);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ListView(
                  children: [
                    const SizedBox(height: 24),
                    Center(
                      child: PopIn(
                        child: Container(
                          width: 112,
                          height: 112,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: tint(P.red, 0.18),
                            border: Border.all(
                              color: P.red.withValues(alpha: 0.6),
                              width: 3,
                            ),
                          ),
                          child: const Icon(
                            Icons.favorite_rounded,
                            size: 56,
                            color: P.red,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Səhvlər düzəldildi!',
                      textAlign: TextAlign.center,
                      style: ui(26, weight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Dərs $lesson',
                      textAlign: TextAlign.center,
                      style: ui(14, color: C.muted),
                    ),
                    if (done != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        [
                          '${levelOrdinal(done)} tamamlandı!',
                          if (openedNext) '${lessonLabel(lesson + 1)} açıldı!',
                        ].join('\n'),
                        textAlign: TextAlign.center,
                        style: ui(
                          16,
                          color: P.green,
                          weight: FontWeight.w700,
                          height: 1.4,
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    if (fun)
                      Row(
                        children: [
                          Expanded(
                            child: _FunStat(
                              '+$heartsBack',
                              'Ürək',
                              Icons.favorite_rounded,
                              P.red,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _FunStat(
                              '+${fixed * 2}',
                              'XP',
                              Icons.bolt_rounded,
                              P.gold,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _FunStat(
                              '${words.length}',
                              'Söz',
                              Icons.translate_rounded,
                              P.blue,
                            ),
                          ),
                        ],
                      )
                    else
                      Row(
                        children: [
                          Expanded(
                            child: _Stat('$fixed', 'Düzəldildi', C.accent),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _Stat('${words.length}', 'Söz', C.text),
                          ),
                        ],
                      ),
                    if (words.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      const SectionLabel('Öyrəndiyin sözlər'),
                      Panel(child: WordGlossList(words)),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (next != null) ...[
                PrimaryButton(
                  '${levelOrdinal(next)}: ${levelName(next)}',
                  onPressed: () => _leaveResult(
                    context,
                    unitDone,
                    (_) => ExerciseScreen(lesson: lesson, level: next),
                  ),
                ),
                const SizedBox(height: 10),
                _TextAction(
                  'Ana səhifə',
                  color: C.muted,
                  onPressed: () => _leaveResult(context, unitDone),
                ),
              ] else
                PrimaryButton(
                  'Ana səhifəyə qayıt',
                  onPressed: () => _leaveResult(context, unitDone),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dinləmə təmrininin dinamiki: açılanda bir dəfə özü oxuyur, toxunanda təkrar.
class _ListenSpeaker extends StatefulWidget {
  final String text;
  const _ListenSpeaker(this.text, {super.key});
  @override
  State<_ListenSpeaker> createState() => _ListenSpeakerState();
}

class _ListenSpeakerState extends State<_ListenSpeaker> {
  String get _asset => ttsAsset(widget.text);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && AppAudio.instance.playing.value != _asset) {
        AppAudio.instance.toggle(_asset);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!appState.playful) return PlayButton(size: 96, asset: _asset);
    return ValueListenableBuilder<String?>(
      valueListenable: AppAudio.instance.playing,
      builder: (context, now, _) => Chunky(
        onTap: () => AppAudio.instance.toggle(_asset),
        color: P.blue,
        depth: 6,
        radius: const BorderRadius.all(Radius.circular(28)),
        padding: const EdgeInsets.all(30),
        child: Icon(
          now == _asset ? Icons.graphic_eq_rounded : Icons.volume_up_rounded,
          size: 52,
          color: Colors.white,
        ),
      ),
    );
  }
}

/// "Təkrar" hissəsinin nəticəsi.
class ReviewResultScreen extends StatelessWidget {
  final String title;

  /// Başlığın altındakı sətrin əvvəli ("Təkrar · Sözlər", "Quran məşqi · Bölmə 1").
  final String kicker;
  final int correct, total, xp;
  final bool heart;
  final List<String> missed;
  const ReviewResultScreen({
    super.key,
    required this.title,
    this.kicker = 'Təkrar',
    required this.correct,
    required this.total,
    required this.xp,
    required this.heart,
    required this.missed,
  });

  @override
  Widget build(BuildContext context) {
    final fun = appState.playful;
    final great = correct * 10 >= total * 7;
    final color = great ? P.green : P.gold;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ListView(
                  children: [
                    const SizedBox(height: 24),
                    Center(
                      child: PopIn(
                        child: Container(
                          width: 112,
                          height: 112,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: tint(color, 0.18),
                            border: Border.all(
                              color: color.withValues(alpha: 0.6),
                              width: 3,
                            ),
                          ),
                          child: Icon(
                            great
                                ? Icons.task_alt_rounded
                                : Icons.replay_rounded,
                            size: 56,
                            color: color,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      great ? 'Hissə tamamlandı!' : 'Yaxşı cəhd!',
                      textAlign: TextAlign.center,
                      style: ui(26, weight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$kicker · $title',
                      textAlign: TextAlign.center,
                      style: ui(14, color: C.muted),
                    ),
                    const SizedBox(height: 24),
                    if (fun)
                      Row(
                        children: [
                          Expanded(
                            child: _FunStat(
                              '$correct/$total',
                              'Düz',
                              Icons.check_circle_rounded,
                              P.green,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _FunStat(
                              '+$xp',
                              'XP',
                              Icons.bolt_rounded,
                              P.gold,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _FunStat(
                              heart ? '+1' : '0',
                              'Ürək',
                              Icons.favorite_rounded,
                              P.red,
                            ),
                          ),
                        ],
                      )
                    else
                      Row(
                        children: [
                          Expanded(
                            child: _Stat('$correct/$total', 'Düz', C.accent),
                          ),
                          const SizedBox(width: 10),
                          Expanded(child: _Stat('+$xp', 'XP', C.gold)),
                        ],
                      ),
                    if (!great) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Ürək üçün ən azı ${(total * 7 / 10).ceil()} düz cavab lazımdır.',
                        textAlign: TextAlign.center,
                        style: ui(13, color: C.muted),
                      ),
                    ],
                    if (missed.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      const SectionLabel('Səhvlər testinə əlavə olundu'),
                      Panel(child: WordGlossList(missed)),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              PrimaryButton('Davam', onPressed: () => Navigator.pop(context)),
            ],
          ),
        ),
      ),
    );
  }
}
