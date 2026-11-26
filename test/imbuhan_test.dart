import 'package:flutter_test/flutter_test.dart';
import 'package:silangjawi/data/imbuhan_words.dart';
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
  test('Bank imbuhan contains unique 31/10/16 words', () {
    expect(imbuhanWords.length, 57);
    expect(imbuhanWords.map((w) => w.rumi).toSet().length, 57);
    expect(
        List.generate(3, (c) => imbuhanChapterWords(c).length), [31, 10, 16]);
  });
  test('Every affix category generates a solvable crossword', () {
    for (var c = 0; c < 3; c++) {
      final grid = Crossword.generate(imbuhanChapterWords(c), 5, 42);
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
  test('Final boss rotates all three affix categories', () {
    final battle = BossBattle(
        chapter: 2,
        seed: 42,
        wordGroups: List.generate(3, imbuhanChapterWords));
    final categories = <Origin>{};
    while (!battle.over) {
      categories.add(battle.current.origin);
      for (final letter in lettersOf(battle.current)) {
        battle.type(letter);
      }
      expect(battle.attack(), greaterThan(0));
    }
    expect(categories, {Origin.awalan, Origin.akhiran, Origin.apitan});
    expect(battle.won, isTrue);
    expect(battle.correct, greaterThan(10));
  });
  test('Both topics retain independent progress and combined best score',
      () async {
    final db = MemoryBridge();
    final p = Progress(db);
    await p.selectPlayer('Ali', 'boy');
    await p.finish(0, 0, 3, 40);
    await p.finishGameStage('topik1_imbuhan', '0-0', 2, 60);
    await p.finishGameStage('topik1_imbuhan', '0-0', 1, 10);
    final restored = Progress(db);
    await restored.load();
    expect(restored.totalScore, 100);
    expect(restored.totalStars, 5);
    expect(restored.rewardPieces(0), {0});
    expect(restored.current.games['topik1_imbuhan']!.stars, {'0-0': 2});
    await restored.logout();
    await restored.selectPlayer('Aina', 'girl');
    expect(restored.totalScore, 0);
    expect(restored.current.games, isEmpty);
  });
}
