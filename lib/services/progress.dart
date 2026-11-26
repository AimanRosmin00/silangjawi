import 'dart:convert';
import 'dart:math';
import 'platform.dart';

String cleanPlayerName(String name) =>
    name.trim().replaceAll(RegExp(r'\s+'), ' ');
String playerKey(String name) => cleanPlayerName(name).toLowerCase();
bool validStage(String key) => RegExp(r'^[0-2]-[0-5]$').hasMatch(key);

const silangJawiGameId = 'silangjawi';
bool validGameId(String id) => RegExp(r'^[a-z][a-z0-9_-]{0,63}$').hasMatch(id);
bool validGameStage(String id) =>
    RegExp(r'^[a-zA-Z0-9][a-zA-Z0-9_.:-]{0,95}$').hasMatch(id);

class GameRecord {
  final Map<String, int> stars = {}, scores = {};
  int get totalScore => scores.values.fold(0, (a, b) => a + b);
  int get totalStars => stars.values.fold(0, (a, b) => a + b);
  Map<String, dynamic> toJson() => {'stars': stars, 'scores': scores};
  static GameRecord fromJson(Map data) {
    final record = GameRecord();
    void read(String field, Map<String, int> target, int limit) {
      final raw = data[field];
      if (raw is! Map) return;
      for (final entry in raw.entries) {
        if (entry.key is String &&
            validGameStage(entry.key as String) &&
            entry.value is int &&
            (entry.value as int) >= (field == 'stars' ? 1 : 0)) {
          target[entry.key as String] = (entry.value as int).clamp(0, limit);
        }
      }
    }

    read('stars', record.stars, 3);
    read('scores', record.scores, 1000000000);
    return record;
  }
}

class PlayerProfile {
  PlayerProfile(this.name);
  final String name;
  String hero = 'boy';
  final Map<String, int> stars = {}, stageScores = {};
  final Set<String> learned = {};
  int bestScore = 0;
  final Map<String, GameRecord> games = {};
  int get totalStars =>
      stars.values.fold<int>(0, (a, b) => a + b) +
      games.values.fold<int>(0, (a, b) => a + b.totalStars);
  int get totalScore =>
      stageScores.values.fold<int>(0, (a, b) => a + b) +
      games.values.fold<int>(0, (a, b) => a + b.totalScore);
  int get completedStages =>
      stars.length + games.values.fold<int>(0, (a, b) => a + b.stars.length);
  Map<String, dynamic> toJson() => {
        'name': name,
        'hero': hero,
        'stars': stars,
        'stageScores': stageScores,
        'learned': learned.toList(),
        'bestScore': bestScore,
        'games': games.map((id, record) => MapEntry(id, record.toJson())),
      };
  static PlayerProfile fromJson(Map<String, dynamic> data, {String? name}) {
    final p = PlayerProfile(name ??
        cleanPlayerName(data['name'] is String ? data['name'] as String : ''));
    p.hero = data['hero'] == 'girl' ? 'girl' : 'boy';
    void readScores(String field, Map<String, int> target, int limit) {
      final raw = data[field];
      if (raw is Map) {
        for (final entry in raw.entries) {
          final key = entry.key.toString();
          if (validStage(key) &&
              entry.value is int &&
              (entry.value as int) > 0) {
            target[key] = (entry.value as int).clamp(1, limit);
          }
        }
      }
    }

    final gameData = data['games'];
    if (gameData is Map) {
      for (final entry in gameData.entries) {
        if (entry.key is String &&
            validGameId(entry.key as String) &&
            entry.key != silangJawiGameId &&
            entry.value is Map) {
          p.games[entry.key as String] =
              GameRecord.fromJson(entry.value as Map);
        }
      }
    }
    readScores('stars', p.stars, 3);
    readScores('stageScores', p.stageScores, 1000000000);
    if (data['learned'] is List)
      p.learned.addAll((data['learned'] as List).whereType<String>());
    if (data['bestScore'] is int)
      p.bestScore = max(0, data['bestScore'] as int);
    return p;
  }
}

