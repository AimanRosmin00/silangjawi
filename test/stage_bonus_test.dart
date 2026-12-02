import 'package:flutter_test/flutter_test.dart';
import 'package:silangjawi/game/engine.dart';
import 'package:silangjawi/game/stage_bonus.dart';

void main() {
  group('StageBonus', () {
    test('does nothing until activated', () {
      final bonus = StageBonus();
      expect(bonus.apply(10), 0);
      expect(bonus.awarded, 0);
    });

    test('can only be activated once per attempt', () {
      final bonus = StageBonus();
      expect(bonus.activate(), isTrue);
      expect(bonus.used, isTrue);
      expect(bonus.armed, isTrue);
      expect(bonus.activate(), isFalse);
    });

    test('doubles exactly one scoring answer, then disarms', () {
      final bonus = StageBonus()..activate();
      expect(bonus.apply(10), 10);
      expect(bonus.armed, isFalse);
      expect(bonus.awarded, 10);
      expect(bonus.apply(10), 0);
      expect(bonus.awarded, 10);
    });

    test('wrong answers (zero or negative earned) do not consume it', () {
      final bonus = StageBonus()..activate();
      expect(bonus.apply(0), 0);
      expect(bonus.apply(-5), 0);
      expect(bonus.armed, isTrue);
      expect(bonus.apply(7), 7);
      expect(bonus.awarded, 7);
    });

    test('reset allows a fresh activation on the next attempt', () {
      final bonus = StageBonus()
        ..activate()
        ..apply(10)
        ..reset();
      expect(bonus.used, isFalse);
      expect(bonus.armed, isFalse);
      expect(bonus.awarded, 0);
      expect(bonus.activate(), isTrue);
    });
  });

  test('Bonus survives a wrong check and doubles the next correct word', () {
    final grid = Crossword.generate(chapterWords(0), 3, 42);
    final session = PuzzleSession(grid);
    final bonus = StageBonus()..activate();

    // Mirrors checkPuzzle() in main.dart.
    int checkWithBonus() {
      final before = session.score;
      final correct = session.check();
      final extra = correct ? bonus.apply(session.score - before) : 0;
      session.score += extra;
      return session.score - before;
    }

    session.select(0);
    // Empty input is a wrong answer and must not use up the bonus.
    expect(checkWithBonus(), lessThanOrEqualTo(0));
    expect(bonus.armed, isTrue);

    for (final cell in session.active.cells) {
      session.input[cell] = grid.answers[cell]!;
    }
    final firstGain = checkWithBonus();
    expect(firstGain, greaterThan(0));
    expect(bonus.awarded, firstGain ~/ 2);
    expect(bonus.armed, isFalse);

    session.select(1);
    for (final cell in session.active.cells) {
      session.input[cell] = grid.answers[cell]!;
    }
    expect(checkWithBonus(), firstGain ~/ 2,
        reason: 'second correct word is not doubled');
  });
}
