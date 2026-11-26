import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart' hide Badge;

import 'data/words.dart';
import 'data/imbuhan_words.dart';
import 'data/bunyi_words.dart';
import 'data/topic_notes.dart';
import 'ui/topic_tutorial.dart';
import 'ui/imbuhan_map.dart';
import 'ui/bunyi_islands_map.dart';
import 'game/engine.dart';
import 'game/stage_bonus.dart';
import 'ui/reward_puzzle.dart';
import 'ui/home_topic_dropdown.dart';
import 'ui/profile_home.dart';
import 'ui/scoreboard.dart';
import 'services/platform.dart';
import 'services/progress.dart';
import 'ui/widgets.dart';
import 'ui/hero_scene.dart';
import 'ui/word_bank_panel.dart';
import 'ui/game_viewport.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureGameOrientation();
  final progress = Progress(PlatformBridge());
  await progress.load();
  runApp(SilangJawiApp(progress: progress));
}

class SilangJawiApp extends StatelessWidget {
  const SilangJawiApp({super.key, required this.progress});
  final Progress progress;
  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Mari Belajar Jawi Tahun 3',
        builder: (_, child) =>
            GameViewport(child: child ?? const SizedBox.shrink()),
        theme: ThemeData(
          useMaterial3: true,
          fontFamily: 'Nunito',
          colorScheme: ColorScheme.fromSeed(seedColor: teal),
          scaffoldBackgroundColor: const Color(0xffb1e7e8),
          textTheme: const TextTheme(
            bodyMedium: TextStyle(color: ink),
            bodyLarge: TextStyle(color: ink),
          ),
        ),
        home: Adventure(progress: progress),
      );
}

enum Screen {
  home,
  tutorial,
  comingSoon,
  heroSelect,
  scoreboard,
  chapters,
  levels,
  puzzle,
  boss,
  settings,
  dictionary,
  practice,
  wordPractice,
  result,
}

class Adventure extends StatefulWidget {
  const Adventure({super.key, required this.progress});
  final Progress progress;
  @override
  State<Adventure> createState() => _AdventureState();
}

class _AdventureState extends State<Adventure> with WidgetsBindingObserver {
  Progress get progress => widget.progress;
  Screen screen = Screen.home;
  int selectedTopic = 2;
  int tutorialPage = 0;
  bool continueToTopicAfterLogin = false;
  Screen settingsReturn = Screen.home;
  final random = Random();
  late final Timer ticker;
  PuzzleSession? puzzle;
  BossBattle? boss;
  bool modal = false, paused = false, resultWon = true, saving = false;
  int chapter = 0, level = 0, attempt = 0, resultStars = 0, resultScore = 0;
  int dictionaryFilter = 2;
  JawiWord? practice;
  List<String> practiceInput = [], practiceBank = [];
  int practiceCorrect = 0;
  bool showPracticeAnswer = false;
  String status = '';
  bool attacking = false;
  int attackSerial = 0, attackDamage = 0;
  String attackWord = '';
  late final TextEditingController playerNameController;
  String selectedHero = 'boy';
  String? nameError;
  int resultScoreGain = 0;
  final stageBonus = StageBonus();
  bool newPuzzlePiece = false;
  bool get isImbuhan => selectedTopic == 0;
  bool get isBunyi => selectedTopic == 1;
  bool get isJourney => selectedTopic < 2;
  String get journeyGameId => isImbuhan ? 'topik1_imbuhan' : 'topik2_bunyi';
  String get journeyName =>
      isImbuhan ? 'Misi Kata Imbuhan' : 'Misi Pulau Bunyi';
  String get bankTitle => isImbuhan
      ? 'Bank Perkataan Imbuhan'
      : isBunyi
          ? 'Bank Perkataan Topik 2'
          : 'Bank Perkataan';
  int get originOffset => isImbuhan
      ? 2
      : isBunyi
          ? 5
          : 0;
  Map<String, int> get topicStars => isJourney
      ? progress.current.games[journeyGameId]?.stars ?? <String, int>{}
      : progress.stars;
  List<JawiWord> get topicWords => isImbuhan
      ? imbuhanWords
      : isBunyi
          ? bunyiWords
          : words;
  List<String> get bankFilters => isImbuhan
      ? const ['Awalan', 'Akhiran', 'Apitan', 'Semua']
      : isBunyi
          ? const ['Diftong', 'Kata Ganda', 'Vokal Berganding', 'Semua']
          : const ['Arab', 'Inggeris', 'Semua'];
  int get allWordsFilter => bankFilters.length - 1;
  List<JawiWord> wordPool(int group) => group == allWordsFilter
      ? topicWords
      : isImbuhan
          ? imbuhanChapterWords(group)
          : isBunyi
              ? bunyiChapterWords(group)
              : chapterWords(group);
  bool stageOpen(int c, int l) => isJourney
      ? (c == 0 && l == 0 ||
          topicStars.containsKey(l == 0 ? '${c - 1}-5' : '$c-${l - 1}'))
      : progress.levelOpen(c, l);
  void startMapStage(int index) {
    final c = index ~/ 6, l = index % 6;
    if (!stageOpen(c, l)) return;
    chapter = c;
    startLevel(l);
  }

  final titles = const [
    'Serapan Bahasa Arab',
    'Serapan Bahasa Inggeris',
    'Serapan Campuran'
  ];
  final categories = const [
    'Serapan Arab',
    'Serapan Inggeris',
    'Cabaran Campuran',
  ];

