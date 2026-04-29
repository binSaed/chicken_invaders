import 'package:flutter/foundation.dart';

import 'game_config.dart';

enum GameStatus { menu, levelSelect, playing, paused, gameOver, levelComplete }

class GameState extends ChangeNotifier {
  GameState({
    int startingLives = GameConfig.startingLives,
    int initialCoins = 0,
    int score = 0,
    this.onEarnCoin,
  })  : _lives = startingLives,
        _maxLives = startingLives,
        _coins = initialCoins,
        _score = score,
        _startingLives = startingLives;

  void Function(int amount)? onEarnCoin;

  int _score;
  int _lives;
  int _coins;
  int _coinsEarnedThisRun = 0;
  int _maxLives;
  int _startingLives;
  int _chickensKilledThisLevel = 0;
  int _bossesKilled = 0;
  int _currentLevel = 0;
  int _currentWave = 0;
  bool _diedThisLevel = false;
  GameStatus _status = GameStatus.menu;
  DateTime? _levelStartTime;

  int get score => _score;
  int get lives => _lives;
  int get maxLives => _maxLives;
  int get startingLives => _startingLives;
  int get coins => _coins;
  int get coinsEarnedThisRun => _coinsEarnedThisRun;
  int get currentLevel => _currentLevel;
  int get currentWave => _currentWave;
  int get chickensKilledThisLevel => _chickensKilledThisLevel;
  int get bossesKilled => _bossesKilled;
  bool get diedThisLevel => _diedThisLevel;
  GameStatus get status => _status;
  DateTime? get levelStartTime => _levelStartTime;

  void setStatus(GameStatus status) {
    if (_status == status) return;
    _status = status;
    notifyListeners();
  }

  void addScore(int amount) {
    _score += amount;
    notifyListeners();
  }

  void registerChickenKill({int score = GameConfig.chickenScoreValue}) {
    _score += score;
    _chickensKilledThisLevel += 1;
    notifyListeners();
  }

  void registerBossKill({int score = GameConfig.bossScoreValue}) {
    _score += score;
    _bossesKilled += 1;
    notifyListeners();
  }

  bool loseLife() {
    if (_lives <= 0) return true;
    _lives -= 1;
    _diedThisLevel = true;
    final dead = _lives <= 0;
    if (dead) {
      _status = GameStatus.gameOver;
    }
    notifyListeners();
    return dead;
  }

  void gainLife({int? cap}) {
    final ceiling = cap ?? (_startingLives + 2);
    if (_lives >= ceiling) return;
    _lives += 1;
    if (_lives > _maxLives) {
      _maxLives = _lives;
    }
    notifyListeners();
  }

  void earnCoin(int amount) {
    if (amount <= 0) return;
    _coins += amount;
    _coinsEarnedThisRun += amount;
    notifyListeners();
    onEarnCoin?.call(amount);
  }

  void spendCoins(int amount) {
    if (amount <= 0 || _coins < amount) return;
    _coins -= amount;
    notifyListeners();
  }

  void setCoins(int value) {
    _coins = value;
    notifyListeners();
  }

  void startLevel({
    required int levelId,
    required int startingLives,
  }) {
    _currentLevel = levelId;
    _currentWave = 1;
    _chickensKilledThisLevel = 0;
    _diedThisLevel = false;
    _coinsEarnedThisRun = 0;
    _score = 0;
    _lives = startingLives;
    _startingLives = startingLives;
    _maxLives = startingLives;
    _status = GameStatus.playing;
    _levelStartTime = DateTime.now();
    notifyListeners();
  }

  void setCurrentWave(int wave) {
    if (_currentWave == wave) return;
    _currentWave = wave;
    notifyListeners();
  }

  void completeLevel() {
    _status = GameStatus.levelComplete;
    notifyListeners();
  }

  void pause() {
    if (_status != GameStatus.playing) return;
    _status = GameStatus.paused;
    notifyListeners();
  }

  void resume() {
    if (_status != GameStatus.paused) return;
    _status = GameStatus.playing;
    notifyListeners();
  }

  void reset({int startingLives = GameConfig.startingLives}) {
    _score = 0;
    _lives = startingLives;
    _maxLives = startingLives;
    _startingLives = startingLives;
    _coinsEarnedThisRun = 0;
    _chickensKilledThisLevel = 0;
    _bossesKilled = 0;
    _diedThisLevel = false;
    _currentLevel = 0;
    _currentWave = 0;
    _levelStartTime = null;
    _status = GameStatus.menu;
    notifyListeners();
  }
}