class Progress {
  Progress(this.bridge);
  final PlatformBridge bridge;
  final Map<String, PlayerProfile> _players = {};
  PlayerProfile _legacy = PlayerProfile('');
  String _currentKey = '';
  Future<void> _saveTail = Future<void>.value();
  double music = .25, effects = .65, textScale = 1;
  bool speech = true, storageAvailable = true;
  PlayerProfile get current => _players[_currentKey] ?? _legacy;
  String get playerName => current.name;
  bool get hasPlayer => playerName.isNotEmpty;
  Map<String, int> get stars => current.stars;
  Set<String> get learned => current.learned;
  int get bestScore => current.bestScore;
  set bestScore(int value) => current.bestScore = value;
  String get hero => current.hero;
  set hero(String value) => current.hero = value == 'girl' ? 'girl' : 'boy';
  int get totalScore => current.totalScore;
  List<PlayerProfile> get players => List.unmodifiable(_players.values);
  List<PlayerProfile> get leaderboard => _players.values.toList()
    ..sort((a, b) {
      final score = b.totalScore.compareTo(a.totalScore);
      return score != 0
          ? score
          : a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
  int rankOf(PlayerProfile p) =>
      1 +
      _players.values.where((other) => other.totalScore > p.totalScore).length;
  PlayerProfile? findPlayer(String name) => _players[playerKey(name)];

  /// The first named player inherits old unnamed progress. Unknown historical
  /// stage scores are never invented; their stars and puzzle pieces survive.
  Future<void> selectPlayer(String name, String selectedHero) async {
    final cleaned = cleanPlayerName(name);
    if (cleaned.isEmpty || cleaned.runes.length > 24) {
      throw const FormatException('Nama diperlukan, maksimum 24 aksara.');
    }
    final key = playerKey(cleaned);
    if (!_players.containsKey(key)) {
      _players[key] = _players.isEmpty
          ? PlayerProfile.fromJson(_legacy.toJson(), name: cleaned)
          : PlayerProfile(cleaned);
      if (_players.length == 1) _legacy = PlayerProfile('');
    }
    _currentKey = key;
    hero = selectedHero;
    await save();
  }

  Future<void> logout() async {
    _currentKey = '';
    await save();
  }

  Future<void> load() async {
    try {
      final raw = await bridge.load();
      if (raw == null) return;
      final data = jsonDecode(raw) as Map<String, dynamic>;
      _players.clear();
      _currentKey = '';
      _legacy = PlayerProfile('');
      if (data['players'] is List) {
        for (final item in data['players'] as List) {
          if (item is Map<String, dynamic>) {
            final p = PlayerProfile.fromJson(item);
            if (p.name.isNotEmpty && p.name.runes.length <= 24)
              _players[playerKey(p.name)] = p;
          }
        }
        final active = data['currentPlayer'];
        if (active is String && _players.containsKey(active))
          _currentKey = active;
        if (_currentKey.isEmpty && _players.isNotEmpty && data['version'] != 4)
          _currentKey = _players.keys.first;
        if (data['legacy'] is Map<String, dynamic>) {
          _legacy = PlayerProfile.fromJson(
              data['legacy'] as Map<String, dynamic>,
              name: '');
        }
      } else {
        _legacy = PlayerProfile.fromJson(data, name: '');
      }
      double number(String key, double fallback, double low, double high) =>
          data[key] is num
              ? (data[key] as num).toDouble().clamp(low, high)
              : fallback;
      music = number('music', .25, 0, 1);
      effects = number('effects', .65, 0, 1);
      textScale = number('textScale', 1, .9, 1.2);
      speech = data['speech'] is bool ? data['speech'] as bool : true;
    } catch (_) {/* Keep playable defaults for damaged data. */}
  }

  Future<void> save() {
    final snapshot = jsonEncode({
      'version': 4,
      'players': _players.values.map((p) => p.toJson()).toList(),
      'currentPlayer': _currentKey,
      'legacy': _legacy.toJson(),
      'music': music,
      'effects': effects,
      'textScale': textScale,
      'speech': speech,
    });
    // Serialize asynchronous saves so an older snapshot cannot overwrite a new one.
    _saveTail = _saveTail.then((_) async {
      try {
        storageAvailable = await bridge.save(snapshot);
      } catch (_) {
        storageAvailable = false;
      }
    });
    return _saveTail;
  }

  bool chapterOpen(int chapter) =>
      chapter < 2 || (stars.containsKey('0-5') && stars.containsKey('1-5'));
  bool levelOpen(int chapter, int level) =>
      chapterOpen(chapter) &&
      (level == 0 || stars.containsKey('$chapter-${level - 1}'));
  Future<void> finish(int chapter, int level, int count, int score) =>
      finishGameStage(silangJawiGameId, '$chapter-$level', count, score);

  /// Future topics call this on stage completion. Distinct game IDs prevent
  /// equal stage IDs in different games from overwriting each other's records.
  Future<void> finishGameStage(
      String gameId, String stageId, int count, int score) async {
    if (!hasPlayer) throw StateError('Log masuk sebelum merekod markah.');
    if (!validGameId(gameId) ||
        !validGameStage(stageId) ||
        (gameId == silangJawiGameId && !validStage(stageId))) {
      throw const FormatException('ID permainan atau tahap tidak sah.');
    }
    final Map<String, int> targetStars;
    final Map<String, int> targetScores;
    if (gameId == silangJawiGameId) {
      targetStars = current.stars;
      targetScores = current.stageScores;
    } else {
      final record = current.games.putIfAbsent(gameId, GameRecord.new);
      targetStars = record.stars;
      targetScores = record.scores;
    }
    targetStars[stageId] = max(targetStars[stageId] ?? 0, count.clamp(1, 3));
    targetScores[stageId] =
        max(targetScores[stageId] ?? 0, score.clamp(0, 1000000000));
    bestScore = max(bestScore, score.clamp(0, 1000000000));
    await save();
  }

  Set<int> rewardPieces(int chapter) => {
        for (var i = 0; i < 6; i++)
          if (stars.containsKey('$chapter-$i')) i
      };
  int get totalPuzzlePieces =>
      List.generate(3, rewardPieces).fold(0, (a, p) => a + p.length);
  int get totalStars => current.totalStars;
}
