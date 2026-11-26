import 'dart:math';

import '../data/words.dart';

class Spot {
  const Spot(this.row, this.col);
  final int row, col;
  @override
  bool operator ==(Object other) =>
      other is Spot && row == other.row && col == other.col;
  @override
  int get hashCode => Object.hash(row, col);
}

class Entry {
  Entry(this.word, this.start, this.down, this.number);
  final JawiWord word;
  final Spot start;
  final bool down;
  final int number;
  List<Spot> get cells => List.generate(
        lettersOf(word).length,
        (i) => Spot(start.row + (down ? i : 0), start.col - (down ? 0 : i)),
      );
}

class Crossword {
  Crossword(this.entries, this.answers, this.rows, this.cols);
  final List<Entry> entries;
  final Map<Spot, String> answers;
  final int rows, cols;

  /// Greedy placement, only real intersections. All entries remain connected.
  /// Never places parallel adjacent words or an accidental joined word.
  static Crossword generate(List<JawiWord> source, int count, int seed) {
    if (source.isEmpty) throw ArgumentError('Word pool is empty');
    final span = max(14, source.map((w) => lettersOf(w).length).reduce(max));
    final random = Random(seed);
    var bestEntries = <Entry>[];
    var bestBoard = <Spot, String>{};
    for (var attempt = 0; attempt < 30; attempt++) {
      final pool = List<JawiWord>.of(source)..shuffle(random);
      final board = <Spot, String>{};
      final entries = <Entry>[];
      final occupiedDirections = <Spot, Set<bool>>{};
      bool fits(JawiWord word, Spot start, bool down) {
        final letters = lettersOf(word);
        final cells = List.generate(
          letters.length,
          (i) => Spot(start.row + (down ? i : 0), start.col - (down ? 0 : i)),
        );
        if (cells.any((p) => p.row.abs() >= span || p.col.abs() >= span))
          return false;
        final before = Spot(
          start.row - (down ? 1 : 0),
          start.col + (down ? 0 : 1),
        );
        final last = cells.last;
        final after = Spot(
          last.row + (down ? 1 : 0),
          last.col - (down ? 0 : 1),
        );
        if (board.containsKey(before) || board.containsKey(after)) return false;
        var crosses = 0;
        for (var i = 0; i < cells.length; i++) {
          final p = cells[i];
          if (board.containsKey(p)) {
            if (board[p] != letters[i] || occupiedDirections[p]!.contains(down))
              return false;
            crosses++;
          } else {
            final sideA = Spot(p.row + (down ? 0 : 1), p.col + (down ? 1 : 0));
            final sideB = Spot(p.row - (down ? 0 : 1), p.col - (down ? 1 : 0));
            if (board.containsKey(sideA) || board.containsKey(sideB))
              return false;
          }
        }
        return entries.isEmpty || crosses > 0;
      }

      void add(JawiWord word, Spot start, bool down) {
        final entry = Entry(word, start, down, entries.length + 1);
        final letters = lettersOf(word);
        for (var i = 0; i < entry.cells.length; i++) {
          board[entry.cells[i]] = letters[i];
          occupiedDirections
              .putIfAbsent(entry.cells[i], () => <bool>{})
              .add(down);
        }
        entries.add(entry);
      }

      add(pool.removeAt(0), const Spot(0, 0), false);
      for (var pass = 0; pass < 2 && entries.length < count; pass++) {
        for (final word in pool) {
          if (entries.any((x) => x.word.rumi == word.rumi)) continue;
          final candidates = <({Spot start, bool down, int area})>[];
          final letters = lettersOf(word);
          for (final item in board.entries.toList()..shuffle(random)) {
            for (var i = 0; i < letters.length; i++) {
              if (letters[i] != item.value) continue;
              for (final down in [true, false]) {
                final start = Spot(
                  item.key.row - (down ? i : 0),
                  item.key.col + (down ? 0 : i),
                );
                if (!fits(word, start, down)) continue;
                final temp = [
                  ...board.keys,
                  ...Entry(word, start, down, 0).cells,
                ];
                final rs = temp.map((p) => p.row), cs = temp.map((p) => p.col);
                final height = rs.reduce(max) - rs.reduce(min) + 1;
                final width = cs.reduce(max) - cs.reduce(min) + 1;
                if (height <= max(13, span) && width <= span)
                  candidates.add((
                    start: start,
                    down: down,
                    area: height * width,
                  ));
              }
            }
          }
          if (candidates.isNotEmpty) {
            candidates.sort((x, y) => x.area.compareTo(y.area));
            final c = candidates.first;
            add(word, c.start, c.down);
          }
          if (entries.length >= count) break;
        }
      }
      if (entries.length > bestEntries.length) {
        bestEntries = entries;
        bestBoard = board;
      }
      if (entries.length == count) break;
    }
    final minR = bestBoard.keys.map((p) => p.row).reduce(min);
    final minC = bestBoard.keys.map((p) => p.col).reduce(min);
    final maxR = bestBoard.keys.map((p) => p.row).reduce(max);
    final maxC = bestBoard.keys.map((p) => p.col).reduce(max);
    return Crossword(
      bestEntries
          .map(
            (x) => Entry(
              x.word,
              Spot(x.start.row - minR, x.start.col - minC),
              x.down,
              x.number,
            ),
          )
          .toList(),
      bestBoard.map((p, s) => MapEntry(Spot(p.row - minR, p.col - minC), s)),
      maxR - minR + 1,
      maxC - minC + 1,
    );
  }
}

