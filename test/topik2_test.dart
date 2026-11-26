import 'package:flutter_test/flutter_test.dart';
import 'package:silangjawi/data/bunyi_words.dart';
import 'package:silangjawi/data/words.dart';
import 'package:silangjawi/game/engine.dart';
import 'package:silangjawi/services/platform.dart';
import 'package:silangjawi/services/progress.dart';

class MemoryBridge extends PlatformBridge {
  String? data;
  @override
  Future<String?> load() async => data;
  @override
  Future<bool> save(String text) async {
    data = text;
    return true;
  }
}

void main() {
  test('Bank Topik 2 contains unique 16/37/6 words', () {
    expect(bunyiWords.length, 59);
    expect(bunyiWords.map((w) => w.rumi).toSet().length, 59);
    expect(List.generate(3, (c) => bunyiChapterWords(c).length), [16, 37, 6]);
  });
  test('Kata ganda retains full display spelling but not hyphen slots', () {
    for (final word in bunyiWords.where((w) => w.origin == Origin.ganda)) {
      expect(lettersOf(word).contains('-'), isFalse);
      final grid = Crossword.generate([word], 1, 42);
      expect(grid.answers.length, lettersOf(word).length);
    }
  });
  test('Every topic2 category generates a solvable crossword', () {
    for (var c = 0; c < 3; c++) {
      final grid = Crossword.generate(bunyiChapterWords(c), 5, 42);
      expect(grid.entries.length, 5);
      final session = PuzzleSession(grid);
      for (var i = 0; i < grid.entries.length; i++) {
        session.select(i);
        for (final cell in session.active.cells) {
          session.input[cell] = grid.answers[cell]!;
        }
        expect(session.check(), isTrue);
      }
      expect(session.complete, isTrue);
    }
  });
  test('Final boss rotates all three topic2 categories', () {
    final battle = BossBattle(
        chapter: 2, seed: 42, wordGroups: List.generate(3, bunyiChapterWords));
    final categories = <Origin>{};
    while (!battle.over) {
      categories.add(battle.current.origin);
      for (final letter in lettersOf(battle.current)) {
        battle.type(letter);
      }
      expect(battle.attack(), greaterThan(0));
    }
    expect(categories, {Origin.diftong, Origin.ganda, Origin.berganding});
    expect(battle.won, isTrue);
    expect(battle.correct, greaterThan(10));
  });
  test('Both topics retain independent progress and combined best score',
      () async {
    final db = MemoryBridge();
    final p = Progress(db);
    await p.selectPlayer('Ali', 'boy');
    await p.finish(0, 0, 3, 40);
    await p.finishGameStage('topik2_bunyi', '0-0', 2, 60);
    await p.finishGameStage('topik2_bunyi', '0-0', 1, 10);
    final restored = Progress(db);
    await restored.load();
    expect(restored.totalScore, 100);
    expect(restored.totalStars, 5);
    expect(restored.rewardPieces(0), {0});
    expect(restored.current.games['topik2_bunyi']!.stars, {'0-0': 2});
    await restored.logout();
    await restored.selectPlayer('Aina', 'girl');
    expect(restored.totalScore, 0);
    expect(restored.current.games, isEmpty);
  });
}