  @override
  void initState() {
    super.initState();
    playerNameController = TextEditingController(text: progress.playerName);
    selectedHero = progress.hero;
    WidgetsBinding.instance.addObserver(this);
    ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted ||
          screen != Screen.boss ||
          modal ||
          attacking ||
          paused ||
          boss == null ||
          boss!.over) return;
      final timedOut = boss!.tick();
      setState(() {
        if (timedOut)
          status = 'Masa tamat! Satu hati hilang. Perkataan baharu.';
      });
      if (timedOut) unawaited(progress.bridge.effect(false, progress.effects));
      if (boss!.lost) unawaited(finish(false));
    });
  }

  @override
  void dispose() {
    playerNameController.dispose();
    ticker.cancel();
    WidgetsBinding.instance.removeObserver(this);
    unawaited(progress.bridge.music(0));
    unawaited(progress.bridge.stopSpeech());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      if (mounted)
        setState(() {
          paused = true;
        });
      unawaited(progress.bridge.music(0));
      unawaited(progress.bridge.stopSpeech());
    }
  }

  void navigate(Screen next) {
    setState(() {
      if (next == Screen.home) attacking = false;
      screen = next;
      status = '';
      paused = false;
    });
    unawaited(progress.bridge.music(progress.music));
  }

  void openSettings() {
    if (attacking) return;
    settingsReturn = screen;
    navigate(Screen.settings);
  }

  void resume() {
    setState(() {
      paused = false;
    });
    unawaited(progress.bridge.music(progress.music));
  }

  Future<void> saveSettings() async {
    await progress.save();
    if (!mounted) return;
    navigate(settingsReturn);
    if (!progress.storageAvailable)
      message(
        'Tetapan digunakan untuk sesi ini. Simpanan peranti tidak tersedia.',
      );
  }

  void message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), duration: const Duration(seconds: 3)),
    );
  }

  Future<void> speak(JawiWord word) async {
    if (!progress.speech) {
      message('Hidupkan Audio Sebutan dalam Tetapan.');
      return;
    }
    final ok = await progress.bridge.speak(word.rumi);
    if (!ok && mounted)
      message(
        'Suara Bahasa Melayu tidak tersedia. Baca petunjuk Rumi: ${word.rumi}.',
      );
  }

  Future<T?> dialog<T>(Widget child) async {
    final previousModal = modal;
    modal = true;
    try {
      return await showDialog<T>(
        context: context,
        barrierDismissible: false,
        builder: (_) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(18),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 510),
            child: SingleChildScrollView(child: Paper(child: child)),
          ),
        ),
      );
    } finally {
      modal = previousModal;
    }
  }

  Future<void> howTo() async {
    if (modal || attacking) return;
    await dialog<void>(
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Jom mengembara!',
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 14),
          Text(
            isBunyi
                ? '1. Jelajah Pulau Diftong, Pulau Kata Ganda dan Pulau Vokal Berganding. Selesaikan 5 silang kata dan 1 bos di setiap pulau untuk membuka pulau seterusnya.\n\n2. Isi huruf mendatar dari kanan ke kiri, menegak dari atas ke bawah. Semak jawapan. Sempang tidak diisi dalam petak; ejaan penuh kekal dalam bank dan kad bacaan.\n\n3. Bank perkataan dan latihan menggunakan senarai Topik 2 sahaja. Latihan bebas tidak menambah markah tahap.\n\n4. Bos akhir mencampurkan ketiga-tiga kategori. Ejaan betul menghasilkan serangan kilat. Bonus ×2 boleh digunakan sekali setiap percubaan.\n\n5. Skor terbaik setiap tahap masuk ke Scoreboard pemain bersama Topik 1 dan 3.'
                : isImbuhan
                    ? '1. Log masuk di Home dan pilih Topik 1. Jelajah Taman Awalan, Desa Akhiran dan Kota Apitan mengikut urutan. Setiap kawasan mempunyai 5 silang kata dan 1 bos.\n\n2. Pilih petunjuk. Isi huruf mendatar dari kanan ke kiri, atau menegak dari atas ke bawah. Tekan Semak.\n\n3. Selesaikan tahap untuk membuka nod seterusnya pada peta. Bos akhir mencampurkan awalan, akhiran dan apitan. Ejaan betul menyerang dengan kilat; salah atau masa tamat mengurangkan hati.\n\n4. Ikon buku membuka bank 57 perkataan imbuhan. Ikon latihan membuka latihan perkataan dan ejaan. Latihan bebas tidak menambah markah tahap.\n\n5. Bonus ×2 menggandakan markah jawapan betul seterusnya, sekali setiap percubaan. Skor terbaik tahap menyumbang kepada Scoreboard bersama topik lain.'
                    : '1. Tekan Log In & Pilih Hero di Home. Selepas log masuk, pilih Topik 3, kemudian pilih bab dan tahap. Topik 1 ialah permainan imbuhan; Topik 2 ialah permainan diftong, kata ganda dan vokal berganding. Ikon profil di Home boleh digunakan untuk Log Out. Nama sama menyambung profil yang sama. Lengkapkan 5 silang kata untuk membuka zombi bab itu.\n\n2. Pilih petunjuk atau petak. Masukkan satu huruf setiap petak. Mendatar: kanan ke kiri. Menegak: atas ke bawah.\n\n3. Tekan Semak. Huruf persilangan yang betul akan dikunci. Anda mendapat 3 bantuan huruf bagi setiap silang kata.\n\n4. Lawan zombi dengan mengeja perkataan. Bank huruf boleh ditekan berulang kali. Ejaan salah atau masa tamat menghilangkan satu hati.\n\n5. Tewaskan kedua-dua zombi untuk membuka bab campuran dan bos akhir!\n\n6. Setiap tahap selesai memberi satu kepingan puzzle. Kumpul 6 kepingan setiap bab untuk melengkapkan gambar misteri terus pada kad bab. Tahap berulang tidak memberi kepingan tambahan.\n\n7. Aktifkan Bonus ×2 sekali setiap percubaan untuk menggandakan markah jawapan betul seterusnya.',
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 20),
          GameButton(
            'Faham, jom!',
            onTap: () => Navigator.pop(context),
            icon: Icons.check_circle,
          ),
        ],
      ),
    );
  }

  Future<void> back() async {
    if (attacking) return;
    if (screen == Screen.tutorial) {
      if (tutorialPage > 0) {
        setState(() => tutorialPage--);
      } else {
        navigate(Screen.home);
      }
      return;
    }
    if (screen == Screen.puzzle || screen == Screen.boss) {
      final leave = await dialog<bool>(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.pause_circle, size: 50, color: teal),
            const Text(
              'Keluar daripada tahap?',
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 10),
            const Text(
              'Tahap yang sudah selesai kekal disimpan. Percubaan tahap ini akan bermula semula.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                GameButton(
                  'Sambung',
                  onTap: () => Navigator.pop(context, false),
                  color: green,
                ),
                GameButton(
                  'Keluar',
                  onTap: () => Navigator.pop(context, true),
                  color: red,
                ),
              ],
            ),
          ],
        ),
      );
      if (leave == true && mounted) navigate(Screen.levels);
      return;
    }
    if (screen == Screen.settings) {
      await saveSettings();
      return;
    }
    if (screen == Screen.levels || screen == Screen.result) {
      navigate(Screen.chapters);
      return;
    }
    if (screen == Screen.dictionary) {
      navigate(progress.hasPlayer ? Screen.chapters : Screen.home);
      return;
    }
    if (screen == Screen.wordPractice) {
      navigate(Screen.chapters);
      return;
    }
    if (screen == Screen.practice) {
      navigate(Screen.dictionary);
      return;
    }
    navigate(Screen.home);
  }

  void startLevel(int index) {
    if (!progress.hasPlayer) {
      beginAdventure();
      return;
    }
    if (!stageOpen(chapter, index)) return;
    attacking = false;
    attackWord = '';
    attackDamage = 0;
    stageBonus.reset();
    newPuzzlePiece = false;
    level = index;
    attempt++;
    if (index == 5) {
      boss = BossBattle(
          chapter: chapter,
          seed: random.nextInt(1000000),
          wordGroups: isJourney
              ? (chapter == 2
                  ? List.generate(3, wordPool)
                  : [wordPool(chapter)])
              : null);
      navigate(Screen.boss);
      return;
    }
    final pool = wordPool(chapter);
    // Early rounds prefer shorter spellings; all words remain available in practice.
    final maximum = index < 2
        ? 5
        : index < 4
            ? 7
            : 20;
    final eligible = pool.where((w) => lettersOf(w).length <= maximum).toList();
    final count = 3 + index ~/ 2;
    puzzle = PuzzleSession(
      Crossword.generate(
        eligible.length >= count ? eligible : pool,
        count,
        chapter * 10000 + index * 500 + attempt * 71,
      ),
    );
    puzzle!.select(0);
    navigate(Screen.puzzle);
  }

  Future<void> finish(bool won) async {
    if (saving || screen == Screen.result) return;
    saving = true;
    final stars = level == 5 ? boss!.stars : puzzle!.stars;
    final score = level == 5 ? boss!.score : puzzle!.score;
    newPuzzlePiece =
        !isJourney && won && !progress.rewardPieces(chapter).contains(level);
    final oldTotal = progress.totalScore;
    if (won) {
      if (isJourney) {
        await progress.finishGameStage(
            journeyGameId, '$chapter-$level', stars, score);
      } else {
        await progress.finish(chapter, level, stars, score);
      }
    }
    resultScoreGain = progress.totalScore - oldTotal;
    if (!mounted) return;
    setState(() {
      resultWon = won;
      resultStars = won ? stars : 0;
      resultScore = score;
      screen = Screen.result;
      saving = false;
    });
    unawaited(progress.bridge.effect(won, progress.effects));
  }

  Future<void> checkPuzzle() async {
    final p = puzzle!;
    if (modal || p.activeSolved) return;
    final scoreBefore = p.score;
    final correct = p.check();
    final extra = correct ? stageBonus.apply(p.score - scoreBefore) : 0;
    p.score += extra;
    if (correct) {
      progress.learned.add(p.active.word.rumi);
      unawaited(progress.save());
    }
    unawaited(progress.bridge.effect(correct, progress.effects));
    setState(() {});
    await dialog<void>(
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            correct ? Icons.check_circle : Icons.refresh_rounded,
            color: correct ? green : red,
            size: 70,
          ),
          Text(
            correct ? 'Betul!' : 'Cuba Lagi!',
            style: TextStyle(
              fontSize: 38,
              fontWeight: FontWeight.w900,
              color: correct ? green : red,
            ),
          ),
          if (correct) ...[
            JawiText(p.active.word.jawi, size: 40),
            Text(
              p.active.word.rumi,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            Badge(
                extra > 0
                    ? '+${p.score - scoreBefore} mata • Bonus ×2!'
                    : '+10 mata',
                icon: Icons.stars),
            const StarRow(3, size: 44),
          ] else ...[
            const Text(
              'Semak susunan huruf Jawi. Kamu boleh!',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 15),
            GameButton(
              'Dengar Sebutan',
              onTap: () {
                unawaited(speak(p.active.word));
              },
              compact: true,
              color: teal,
              icon: Icons.volume_up,
            ),
          ],
          const SizedBox(height: 20),
          GameButton(
            correct ? 'Teruskan' : 'Cuba Semula',
            color: correct ? green : gold,
            onTap: () => Navigator.pop(context),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (p.complete) {
      await finish(true);
    } else if (correct) {
      setState(() {
        p.select(
          p.puzzle.entries.indexWhere((x) => !p.solved.contains(x.number - 1)),
        );
      });
    }
  }

  Future<void> attack() async {
    if (modal || paused || attacking || boss!.over || saving) return;
    final b = boss!;
    if (b.input.length < lettersOf(b.current).length) {
      message('Lengkapkan semua petak dahulu.');
      return;
    }
    final word = b.current;
    final scoreBefore = b.score;
    final damage = b.attack();
    final extra = damage > 0 ? stageBonus.apply(b.score - scoreBefore) : 0;
    b.score += extra;
    if (damage > 0) {
      progress.learned.add(word.rumi);
      unawaited(progress.save());
    }
    unawaited(progress.bridge.effect(damage > 0, progress.effects));
    setState(() {
      status = damage > 0
          ? 'Tepat! −$damage nyawa zombi • Kombo ${b.combo}${extra > 0 ? ' • Bonus +$extra mata!' : ''}'
          : 'Ejaan belum tepat. −1 hati. Cuba semula!';
    });
    if (damage > 0) {
      setState(() {
        attacking = true;
        attackWord = word.jawi;
        attackDamage = damage;
        attackSerial++;
      });
      return; // Arena calls completeAttack after the final impact.
    }
    if (b.over) {
      await finish(b.won);
      return;
    }
    if (damage == 0) {
      await dialog<void>(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.favorite_border, color: red, size: 52),
            const Text(
              'Cuba Lagi!',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900),
            ),
            Text('Satu hati hilang. Baki ${b.hearts} hati.'),
            const SizedBox(height: 12),
            const Text('Perhatikan ejaan ini sebelum mencuba semula.'),
            JawiText(word.jawi, size: 36),
            Text(word.rumi),
            const SizedBox(height: 18),
            GameButton(
              'Saya sedia',
              onTap: () => Navigator.pop(context),
              color: green,
            ),
          ],
        ),
      );
    }
  }

  void completeAttack(int serial) {
    if (!mounted ||
        screen != Screen.boss ||
        serial != attackSerial ||
        !attacking) return;
    setState(() {
      attacking = false;
    });
    if (boss!.over) unawaited(finish(boss!.won));
  }

  void startPractice(JawiWord word) {
    if (!progress.hasPlayer) {
      beginAdventure();
      return;
    }
    practice = word;
    practiceInput = [];
    showPracticeAnswer = false;
    practiceBank = {...lettersOf(word), ...'ابتسمنكو'.split('')}.toList()
      ..shuffle(random);
    navigate(Screen.practice);
  }

  void checkPractice() {
    if (showPracticeAnswer) return;
    if (practiceInput.length < lettersOf(practice!).length) {
      message('Lengkapkan semua petak dahulu.');
      return;
    }
    final correct =
        normalizeJawi(practiceInput.join()) == normalizeJawi(practice!.jawi);
    setState(() {
      status = correct
          ? 'Betul! Teruskan mengumpul perkataan.'
          : 'Belum tepat. Padam dan cuba lagi.';
      if (correct) {
        practiceCorrect++;
        showPracticeAnswer = true;
      }
    });
    unawaited(progress.bridge.effect(correct, progress.effects));
    if (correct) {
      progress.learned.add(practice!.rumi);
      unawaited(progress.save());
    }
  }

  @override
  Widget build(BuildContext context) {
    final content = switch (screen) {
      Screen.home => home(),
      Screen.tutorial => TopicTutorial(
          topic: selectedTopic,
          page: tutorialPage,
          hero: progress.hero,
          playerName: progress.playerName,
          onBack: () => setState(() {
            if (tutorialPage > 0) tutorialPage--;
          }),
          onNext: nextTutorialPage,
          onSkip: finishTutorial,
        ),
      Screen.comingSoon =>
        scrollPage(TopicComingSoon(topic: selectedTopic), maxWidth: 700),
      Screen.heroSelect => heroSelection(),
      Screen.scoreboard => ScoreboardPanel(progress: progress),
      Screen.chapters => isJourney ? imbuhanMap() : chapters(),
      Screen.levels => isJourney ? imbuhanMap() : levels(),
      Screen.puzzle => puzzleScreen(),
      Screen.boss => bossScreen(),
      Screen.settings => settings(),
      Screen.dictionary => dictionary(),
      Screen.practice => practiceScreen(),
      Screen.wordPractice => wordPracticeScreen(),
      Screen.result => isJourney ? imbuhanResult() : result(),
    };
    return PopScope(
      canPop: screen == Screen.home,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && !modal) unawaited(back());
      },
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              MediaQuery.sizeOf(context).height >
                      MediaQuery.sizeOf(context).width
                  ? 'assets/art/island_portrait.png'
                  : 'assets/art/island_clear.png',
              fit: BoxFit.cover,
              alignment: Alignment.bottomCenter,
              errorBuilder: (_, error, trace) =>
                  const ColoredBox(color: Color(0xff77cfd8)),
            ),
            if (screen != Screen.home)
              const ColoredBox(color: Color(0x3d003f52)),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    header(),
                    const SizedBox(height: 12),
                    Expanded(
                      child: MediaQuery(
                        data: MediaQuery.of(context).copyWith(
                          textScaler: TextScaler.linear(progress.textScale),
                        ),
                        child: content,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (paused)
              ColoredBox(
                color: const Color(0xaa123d48),
                child: Center(
                  child: Paper(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.pause_circle, size: 56, color: teal),
                        const Text(
                          'Permainan Dijeda',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 16),
                        GameButton(
                          'Sambung',
                          onTap: resume,
                          icon: Icons.play_arrow,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> goHome() async {
    if (modal || saving) return;
    if (screen == Screen.settings) await progress.save();
    await progress.bridge.stopSpeech();
    if (!mounted) return;
    navigate(Screen.home);
  }

  Future<void> openWordBank() async {
    if (modal || attacking) return;
    final previousModal = modal;
    modal = true;
    try {
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (popupContext) => LayoutBuilder(builder: (_, constraints) {
          // showDialog already accounts for the software keyboard via viewInsets.
          final height = max(140.0, constraints.maxHeight - 32);
          return Dialog(
            insetPadding: const EdgeInsets.all(12),
            backgroundColor: Colors.transparent,
            child: SizedBox(
              width: 760,
              height: height,
              child: MediaQuery(
                data: MediaQuery.of(popupContext).copyWith(
                    textScaler: TextScaler.linear(progress.textScale)),
                child: Paper(
                  padding: 12,
                  child: WordBankPanel(
                    source: topicWords,
                    filterLabels: bankFilters,
                    originOffset: originOffset,
                    title: bankTitle,
                    learned: progress.learned,
                    onSpeak: speak,
                    initialFilter: allWordsFilter,
                    onClose: () => Navigator.of(popupContext).pop(),
                  ),
                ),
              ),
            ),
          );
        }),
      );
    } finally {
      modal = previousModal;
      unawaited(progress.bridge.stopSpeech());
    }
  }

  Widget header() => LayoutBuilder(builder: (_, constraints) {
        Widget roundAction(
                String label, IconData icon, VoidCallback onTap, String key) =>
            IconButton.filled(
              key: ValueKey(key),
              tooltip: label,
              onPressed: onTap,
              icon: Icon(icon, size: 24),
              style: IconButton.styleFrom(
                backgroundColor: teal,
                foregroundColor: Colors.white,
                fixedSize: const Size(48, 48),
                padding: const EdgeInsets.all(12),
                shape: const CircleBorder(),
                side: const BorderSide(color: Color(0xffb7e6e2), width: 1.5),
              ),
            );

        final brand = Row(mainAxisSize: MainAxisSize.min, children: [
          if (screen != Screen.home) ...[
            roundAction('Kembali', Icons.arrow_back_rounded, () {
              unawaited(back());
            }, 'backShortcut'),
            const SizedBox(width: 8),
          ],
          Badge(isJourney ? 'JELAJAH JAWI' : 'SILANGJAWI', icon: Icons.explore),
        ]);
        final stars = Badge(
            '${progress.hasPlayer ? progress.totalStars : 0}/162',
            icon: Icons.star);

        if (screen == Screen.tutorial) {
          return Row(children: [
            roundAction('Kembali', Icons.arrow_back_rounded, () {
              unawaited(back());
            }, 'backShortcut'),
            const SizedBox(width: 8),
            roundAction('Home', Icons.home_rounded, () {
              unawaited(goHome());
            }, 'homeShortcut'),
            const Spacer(),
            stars,
          ]);
        }

        if (screen == Screen.home) {
          return Align(
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  stars,
                  const SizedBox(width: 8),
                  IconButton(
                      key: const ValueKey('profileShortcut'),
                      tooltip: progress.hasPlayer
                          ? 'Profil ${progress.playerName}'
                          : 'Log In Pemain',
                      onPressed: () => unawaited(openProfile()),
                      style: IconButton.styleFrom(
                          backgroundColor: teal,
                          padding: const EdgeInsets.all(3),
                          side: const BorderSide(
                              color: Color(0xffb7e6e2), width: 2)),
                      icon: progress.hasPlayer
                          ? HeroFace(
                              key: ValueKey('profileFace${progress.hero}'),
                              hero: progress.hero)
                          : const Icon(Icons.account_circle_rounded,
                              color: Colors.white, size: 36)),
                ],
              ));
        }

        final shortcuts = Wrap(spacing: 8, runSpacing: 8, children: [
          if (screen == Screen.chapters || screen == Screen.levels)
            roundAction('Latihan Perkataan', Icons.auto_stories_rounded,
                openWordPractice, 'practiceShortcut'),
          roundAction('Home', Icons.home_rounded, () {
            unawaited(goHome());
          }, 'homeShortcut'),
          roundAction('Cara Bermain', Icons.help_outline_rounded, () {
            unawaited(howTo());
          }, 'helpShortcut'),
          roundAction('Bank Perkataan', Icons.menu_book_rounded, () {
            unawaited(openWordBank());
          }, 'wordsShortcut'),
          if (screen != Screen.settings)
            roundAction('Tetapan', Icons.settings_rounded, openSettings,
                'settingsShortcut'),
        ]);

        if (constraints.maxWidth >= 720) {
          return Row(children: [
            brand,
            const Spacer(),
            shortcuts,
            const SizedBox(width: 12),
            stars,
          ]);
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [brand, stars],
            ),
            const SizedBox(height: 8),
            Align(alignment: Alignment.centerRight, child: shortcuts),
          ],
        );
      });
  Widget scrollPage(Widget child, {double maxWidth = 1100}) => LayoutBuilder(
        builder: (_, c) => usesLandscapeGameLayout(context)
            ? FitGamePanel(maxWidth: maxWidth, child: child)
            : SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: c.maxHeight),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: maxWidth),
                      child: child,
                    ),
                  ),
                ),
              ),
      );
  Widget home() => ProfileHome(
        loggedIn: progress.hasPlayer,
        selectedTopic: selectedTopic,
        onTopic: chooseTopic,
        onLogin: beginAdventure,
        onSettings: openSettings,
        onScoreboard: () => navigate(Screen.scoreboard),
      );

  void openSpellingPractice() {
    if (!progress.hasPlayer) {
      beginAdventure();
      return;
    }
    dictionaryFilter = screen == Screen.levels ? chapter : allWordsFilter;
    navigate(Screen.dictionary);
  }

  Future<void> openProfile() async {
    if (modal || saving) return;
    if (!progress.hasPlayer) {
      beginAdventure();
      return;
    }
    final action =
        await dialog<String>(Column(mainAxisSize: MainAxisSize.min, children: [
      HeroFace(hero: progress.hero, size: 70),
      const SizedBox(height: 10),
      Text(progress.playerName,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
      const SizedBox(height: 8),
      Text('${progress.totalScore} mata • ${progress.totalStars} bintang',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 19, color: teal)),
      const SizedBox(height: 8),
      const Text(
          'Satu profil untuk semua topik. Rekod disimpan pada peranti ini.',
          textAlign: TextAlign.center),
      const SizedBox(height: 20),
      Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          runSpacing: 12,
          children: [
            GameButton('Pilih Hero',
                compact: true,
                icon: Icons.person_rounded,
                onTap: () => Navigator.pop(context, 'hero')),
            GameButton('Log Out',
                key: const ValueKey('logoutButton'),
                compact: true,
                color: red,
                icon: Icons.logout_rounded,
                onTap: () => Navigator.pop(context, 'logout')),
            GameButton('Tutup',
                compact: true,
                color: cream,
                onTap: () => Navigator.pop(context)),
          ]),
    ]));
    if (!mounted) return;
    if (action == 'hero') beginAdventure();
    if (action == 'logout') await logoutPlayer();
  }

  Future<void> logoutPlayer() async {
    if (saving) return;
    setState(() {
      saving = true;
    });
    await progress.logout();
    if (!mounted) return;
    playerNameController.clear();
    selectedHero = 'boy';
    puzzle = null;
    boss = null;
    practice = null;
    practiceInput = [];
    practiceBank = [];
    practiceCorrect = 0;
    attacking = false;
    stageBonus.reset();
    setState(() {
      saving = false;
    });
    navigate(Screen.home);
    if (!progress.storageAvailable)
      message('Log keluar untuk sesi ini. Simpanan peranti tidak tersedia.');
  }

  void chooseTopic(int index) {
    if (saving) return;
    selectedTopic = index;
    chapter = 0;
    practice = null;
    practiceCorrect = 0;
    dictionaryFilter = allWordsFilter;
    openSelectedTopic();
  }

  void nextTutorialPage() {
    if (screen != Screen.tutorial) return;
    if (tutorialPage < topicNotes[selectedTopic].length - 1) {
      setState(() => tutorialPage++);
    } else {
      finishTutorial();
    }
  }

  void finishTutorial() {
    if (screen != Screen.tutorial) return;
    navigate(Screen.chapters);
  }

  void openSelectedTopic() {
    if (selectedTopic >= 0 && selectedTopic < 3) {
      if (!progress.hasPlayer) {
        message(
            'Log in nama dan pilih hero dahulu. Kemudian pilih topik di Home.');
        beginAdventure(forSelectedTopic: true);
      } else {
        tutorialPage = 0;
        navigate(Screen.tutorial);
      }
    } else {
      navigate(Screen.comingSoon);
    }
  }

  void beginAdventure({bool forSelectedTopic = false}) {
    if (saving) return;
    continueToTopicAfterLogin = forSelectedTopic;
    playerNameController.text = progress.playerName;
    selectedHero = progress.hero;
    nameError = null;
    navigate(Screen.heroSelect);
  }

  Future<void> confirmPlayer() async {
    if (saving || screen != Screen.heroSelect) return;
    final name = cleanPlayerName(playerNameController.text);
    if (name.isEmpty || name.runes.length > 24) {
      setState(() {
        nameError = 'Tulis nama kamu (1–24 aksara) dahulu.';
      });
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      saving = true;
      nameError = null;
    });
    await progress.selectPlayer(name, selectedHero);
    if (!mounted) return;
    setState(() {
      saving = false;
    });
    if (screen == Screen.heroSelect) {
      if (continueToTopicAfterLogin) {
        continueToTopicAfterLogin = false;
        openSelectedTopic();
      } else {
        navigate(Screen.home);
      }
      if (!progress.storageAvailable)
        message(
            'Profil untuk sesi ini sahaja. Simpanan peranti tidak tersedia.');
    }
  }

  Widget heroSelection() => scrollPage(
      Paper(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(progress.hasPlayer ? 'Profil & Pilih Hero' : 'Log In & Pilih Hero',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        const Text('Satu nama dan hero untuk semua topik permainan.',
            textAlign: TextAlign.center),
        const SizedBox(height: 16),
        TextField(
            controller: playerNameController,
            readOnly: progress.hasPlayer,
            key: const ValueKey('playerNameField'),
            maxLength: 24,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            onChanged: (_) {
              if (nameError != null)
                setState(() {
                  nameError = null;
                });
            },
            onSubmitted: (_) {
              unawaited(confirmPlayer());
            },
            decoration: InputDecoration(
                labelText: 'Nama pemain',
                hintText: 'Contoh: Aiman',
                errorText: nameError,
                prefixIcon: const Icon(Icons.person_outline),
                filled: true,
                fillColor: Colors.white,
                border: const OutlineInputBorder())),
        Text(
            progress.hasPlayer
                ? 'Untuk pemain lain, Log Out melalui ikon profil di Home.'
                : 'Nama sama menyambung profil lama. Guna nama berbeza untuk pemain baharu. Profil ini tidak menggunakan kata laluan.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12)),
        if (!progress.hasPlayer && progress.players.isNotEmpty)
          Padding(
              padding: const EdgeInsets.only(top: 10),
              child: SizedBox(
                  height: 40,
                  child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: progress.players.length,
                      separatorBuilder: (_, i) => const SizedBox(width: 8),
                      itemBuilder: (_, i) {
                        final profile = progress.players[i];
                        return ActionChip(
                            label: Text(profile.name),
                            avatar: const Icon(Icons.history, size: 18),
                            onPressed: () => setState(() {
                                  playerNameController.text = profile.name;
                                  selectedHero = profile.hero;
                                  nameError = null;
                                }));
                      }))),
        const SizedBox(height: 20),
        LayoutBuilder(
            builder: (_, c) => Wrap(
                alignment: WrapAlignment.center,
                spacing: 16,
                runSpacing: 16,
                children: ['boy', 'girl'].map((id) {
                  final selected = selectedHero == id;
                  final label = id == 'boy' ? 'Hero Lelaki' : 'Hero Perempuan';
                  return SizedBox(
                      width: c.maxWidth < 280
                          ? c.maxWidth
                          : min(280.0, (c.maxWidth - 16) / 2),
                      child: Column(children: [
                        AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            height: c.maxWidth < 470 ? 170 : 220,
                            width: double.infinity,
                            decoration: BoxDecoration(
                                color: selected
                                    ? const Color(0xffd2f0ec)
                                    : const Color(0xfff3ebd6),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: selected ? teal : Colors.transparent,
                                    width: 3)),
                            child: HeroAvatar(hero: id, active: false)),
                        const SizedBox(height: 12),
                        GameButton(
                            c.maxWidth < 470
                                ? (id == 'boy' ? 'Lelaki' : 'Perempuan')
                                : label,
                            compact: c.maxWidth < 470,
                            key: ValueKey('selectHero_$id'),
                            icon: c.maxWidth < 470
                                ? null
                                : selected
                                    ? Icons.check_circle
                                    : Icons.person,
                            color: selected ? teal : gold, onTap: () {
                          setState(() {
                            selectedHero = id;
                          });
                        }),
                      ]));
                }).toList())),
        const SizedBox(height: 24),
        GameButton(progress.hasPlayer ? 'Simpan Hero' : 'Log In',
            key: const ValueKey('confirmHero'),
            icon: Icons.arrow_forward,
            color: green,
            onTap: saving
                ? null
                : () {
                    unawaited(confirmPlayer());
                  }),
      ])),
      maxWidth: 730);

  void activateBonus() {
    if (modal ||
        paused ||
        attacking ||
        saving ||
        (screen != Screen.puzzle && screen != Screen.boss)) return;
    setState(() {
      stageBonus.activate();
    });
  }

  Widget powerUpPanel() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GameButton(
              stageBonus.armed
                  ? 'Bonus ×2 Aktif'
                  : stageBonus.used
                      ? 'Bonus Sudah Digunakan'
                      : 'Power-up: Bonus ×2',
              key: const ValueKey('stageBonusButton'),
              icon: Icons.auto_awesome,
              color: gold,
              compact: true,
              onTap: stageBonus.used || attacking || saving
                  ? null
                  : activateBonus),
          const SizedBox(height: 5),
          Text(
              stageBonus.armed
                  ? 'Jawapan betul seterusnya mendapat markah berganda.'
                  : stageBonus.used
                      ? 'Bonus tersedia semula pada percubaan tahap baharu.'
                      : 'Sekali setiap percubaan. Aktifkan sebelum menjawab.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11)),
        ],
      );

  Widget learningActions() => Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          runSpacing: 8,
          children: [
            GameButton('Bank Perkataan',
                compact: true,
                color: gold,
                icon: Icons.menu_book,
                onTap: () => unawaited(openWordBank())),
            GameButton('Latihan Perkataan',
                compact: true,
                color: gold,
                icon: Icons.auto_stories,
                onTap: openWordPractice),
          ]);
  Widget chapters() => scrollPage(
        Column(
          children: [
            learningActions(),
            const SizedBox(height: 12),
            const Text(
              'Pilih Bab Pengembaraan',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.w900,
                shadows: [Shadow(color: ink, blurRadius: 6)],
              ),
            ),
            const SizedBox(height: 8),
            Badge('${progress.playerName} • ${progress.totalScore} mata',
                icon: Icons.person),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (_, c) => Wrap(
                alignment: WrapAlignment.center,
                spacing: 18,
                runSpacing: 20,
                children: List.generate(3, (i) {
                  final open = progress.chapterOpen(i);
                  final done = progress.stars.keys
                      .where((k) => k.startsWith('$i-'))
                      .length;
                  return SizedBox(
                    width: c.maxWidth < 600
                        ? min(380, c.maxWidth)
                        : min(320, (c.maxWidth - 38) / 3),
                    child: Paper(
                      child: Column(
                        children: [
                          Badge(
                            'BAB ${i + 1}',
                            icon: i == 2 ? Icons.shield : Icons.sailing,
                          ),
                          const SizedBox(height: 12),
                          ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 72),
                            child: Center(
                                child: Text(
                              titles[i],
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 23,
                                fontWeight: FontWeight.w900,
                              ),
                            )),
                          ),
                          const SizedBox(height: 12),
                          RewardPuzzle(
                              chapter: i,
                              pieces: progress.rewardPieces(i),
                              compact: true),
                          const SizedBox(height: 10),
                          Text(
                            progress.rewardPieces(i).length == 6
                                ? '${rewardNames[i]} — Gambar lengkap!'
                                : '${progress.rewardPieces(i).length}/6 cebisan • Gambar misteri',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: teal, fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            open
                                ? '$done / 6 tahap selesai'
                                : 'Tewaskan bos Bab 1 & 2 dahulu.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 18),
                          GameButton(
                            open ? 'Jelajah' : 'Terkunci',
                            onTap: open
                                ? () {
                                    chapter = i;
                                    navigate(Screen.levels);
                                  }
                                : null,
                            icon: open ? Icons.arrow_forward : Icons.lock,
                            color: i == 2 ? red : gold,
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      );
  Widget levels() => scrollPage(
        Column(
          children: [
            learningActions(),
            const SizedBox(height: 12),
            Badge('BAB ${chapter + 1} • ${categories[chapter]}',
                icon: Icons.flag),
            const SizedBox(height: 10),
            Text(
              titles[chapter],
              style: const TextStyle(
                fontSize: 34,
                color: Colors.white,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 14,
              runSpacing: 16,
              alignment: WrapAlignment.center,
              children: List.generate(6, (i) {
                final open = progress.levelOpen(chapter, i),
                    count = progress.stars['$chapter-$i'] ?? 0;
                return SizedBox(
                  width: 190,
                  child: Paper(
                    padding: 16,
                    child: Column(
                      children: [
                        Icon(
                          !open
                              ? Icons.lock
                              : i == 5
                                  ? Icons.shield
                                  : Icons.grid_on,
                          color: i == 5 ? red : teal,
                          size: 38,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          i == 5
                              ? (chapter == 2 ? 'BOS AKHIR' : 'ZOMBI PENJAGA')
                              : 'Tahap ${i + 1}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        StarRow(count),
                        const SizedBox(height: 10),
                        Text(
                          i == 5
                              ? (chapter == 2
                                  ? '600 HP • 3 fasa'
                                  : '240 HP • 3 fasa')
                              : '${3 + i ~/ 2} kata bersilang',
                          style: const TextStyle(fontSize: 13),
                        ),
                        const SizedBox(height: 12),
                        GameButton(
                          open
                              ? (count > 0 ? 'Main Lagi' : 'Mula')
                              : 'Terkunci',
                          compact: true,
                          onTap: open ? () => startLevel(i) : null,
                          color: i == 5 ? red : gold,
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 20),
            const Paper(
              padding: 12,
              child: Text(
                'Selesaikan tahap mengikut urutan. Ulang tahap untuk mencari perkataan baharu dan mendapat lebih banyak bintang.',
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      );
  Widget puzzleScreen() {
    final p = puzzle!;
    return LayoutBuilder(
      builder: (_, c) {
        final board = Paper(
          padding: 14,
          child: Column(
            children: [
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 6,
                children: [
                  Badge('Tahap ${level + 1}'),
                  Badge(
                    '${p.solved.length}/${p.puzzle.entries.length} selesai',
                    icon: Icons.check,
                  ),
                  Badge('${p.score} mata', icon: Icons.star),
                ],
              ),
              const SizedBox(height: 10),
              Expanded(child: crosswordBoard()),
              Text(
                isBunyi
                    ? 'Mendatar: kanan ke kiri • Menegak: atas ke bawah\nSempang tidak perlu diisi dalam petak.'
                    : '← Mendatar: kanan ke kiri    ↓ Menegak: atas ke bawah',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
              ),
            ],
          ),
        );
        final controls = puzzleControls();
        if (isAndroidGame && c.maxWidth < 750 && c.maxHeight >= 480) {
          return Column(children: [
            Expanded(flex: 4, child: board),
            const SizedBox(height: 8),
            Expanded(flex: 6, child: FitGamePanel(child: controls)),
          ]);
        }
        if (c.maxWidth < 750 || c.maxHeight < 360)
          return ListView(
            children: [
              SizedBox(height: max(300, c.maxHeight * .6), child: board),
              const SizedBox(height: 14),
              controls,
            ],
          );
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: board),
            const SizedBox(width: 16),
            SizedBox(
              width: min(410, c.maxWidth * .42),
              child: usesLandscapeGameLayout(context)
                  ? FitGamePanel(child: controls)
                  : SingleChildScrollView(child: controls),
            ),
          ],
        );
      },
    );
  }

  Widget crosswordBoard() {
    final p = puzzle!, grid = puzzle!.puzzle;
    return LayoutBuilder(
      builder: (_, c) {
        final cell = min(
          58.0,
          min(c.maxWidth / grid.cols, c.maxHeight / grid.rows),
        );
        return Center(
          child: SizedBox(
            width: grid.cols * cell,
            height: grid.rows * cell,
            child: Stack(
              children: grid.answers.keys.map((point) {
                final active = p.active.cells.contains(point),
                    locked = p.locked(point);
                final cursor = active &&
                    p.active.cells[p.cursor] == point &&
                    !p.activeSolved;
                final starts =
                    grid.entries.where((x) => x.start == point).toList();
                return Positioned(
                  left: point.col * cell,
                  top: point.row * cell,
                  width: cell,
                  height: cell,
                  child: Semantics(
                    label:
                        'Petak baris ${point.row + 1}, lajur ${point.col + 1}',
                    button: true,
                    child: GestureDetector(
                      onTap: () => setState(() {
                        final candidates = grid.entries
                            .asMap()
                            .entries
                            .where(
                              (x) =>
                                  x.value.cells.contains(point) &&
                                  !p.solved.contains(x.key),
                            )
                            .toList();
                        if (candidates.isEmpty) return;
                        final next = candidates.firstWhere(
                          (x) => x.key != p.selected,
                          orElse: () => candidates.first,
                        );
                        p.select(next.key, cell: point);
                        // Explicit cell selection also allows correcting a filled square.
                        if (!p.locked(point))
                          p.cursor = p.active.cells.indexOf(point);
                      }),
                      child: Container(
                        margin: const EdgeInsets.all(1.4),
                        decoration: BoxDecoration(
                          color: locked
                              ? const Color(0xffc9eacb)
                              : active
                                  ? const Color(0xffffe5a2)
                                  : Colors.white,
                          borderRadius: BorderRadius.circular(7),
                          border: Border.all(
                            color: cursor ? teal : const Color(0xff9c895d),
                            width: cursor ? 3 : 1.3,
                          ),
                        ),
                        child: Stack(
                          children: [
                            Center(
                              child: JawiText(
                                p.input[point] ?? '',
                                size: cell * .5,
                              ),
                            ),
                            if (starts.isNotEmpty)
                              Positioned(
                                top: 1,
                                right: 3,
                                child: Text(
                                  starts.map((x) => x.number).join('/'),
                                  style: TextStyle(
                                    fontSize: max(8, cell * .18),
                                    fontWeight: FontWeight.w900,
                                    color: teal,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }

  Widget puzzleControls() {
    final p = puzzle!;
    final bank = {
      ...lettersOf(p.active.word),
      ...'ابتسمنكوي'.split(''),
    }.toList()
      ..sort();
    return Paper(
      padding: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Petunjuk',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 7),
          Wrap(
            spacing: 6,
            runSpacing: 7,
            children: List.generate(
              p.puzzle.entries.length,
              (i) => ChoiceChip(
                selected: p.selected == i,
                onSelected: (_) => setState(() {
                  p.select(i);
                }),
                label: Text(
                  '${i + 1} ${p.puzzle.entries[i].down ? '↓' : '←'} ${p.solved.contains(i) ? '✓' : ''}',
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Badge(p.active.word.category),
          const SizedBox(height: 10),
          Text(
            p.active.word.clue,
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            '${lettersOf(p.active.word).length} huruf • ${p.active.down ? 'Atas ke bawah' : 'Kanan ke kiri'}',
            style: const TextStyle(fontSize: 13),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () {
                unawaited(speak(p.active.word));
              },
              icon: const Icon(Icons.volume_up),
              label: const Text('Dengar perkataan'),
            ),
          ),
          const Divider(),
          LetterBank(
            letters: bank,
            enabled: !p.activeSolved,
            onTap: (s) => setState(() {
              p.type(s);
            }),
          ),
          const SizedBox(height: 16),
          powerUpPanel(),
          const SizedBox(height: 12),
          GameButton(
            p.activeSolved ? 'Sudah Betul ✓' : 'Semak Jawapan',
            color: green,
            icon: Icons.check_circle,
            onTap: p.activeSolved
                ? null
                : () {
                    unawaited(checkPuzzle());
                  },
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 8,
            children: [
              GameButton(
                'Padam',
                compact: true,
                color: cream,
                icon: Icons.backspace_outlined,
                onTap: p.activeSolved ? null : () => setState(p.clear),
              ),
              GameButton(
                'Bantu (${p.hints})',
                compact: true,
                color: gold,
                icon: Icons.lightbulb_outline,
                onTap: p.hints > 0 && !p.activeSolved
                    ? () => setState(() {
                          p.hint();
                        })
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget bossScreen() {
    final b = boss!;
    return LayoutBuilder(
      builder: (_, c) {
        final scene = Paper(
          padding: 16,
          color: const Color(0xe8fff7df),
          child: Column(
            children: [
              Text(
                chapter == 2 ? 'RAJA ZOMBI' : 'ZOMBI PENJAGA',
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                  color: red,
                ),
              ),
              const SizedBox(height: 8),
              HealthBar(label: 'Nyawa Zombi', value: b.hp, maximum: b.maxHp),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                alignment: WrapAlignment.center,
                children: [
                  Badge('Fasa ${b.phase} / 3', color: red),
                  Badge('Kombo ×${b.combo}', icon: Icons.bolt),
                  Badge('${b.correct} betul', icon: Icons.check),
                  Badge('${b.score} mata', icon: Icons.stars),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: TickerMode(
                  enabled: !paused,
                  child: BattleArena(
                    hero: progress.hero,
                    attackSerial: attackSerial,
                    attacking: attacking,
                    word: attackWord,
                    damage: attackDamage,
                    onAttackComplete: completeAttack,
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  6,
                  (i) => Icon(
                    i < b.hearts ? Icons.favorite : Icons.favorite_border,
                    color: red,
                    size: 27,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                status.isEmpty
                    ? 'Ejaan betul menyerang. Kombo menambah kuasa!'
                    : status,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        );
        final controls = AbsorbPointer(
            absorbing: attacking,
            child: Paper(
              padding: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Kalahkan Zombi!',
                          style: TextStyle(
                            fontSize: c.maxWidth < 500 ? 23 : 27,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => setState(() {
                          paused = true;
                        }),
                        tooltip: 'Jeda',
                        icon: const Icon(Icons.pause_circle),
                      ),
                    ],
                  ),
                  Text(isBunyi
                      ? 'Susun huruf sahaja; sempang tidak perlu diisi.'
                      : 'Susun huruf untuk mengeja perkataan ini.'),
                  const SizedBox(height: 12),
                  HealthBar(
                    label: 'Masa menjawab',
                    value: b.seconds,
                    maximum: b.timeLimit,
                    color: b.seconds <= 7 ? red : teal,
                  ),
                  const SizedBox(height: 14),
                  Center(
                      child: Badge(b.current.category, icon: Icons.translate)),
                  const SizedBox(height: 8),
                  Text(
                    b.current.rumi,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 31,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    b.current.clue,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13),
                  ),
                  const SizedBox(height: 13),
                  SpellingSlots(
                    input: b.input,
                    length: lettersOf(b.current).length,
                  ),
                  const SizedBox(height: 15),
                  LetterBank(
                    letters: b.bank,
                    onTap: (s) => setState(() {
                      b.type(s);
                    }),
                  ),
                  const SizedBox(height: 15),
                  powerUpPanel(),
                  const SizedBox(height: 12),
                  GameButton(
                    attacking ? 'Sedang menyerang…' : 'Serang!',
                    icon: Icons.bolt,
                    color: green,
                    onTap: saving || attacking
                        ? null
                        : () {
                            unawaited(attack());
                          },
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      GameButton(
                        'Padam',
                        compact: true,
                        color: cream,
                        onTap: () => setState(b.backspace),
                      ),
                      GameButton(
                        'Bantu (${b.hints})',
                        compact: true,
                        onTap: b.hints > 0
                            ? () => setState(() {
                                  b.reveal();
                                })
                            : null,
                      ),
                      IconButton(
                        onPressed: () {
                          unawaited(speak(b.current));
                        },
                        tooltip: 'Dengar sebutan',
                        icon: const Icon(Icons.volume_up, color: teal),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Huruf boleh digunakan berulang. Salah: −1 hati dan zombi pulih sedikit.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ));
        if (isAndroidGame && c.maxWidth < 750 && c.maxHeight >= 480) {
          return Column(children: [
            Expanded(
                flex: 4,
                child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: SizedBox(
                        width: c.maxWidth, height: 350, child: scene))),
            const SizedBox(height: 8),
            Expanded(flex: 6, child: FitGamePanel(child: controls)),
          ]);
        }
        if (c.maxWidth < 750 || c.maxHeight < 360)
          return ListView(
            children: [
              SizedBox(height: 350, child: scene),
              const SizedBox(height: 14),
              controls,
            ],
          );
        return Row(
          children: [
            Expanded(child: scene),
            const SizedBox(width: 16),
            SizedBox(
              width: min(480, c.maxWidth * .48),
              child: usesLandscapeGameLayout(context)
                  ? FitGamePanel(child: controls)
                  : SingleChildScrollView(child: controls),
            ),
          ],
        );
      },
    );
  }

  Widget settings() => scrollPage(
        Paper(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: Icon(Icons.settings, size: 42, color: teal)),
              const Text(
                'Tetapan',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 14),
              Text(
                'Muzik • ${(progress.music * 100).round()}%',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              Slider(
                value: progress.music,
                onChanged: (v) {
                  setState(() {
                    progress.music = v;
                  });
                  unawaited(progress.bridge.music(v));
                },
              ),
              Text(
                'Kesan Bunyi • ${(progress.effects * 100).round()}%',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              Slider(
                value: progress.effects,
                onChanged: (v) => setState(() {
                  progress.effects = v;
                }),
                onChangeEnd: (v) {
                  unawaited(progress.bridge.effect(true, v));
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Audio Sebutan'),
                subtitle: const Text(
                  'Sebutan Rumi Bahasa Melayu melalui suara peranti.',
                ),
                value: progress.speech,
                onChanged: (v) => setState(() {
                  progress.speech = v;
                }),
              ),
              const SizedBox(height: 12),
              const Text(
                'Saiz Tulisan',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              Wrap(
                spacing: 12,
                children: [.9, 1.0, 1.2]
                    .map(
                      (v) => ChoiceChip(
                        label: Text(
                          v == .9
                              ? 'Kecil'
                              : v == 1
                                  ? 'Biasa'
                                  : 'Besar',
                        ),
                        selected: progress.textScale == v,
                        onSelected: (_) => setState(() {
                          progress.textScale = v;
                        }),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 22),
              GameButton(
                'Simpan',
                icon: Icons.save,
                color: green,
                onTap: () {
                  unawaited(saveSettings());
                },
              ),
              const SizedBox(height: 12),
              const Text(
                'Kemajuan disimpan pada peranti ini. Muzik bermula selepas sentuhan pertama. Audio sebutan bergantung pada suara Bahasa Melayu yang dipasang.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
        maxWidth: 560,
      );
  Widget dictionary() => Paper(
        padding: 16,
        child: WordBankPanel(
          source: topicWords,
          filterLabels: bankFilters,
          originOffset: originOffset,
          title: bankTitle,
          learned: progress.learned,
          onSpeak: speak,
          initialFilter: dictionaryFilter,
          onFilterChanged: (value) {
            dictionaryFilter = value;
          },
          onPractice: startPractice,
        ),
      );

  Widget practiceScreen() => scrollPage(
        Paper(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Latihan Ejaan',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
              ),
              Center(child: Badge(practice!.category)),
              const SizedBox(height: 14),
              Text(
                practice!.rumi,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 32, fontWeight: FontWeight.w900),
              ),
              Text(practice!.clue, textAlign: TextAlign.center),
              if (isBunyi)
                const Text('Isi huruf sahaja; sempang tidak perlu diisi.',
                    textAlign: TextAlign.center),
              const SizedBox(height: 18),
              SpellingSlots(
                input: practiceInput,
                length: lettersOf(practice!).length,
              ),
              const SizedBox(height: 18),
              LetterBank(
                letters: practiceBank,
                enabled: !showPracticeAnswer,
                onTap: (s) => setState(() {
                  if (practiceInput.length < lettersOf(practice!).length)
                    practiceInput.add(s);
                }),
              ),
              const SizedBox(height: 16),
              if (status.isNotEmpty)
                Text(
                  status,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              if (showPracticeAnswer) ...[
                JawiText(practice!.jawi, size: 36),
                GameButton(
                  'Perkataan Seterusnya',
                  onTap: () {
                    final pool = wordPool(dictionaryFilter);
                    startPractice(pool[random.nextInt(pool.length)]);
                  },
                  color: green,
                ),
              ] else ...[
                GameButton('Semak', onTap: checkPractice, color: green),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    GameButton(
                      'Padam',
                      compact: true,
                      color: cream,
                      onTap: () => setState(() {
                        if (practiceInput.isNotEmpty)
                          practiceInput.removeLast();
                      }),
                    ),
                    GameButton(
                      'Dengar',
                      compact: true,
                      color: teal,
                      onTap: () {
                        unawaited(speak(practice!));
                      },
                    ),
                    GameButton(
                      'Lihat Ejaan',
                      compact: true,
                      onTap: () => setState(() {
                        status =
                            'Ejaan contoh: ${practice!.jawi}. Cuba susun hurufnya.';
                      }),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 10),
              Text(
                '$practiceCorrect jawapan betul dalam sesi latihan ini',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
        maxWidth: 650,
      );
  int readingIndex = 0;
  bool readingAnswer = false;
  void openWordPractice() {
    readingIndex = 0;
    readingAnswer = false;
    navigate(Screen.wordPractice);
  }

  Widget wordPracticeScreen() {
    final word = topicWords[readingIndex];
    return scrollPage(
        Paper(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(
              isBunyi
                  ? 'Latihan Perkataan Topik 2'
                  : isImbuhan
                      ? 'Latihan Perkataan Imbuhan'
                      : 'Latihan Perkataan Serapan',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900)),
          Text(
              'Kad ${readingIndex + 1}/${topicWords.length} • Baca perkataan Jawi'),
          const SizedBox(height: 16),
          Badge(word.category),
          const SizedBox(height: 16),
          JawiText(word.jawi, size: 50),
          const SizedBox(height: 16),
          if (readingAnswer) ...[
            Text(word.rumi,
                style:
                    const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
            Text(word.clue, textAlign: TextAlign.center),
          ],
          const SizedBox(height: 16),
          Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: [
                GameButton(readingAnswer ? 'Sembunyikan Rumi' : 'Lihat Rumi',
                    compact: true,
                    onTap: () => setState(() {
                          readingAnswer = !readingAnswer;
                        })),
                GameButton('Dengar',
                    compact: true,
                    color: teal,
                    icon: Icons.volume_up,
                    onTap: () => unawaited(speak(word))),
                GameButton('Latih Ejaan', compact: true, color: green,
                    onTap: () {
                  dictionaryFilter = allWordsFilter;
                  startPractice(word);
                }),
              ]),
          const SizedBox(height: 16),
          Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: [
                GameButton('Sebelumnya',
                    compact: true,
                    color: cream,
                    onTap: readingIndex == 0
                        ? null
                        : () => setState(() {
                              readingIndex--;
                              readingAnswer = false;
                            })),
                GameButton('Seterusnya',
                    compact: true,
                    onTap: () => setState(() {
                          readingIndex = (readingIndex + 1) % topicWords.length;
                          readingAnswer = false;
                        })),
              ]),
          const SizedBox(height: 10),
          const Text('Latihan bebas tidak menambah markah tahap.',
              textAlign: TextAlign.center),
        ])),
        maxWidth: 680);
  }

  Widget imbuhanMap() => isBunyi
      ? BunyiIslandsMap(
          stars: topicStars,
          hero: progress.hero,
          player: progress.playerName,
          isOpen: (index) => stageOpen(index ~/ 6, index % 6),
          onStage: startMapStage,
          onPractice: openSpellingPractice,
          onRead: openWordPractice,
          onBank: () => unawaited(openWordBank()),
        )
      : ImbuhanMap(
          bunyi: isBunyi,
          stars: topicStars,
          hero: progress.hero,
          player: progress.playerName,
          isOpen: (index) => stageOpen(index ~/ 6, index % 6),
          onStage: startMapStage,
          onPractice: openSpellingPractice,
          onRead: openWordPractice,
          onBank: () => unawaited(openWordBank()),
        );

  Widget imbuhanResult() => scrollPage(
      Paper(
          child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(resultWon ? Icons.emoji_events_rounded : Icons.favorite_border,
              size: 68, color: resultWon ? gold : red),
          Text(
              resultWon
                  ? (chapter == 2 && level == 5
                      ? (isBunyi
                          ? 'Tahniah, Jaguh Pulau Bunyi!'
                          : 'Tahniah, Jaguh Imbuhan!')
                      : 'Hebat, Pengembara!')
                  : 'Jom Cuba Lagi!',
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          StarRow(resultStars, size: 44),
          const SizedBox(height: 12),
          Text(
              resultWon
                  ? (chapter == 2 && level == 5
                      ? (isBunyi
                          ? 'Semua 18 tahap selesai! Pulau Diftong, Pulau Kata Ganda dan Pulau Vokal Berganding telah dijelajah.'
                          : 'Semua 18 tahap selesai! Taman Awalan, Desa Akhiran dan Kota Apitan telah dijelajah.')
                      : level == 5
                          ? 'Bos ditewaskan! Kawasan seterusnya dibuka.'
                          : 'Silang kata selesai! Tahap seterusnya dibuka.')
                  : 'Kemajuan sebelum ini kekal. Berlatih dan cabar bos semula.',
              textAlign: TextAlign.center),
          const SizedBox(height: 12),
          Badge('Skor tahap: $resultScore', icon: Icons.stars),
          Text(
              '${progress.playerName} • Jumlah semua topik: ${progress.totalScore} mata',
              textAlign: TextAlign.center),
          Text(
              resultScoreGain > 0
                  ? '+$resultScoreGain mata ke Scoreboard!'
                  : 'Rekod terbaik dikekalkan.',
              textAlign: TextAlign.center),
          Text(
              '${topicStars.length}/18 tahap • ${topicStars.values.fold<int>(0, (a, b) => a + b)}/54 bintang ${isBunyi ? 'Topik 2' : 'imbuhan'}',
              textAlign: TextAlign.center),
          if (!progress.storageAvailable)
            const Text(
                'Simpanan peranti tidak tersedia; kemajuan hanya untuk sesi ini.'),
          const SizedBox(height: 20),
          Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: [
                GameButton('Peta Pengembaraan',
                    key: const ValueKey('returnImbuhanMap'),
                    onTap: () => navigate(Screen.chapters),
                    color: green,
                    icon: Icons.map),
                GameButton('Main Semula',
                    compact: true,
                    onTap: () => startLevel(level),
                    icon: Icons.replay),
                GameButton('Scoreboard',
                    compact: true,
                    onTap: () => navigate(Screen.scoreboard),
                    icon: Icons.leaderboard),
              ]),
        ],
      )),
      maxWidth: 700);

  Widget result() => scrollPage(Paper(child: LayoutBuilder(builder: (_, c) {
        final pieces = progress.rewardPieces(chapter);
        final summary = Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(resultWon ? Icons.emoji_events_rounded : Icons.favorite_border,
              size: 58, color: resultWon ? const Color(0xffe8a51a) : red),
          Text(
              resultWon
                  ? (chapter == 2 && level == 5
                      ? 'Tahniah, Jaguh Jawi!'
                      : 'Hebat, Pengembara!')
                  : 'Jom Cuba Lagi!',
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 29, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          Text(
              resultWon
                  ? (level == 5
                      ? 'Zombi berjaya ditewaskan!'
                      : 'Semua kata silang berjaya diselesaikan!')
                  : 'Nyawa habis. Berlatih dahulu, kemudian cabar zombi semula.',
              textAlign: TextAlign.center),
          const SizedBox(height: 12),
          StarRow(resultStars, size: 42),
          const SizedBox(height: 12),
          Badge('Skor: $resultScore', icon: Icons.stars),
          const SizedBox(height: 8),
          Text('${progress.playerName} • Jumlah: ${progress.totalScore} mata',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w900, color: teal)),
          Text(
              resultScoreGain > 0
                  ? '+$resultScoreGain mata ke Scoreboard!'
                  : 'Rekod terbaik kamu dikekalkan.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12)),
          if (stageBonus.awarded > 0)
            Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('Termasuk +${stageBonus.awarded} mata bonus!',
                    style: const TextStyle(
                        color: teal, fontWeight: FontWeight.w900))),
          const SizedBox(height: 10),
          Text(
              '${progress.learned.length} perkataan dikuasai • ${progress.totalStars} bintang',
              textAlign: TextAlign.center),
          if (chapter == 2 && level == 5 && resultWon)
            const Padding(
                padding: EdgeInsets.only(top: 10),
                child: Text(
                    '✓ Serapan Arab  ✓ Serapan Inggeris\n✓ Bos akhir dikalahkan',
                    textAlign: TextAlign.center,
                    style:
                        TextStyle(color: green, fontWeight: FontWeight.w900))),
        ]);
        final collection = Column(mainAxisSize: MainAxisSize.min, children: [
          Text(
              resultWon
                  ? (newPuzzlePiece
                      ? 'Kepingan puzzle baharu!'
                      : 'Kepingan ini sudah dikumpulkan.')
                  : 'Koleksi kamu kekal tersimpan',
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 19, color: teal, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 330),
              child: RewardPuzzle(
                  chapter: chapter,
                  pieces: pieces,
                  newPiece: resultWon && newPuzzlePiece ? level : null)),
          const SizedBox(height: 8),
          Text(
              pieces.length == 6
                  ? 'Gambar ${rewardNames[chapter]} lengkap!'
                  : '${pieces.length}/6 kepingan • Lengkapkan semua tahap!',
              textAlign: TextAlign.center),
          const SizedBox(height: 10),
        ]);
        return Column(mainAxisSize: MainAxisSize.min, children: [
          if (c.maxWidth >= 650)
            Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
              Expanded(child: summary),
              const SizedBox(width: 24),
              Expanded(child: collection),
            ])
          else ...[summary, const SizedBox(height: 22), collection],
          if (!progress.storageAvailable)
            const Padding(
                padding: EdgeInsets.all(8),
                child: Text(
                    'Simpanan peranti tidak tersedia; kemajuan hanya untuk sesi ini.',
                    textAlign: TextAlign.center)),
          const SizedBox(height: 20),
          Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 12,
              children: [
                if (resultWon && level < 5)
                  GameButton('Tahap Seterusnya',
                      compact: true,
                      onTap: () => startLevel(level + 1),
                      color: green,
                      icon: Icons.arrow_forward),
                GameButton('Main Semula',
                    compact: true,
                    onTap: () => startLevel(level),
                    color: teal,
                    icon: Icons.replay),
                GameButton('Pilih Bab',
                    compact: true,
                    onTap: () => navigate(Screen.chapters),
                    icon: Icons.map),
                GameButton('Scoreboard',
                    compact: true,
                    color: gold,
                    icon: Icons.leaderboard_rounded,
                    onTap: () => navigate(Screen.scoreboard)),
                GameButton('Menu Utama',
                    compact: true,
                    onTap: () => navigate(Screen.home),
                    color: cream,
                    icon: Icons.home),
              ]),
        ]);
      })), maxWidth: 980);
}