List<JawiWord> chapterWords(int chapter) => words
    .where(
      (w) =>
          chapter == 2 ||
          w.origin == (chapter == 0 ? Origin.arab : Origin.english),
    )
    .toList();

class PuzzleSession {
  PuzzleSession(this.puzzle);
  final Crossword puzzle;
  final Map<Spot, String> input = {};
  final Set<int> solved = {};
  int selected = 0, cursor = 0, mistakes = 0, hints = 3, score = 0;
  Entry get active => puzzle.entries[selected];
  bool get complete => solved.length == puzzle.entries.length;
  bool get activeSolved => solved.contains(selected);
  bool locked(Spot p) => solved.any((i) => puzzle.entries[i].cells.contains(p));
  void select(int index, {Spot? cell}) {
    selected = index;
    cursor = cell == null ? 0 : active.cells.indexOf(cell);
    if (cursor < 0) cursor = 0;
    _advance();
  }

  void _advance() {
    for (var n = 0; n < active.cells.length; n++) {
      final i = (cursor + n) % active.cells.length;
      if (!locked(active.cells[i]) && (input[active.cells[i]] ?? '').isEmpty) {
        cursor = i;
        return;
      }
    }
    for (var n = 0; n < active.cells.length; n++) {
      final i = (cursor + n) % active.cells.length;
      if (!locked(active.cells[i])) {
        cursor = i;
        return;
      }
    }
  }

  void type(String letter) {
    if (activeSolved || locked(active.cells[cursor])) return;
    input[active.cells[cursor]] = normalizeJawi(letter);
    cursor = (cursor + 1) % active.cells.length;
    _advance();
  }

  void clear() {
    for (final cell in active.cells) {
      if (!locked(cell)) input.remove(cell);
    }
    cursor = 0;
    _advance();
  }

  bool check() {
    if (activeSolved) return true;
    final correct = active.cells.every((p) => input[p] == puzzle.answers[p]);
    if (correct) {
      solved.add(selected);
      score += 10;
    } else {
      mistakes++;
    }
    return correct;
  }

  bool hint() {
    if (hints <= 0 || activeSolved) return false;
    for (final p in active.cells) {
      if (input[p] != puzzle.answers[p]) {
        input[p] = puzzle.answers[p]!;
        hints--;
        _advance();
        return true;
      }
    }
    return false;
  }

  int get stars => mistakes == 0 && hints == 3
      ? 3
      : mistakes <= 3
          ? 2
          : 1;
}

