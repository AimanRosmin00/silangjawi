import '../lib/data/words.dart';
import '../lib/game/engine.dart';

int checks = 0;
void expect(bool value, String description) {
  checks++;
  if (!value) throw StateError(description);
}

void main() {
  expect(words.length >= 130, 'At least 130 words');
  expect(words.map((w) => w.rumi).toSet().length == words.length,
      'Unique Rumi entries');
  for (final word in words) {
    expect(lettersOf(word).length >= 2 && lettersOf(word).length <= 10,
        'Valid length: ${word.rumi}');
    expect(!lettersOf(word).any((s) => s == '\u200c'),
        'ZWNJ never becomes a square');
    expect(
        RegExp(r'^[\u0621-\u064a\u0671-\u06d3\u0762]+$')
            .hasMatch(normalizeJawi(word.jawi)),
        'Jawi-only letters: ${word.rumi}');
  }
  expect(normalizeJawi('ک ی کـ س‌') == 'كيكس',
      'Equivalent kaf/ya and joining controls');
  expect(lettersOf(words.firstWhere((w) => w.rumi == 'teks')).length == 4,
      'Teks has 4 letters, not 5');
  var grids = 0;
  for (var ch = 0; ch < 3; ch++) {
    for (var level = 0; level < 5; level++) {
      final pool = chapterWords(ch)
          .where((w) =>
              lettersOf(w).length <=
              (level < 2
                  ? 5
                  : level < 4
                      ? 7
                      : 20))
          .toList();
      for (var seed = 0; seed < 10; seed++) {
        final grid = Crossword.generate(
            pool, 3 + level ~/ 2, ch * 10000 + level * 500 + seed * 71);
        grids++;
        expect(grid.entries.length == 3 + level ~/ 2,
            'Requested count ch=$ch stage=$level seed=$seed');
        expect(grid.rows <= 13 && grid.cols <= 14, 'Grid bounds');
        final visited = <Spot>{};
        for (final entry in grid.entries) {
          expect(
              entry == grid.entries.first || entry.cells.any(visited.contains),
              'Connected crossword');
          final letters = lettersOf(entry.word);
          for (var i = 0; i < entry.cells.length; i++) {
            final cell = entry.cells[i];
            expect(grid.answers[cell] == letters[i], 'Correct intersection');
            expect(
                cell.row >= 0 &&
                    cell.col >= 0 &&
                    cell.row < grid.rows &&
                    cell.col < grid.cols,
                'Nonnegative grid');
          }
          visited.addAll(entry.cells);
        }
        final session = PuzzleSession(grid);
        for (var i = 0; i < grid.entries.length; i++) {
          session.select(i);
          final cells = session.active.cells;
          // Solve via actual reusable-key input, respecting already locked crossings.
          final remaining = cells.where((p) => !session.locked(p)).length;
          for (var k = 0; k < remaining; k++) {
            final target = grid.answers[cells[session.cursor]]!;
            session.type(target);
          }
          expect(session.check(), 'Solvable via UI typing');
          final score = session.score;
          expect(session.check() && session.score == score,
              'No duplicate score for solved entry');
        }
        expect(session.complete && session.stars == 3, 'Puzzle completion');
      }
    }
  }
  final p = PuzzleSession(Crossword.generate(chapterWords(0), 4, 80));
  expect(!p.check() && p.mistakes == 1, 'Incomplete puzzle answer is wrong');
  expect(p.hint() && p.hints == 2, 'Hint consumes one');
  p.clear();
  expect(p.input.isEmpty, 'Clear unsolved squares');
  for (var ch = 0; ch < 3; ch++) {
    final battle = BossBattle(chapter: ch, seed: 42);
    final seen = <Origin>{}, phases = <int>{};
    var answers = 0;
    while (!battle.over && answers < 100) {
      seen.add(battle.current.origin);
      phases.add(battle.phase);
      final before = battle.hp;
      for (final s in lettersOf(battle.current)) {
        battle.type(s);
      }
      final damage = battle.attack();
      expect(damage >= 25 && battle.hp < before, 'Correct attack deals damage');
      answers++;
    }
    expect(battle.won && battle.hearts == 6 && battle.hp == 0,
        'Boss can be defeated ch=$ch');
    expect(phases.length == 3, 'All boss phases reached');
    expect(ch != 2 || (seen.length == 2 && answers == 15),
        'Final boss requires many mixed spellings');
    final endScore = battle.score;
    battle.attack();
    battle.tick();
    expect(battle.score == endScore && battle.hp == 0,
        'Finished battle immutable');
  }
  final lose = BossBattle(chapter: 2, seed: 91);
  for (var i = 0; i < 6; i++) {
    lose.input = ['x'];
    lose.attack();
  }
  expect(lose.lost && lose.hearts == 0, 'Six mistakes lose battle');
  final timeout = BossBattle(chapter: 2, seed: 3);
  final limit = timeout.timeLimit;
  for (var i = 0; i < limit; i++) {
    timeout.tick();
  }
  expect(timeout.hearts == 5 && timeout.mistakes == 1,
      'Timeout loses exactly one heart');
  expect(timeout.reveal() && timeout.reveal() && !timeout.reveal(),
      'Only two boss hints');
  final repeated = BossBattle(chapter: 1, seed: 3);
  for (var i = 0; i < 100; i++) {
    repeated.type('ا');
  }
  expect(repeated.input.length == lettersOf(repeated.current).length,
      'Input capped to word length');
  // ignore: avoid_print
  print(
      'PASS: $checks checks, $grids crossword seeds, ${words.length} words, 3 boss victories, loss and timeout paths.');
}