class BossBattle {
  BossBattle({required this.chapter, required int seed, this.wordGroups})
      : random = Random(seed) {
    final pool = chapterWords(chapter);
    arabDeck = pool.where((w) => w.origin == Origin.arab).toList()
      ..shuffle(random);
    englishDeck = pool.where((w) => w.origin == Origin.english).toList()
      ..shuffle(random);
    maxHp = chapter == 2 ? 600 : 240;
    hp = maxHp;
    if (wordGroups != null) {
      if (wordGroups!.isEmpty || wordGroups!.any((group) => group.isEmpty)) {
        throw ArgumentError('Boss word groups must not be empty');
      }
      customDecks = wordGroups!
          .map((group) => List<JawiWord>.of(group)..shuffle(random))
          .toList();
      customIndices = List.filled(customDecks.length, 0);
    }
    _next();
  }
  final List<List<JawiWord>>? wordGroups;
  List<List<JawiWord>> customDecks = [];
  List<int> customIndices = [];
  final int chapter;
  final Random random;
  late List<JawiWord> arabDeck, englishDeck;
  int _arabIndex = 0, _englishIndex = 0, _turn = 0;
  late JawiWord current;
  late int hp, maxHp;
  int hearts = 6,
      combo = 0,
      correct = 0,
      mistakes = 0,
      hints = 2,
      seconds = 30,
      score = 0;
  bool won = false, lost = false;
  List<String> input = [];
  late List<String> bank;
  int get phase => hp > maxHp * 2 / 3
      ? 1
      : hp > maxHp / 3
          ? 2
          : 3;
  int get timeLimit => wordGroups != null
      ? (chapter == 2 ? [40, 34, 28][phase - 1] : [48, 42, 36][phase - 1])
      : chapter == 2
          ? [28, 22, 16][phase - 1]
          : [38, 32, 26][phase - 1];
  bool get over => won || lost;
  void _next() {
    if (customDecks.isNotEmpty) {
      final group = _turn % customDecks.length;
      final deck = customDecks[group];
      final index = customIndices[group]++;
      if (index > 0 && index % deck.length == 0) deck.shuffle(random);
      current = deck[index % deck.length];
    } else {
      final useArab = chapter == 0 || (chapter == 2 && _turn.isEven);
      final deck = useArab ? arabDeck : englishDeck;
      final index = useArab ? _arabIndex++ : _englishIndex++;
      if (index > 0 && index % deck.length == 0) deck.shuffle(random);
      current = deck[index % deck.length];
    }
    _turn++;
    input = [];
    bank = {...lettersOf(current), ...'ابتسمنكوي'.split('')}.toList()
      ..shuffle(random);
    seconds = timeLimit;
  }

  void type(String letter) {
    if (!over && input.length < lettersOf(current).length)
      input.add(normalizeJawi(letter));
  }

  void backspace() {
    if (input.isNotEmpty && !over) input.removeLast();
  }

  bool reveal() {
    if (hints == 0 || over) return false;
    final target = lettersOf(current);
    final count = min(input.length + 1, target.length);
    input = target.take(count).toList();
    hints--;
    combo = 0;
    return true;
  }

  /// Returns damage dealt, or zero for an incorrect/incomplete spelling.
  int attack() {
    if (over) return 0;
    if (normalizeJawi(input.join()) != normalizeJawi(current.jawi)) {
      _hurt();
      input = [];
      seconds = timeLimit;
      return 0;
    }
    combo++;
    correct++;
    final damage = 25 + min(combo - 1, 4) * 5;
    hp = max(0, hp - damage);
    score += damage;
    if (hp == 0) {
      won = true;
      return damage;
    }
    _next();
    return damage;
  }

  void _hurt() {
    mistakes++;
    hearts--;
    combo = 0;
    hp = min(maxHp, hp + (chapter == 2 ? 10 : 5));
    if (hearts <= 0) lost = true;
  }

  /// Timer only advances when UI explicitly calls this while active.
  bool tick() {
    if (over) return false;
    seconds--;
    if (seconds > 0) return false;
    _hurt();
    if (!over) _next();
    return true;
  }

  int get stars => mistakes == 0
      ? 3
      : mistakes <= 2
          ? 2
          : 1;
}
