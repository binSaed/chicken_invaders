import 'dart:async' as async;

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'game/chicken_invaders_game.dart';
import 'game/game_state.dart';
import 'game/levels/level_definitions.dart';
import 'models/high_score.dart';
import 'models/level.dart';
import 'models/settings.dart';
import 'services/audio_service.dart';
import 'services/economy_service.dart';
import 'services/storage_service.dart';
import 'systems/level_manager.dart';
import 'ui/overlays/game_over_overlay.dart';
import 'ui/overlays/high_scores_overlay.dart';
import 'ui/overlays/hud_overlay.dart';
import 'ui/overlays/level_complete_overlay.dart';
import 'ui/overlays/level_select_overlay.dart';
import 'ui/overlays/main_menu_overlay.dart';
import 'ui/overlays/pause_overlay.dart';
import 'ui/overlays/settings_overlay.dart';
import 'ui/overlays/store_overlay.dart';
import 'ui/overlays/wave_banner_overlay.dart';
import 'utils/constants.dart';

const String _waveBannerOverlay = 'wave_banner';

class GameApp extends StatefulWidget {
  const GameApp({super.key, this.storage, this.audio});

  final StorageService? storage;
  final AudioService? audio;

  @override
  State<GameApp> createState() => _GameAppState();
}

class _GameAppState extends State<GameApp> {
  late final ChickenInvadersGame _game;
  late final AudioService _audio;
  EconomyService? _economy;

  StorageService? get _storage => widget.storage;

  async.Timer? _bannerTimer;
  int _waveBannerNumber = 0;
  LevelCompleteSummary? _levelCompleteSummary;
  LevelTheme? _activeTheme;
  bool _initialsSubmitted = false;

  @override
  void initState() {
    super.initState();
    _audio = widget.audio ?? AudioService(storage: _storage);
    if (_storage != null) {
      _audio.applySettingsFromStorage();
      _economy = EconomyService(_storage!);
    }
    _game = ChickenInvadersGame(storage: _storage, economy: _economy)
      ..onWaveBanner = _handleWaveBanner
      ..onLevelComplete = _handleLevelComplete
      ..onGameOver = _handleGameOver
      ..onSfx = (path) => _audio.playSfx(path);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _showMainMenu();
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    super.dispose();
  }

  Set<int> _unlockedLevels() {
    final completed = _storage?.getLevelsCompleted() ?? <int>{};
    final unlocked = <int>{1};
    for (final id in completed) {
      if (id + 1 <= kLevels.last.id) {
        unlocked.add(id + 1);
      }
    }
    unlocked.addAll(completed);
    return unlocked;
  }

  void _showMainMenu() {
    setState(() {
      _game.overlays
        ..clear()
        ..add(Overlays.mainMenu);
      _game.state.setStatus(GameStatus.menu);
    });
  }

  void _showLevelSelect() {
    setState(() {
      _game.overlays
        ..remove(Overlays.mainMenu)
        ..add(Overlays.levelSelect);
      _game.state.setStatus(GameStatus.levelSelect);
    });
  }

  Future<void> _startLevel(int levelId) async {
    final level = levelById(levelId);
    setState(() {
      _activeTheme = level.theme;
      _initialsSubmitted = false;
      _game.overlays
        ..remove(Overlays.mainMenu)
        ..remove(Overlays.levelSelect)
        ..remove(Overlays.gameOver)
        ..remove(Overlays.levelComplete)
        ..remove(Overlays.pauseMenu)
        ..remove(Overlays.settings)
        ..remove(Overlays.highScores)
        ..remove(Overlays.store)
        ..add(Overlays.hud);
      _levelCompleteSummary = null;
    });
    _game.resumeEngine();
    _game.state.resume();
    await _game.startLevel(levelId);
    final musicPath = _levelMusic(levelId);
    if (musicPath != null) {
      _audio.playMusic(musicPath);
    }
  }

  String? _levelMusic(int levelId) {
    final level = levelById(levelId);
    return level.music;
  }

  void _handleWaveBanner(int wave) {
    setState(() {
      _waveBannerNumber = wave;
      _game.overlays.add(_waveBannerOverlay);
    });
    _bannerTimer?.cancel();
    _bannerTimer = async.Timer(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      setState(() {
        _game.overlays.remove(_waveBannerOverlay);
      });
    });
  }

  void _handleLevelComplete(LevelCompleteSummary summary) {
    setState(() {
      _levelCompleteSummary = summary;
      _game.pauseEngine();
      _game.overlays.add(Overlays.levelComplete);
    });
    _audio.stopMusic();
    _audio.playSfx(SfxPaths.levelComplete);
  }

  void _handleGameOver() {
    setState(() {
      _game.pauseEngine();
      _game.overlays.add(Overlays.gameOver);
    });
    _audio.stopMusic();
  }

  Future<void> _continueFromLevelComplete() async {
    final summary = _levelCompleteSummary;
    setState(() {
      _game.overlays.remove(Overlays.levelComplete);
      _levelCompleteSummary = null;
      _game.resumeEngine();
    });
    final nextId = (summary?.level.id ?? 0) + 1;
    if (nextId > kLevels.last.id) {
      _showMainMenu();
    } else {
      await _startLevel(nextId);
    }
  }

  Future<void> _restartLevel() async {
    final levelId = _game.state.currentLevel == 0
        ? 1
        : _game.state.currentLevel;
    setState(() {
      _game.overlays
        ..remove(Overlays.gameOver)
        ..remove(Overlays.pauseMenu);
      _game.resumeEngine();
    });
    await _startLevel(levelId);
  }

  void _exitToMenu() {
    _audio.stopMusic();
    _bannerTimer?.cancel();
    setState(() {
      _game.overlays
        ..remove(Overlays.gameOver)
        ..remove(Overlays.levelComplete)
        ..remove(Overlays.pauseMenu)
        ..remove(_waveBannerOverlay)
        ..remove(Overlays.hud);
      _levelCompleteSummary = null;
      _game.resumeEngine();
      _game.endLevel();
    });
    _showMainMenu();
  }

  void _togglePause() {
    if (_game.overlays.isActive(Overlays.pauseMenu)) {
      setState(() {
        _game.overlays.remove(Overlays.pauseMenu);
        _game.resumeEngine();
        _game.state.resume();
      });
    } else if (_game.state.status == GameStatus.playing) {
      setState(() {
        _game.overlays.add(Overlays.pauseMenu);
        _game.pauseEngine();
        _game.state.pause();
      });
    }
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      _togglePause();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Chicken Invaders',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        textTheme: const TextTheme().apply(
          bodyColor: Colors.white,
          displayColor: Colors.white,
        ),
      ),
      home: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: _ThemedScreenBackground(theme: _activeTheme),
            ),
            Center(
              child: AspectRatio(
                aspectRatio: 360 / 640,
                child: Focus(
                  autofocus: true,
                  onKeyEvent: _handleKey,
                  child: GameWidget<ChickenInvadersGame>(
                    game: _game,
                    overlayBuilderMap: {
                      Overlays.hud: (context, game) => HudOverlay(
                        state: game.state,
                        game: game,
                        onPause: _togglePause,
                      ),
                      _waveBannerOverlay: (context, game) =>
                          WaveBannerOverlay(waveIndex: _waveBannerNumber),
                      Overlays.levelComplete: (context, game) {
                        final summary = _levelCompleteSummary;
                        if (summary == null) return const SizedBox.shrink();
                        return LevelCompleteOverlay(
                          summary: summary,
                          onContinue: _continueFromLevelComplete,
                          onMenu: _exitToMenu,
                          onStore: _economy != null ? _showStore : null,
                        );
                      },
                      Overlays.gameOver: (context, game) {
                        final endless = game.state.currentLevel == 0;
                        final qualifies =
                            endless &&
                            (_storage == null
                                ? false
                                : _qualifiesEndless(game.state.score));
                        return GameOverOverlay(
                          score: game.state.score,
                          wave: game.state.currentWave,
                          endlessMode: endless,
                          qualifiesAsHighScore: qualifies,
                          initialsSubmitted: _initialsSubmitted,
                          onRestart: _restartLevel,
                          onMenu: _exitToMenu,
                          onSubmitInitials: qualifies && !_initialsSubmitted
                              ? _submitEndlessHighScore
                              : null,
                        );
                      },
                      Overlays.mainMenu: (context, game) => MainMenuOverlay(
                        coins: _economy?.coins ?? 0,
                        endlessUnlocked: true,
                        onPlay: _showLevelSelect,
                        onEndless: _startEndless,
                        onStore: _showStore,
                        onSettings: () => _showSettings(),
                        onHighScores: _showHighScores,
                      ),
                      Overlays.levelSelect: (context, game) =>
                          LevelSelectOverlay(
                            unlockedLevelIds: _unlockedLevels(),
                            bestScores: _storage?.getLevelBestScores() ?? {},
                            onSelect: (id) => _startLevel(id),
                            onBack: _showMainMenu,
                          ),
                      Overlays.pauseMenu: (context, game) => PauseOverlay(
                        onResume: _togglePause,
                        onRestart: _restartLevel,
                        onMenu: _exitToMenu,
                      ),
                      Overlays.settings: (context, game) => SettingsOverlay(
                        initial: _audio.settings,
                        onClose: _hideSettings,
                        onChanged: _onSettingsChanged,
                      ),
                      Overlays.highScores: (context, game) => HighScoresOverlay(
                        endlessScores: _loadEndlessScores(),
                        levelBestScores: _storage?.getLevelBestScores() ?? {},
                        onClose: _hideHighScores,
                      ),
                      Overlays.store: (context, game) {
                        final econ = _economy;
                        if (econ == null) {
                          return Center(
                            child: TextButton(
                              onPressed: _hideStore,
                              child: const Text('Store unavailable'),
                            ),
                          );
                        }
                        return StoreOverlay(
                          economy: econ,
                          onClose: _hideStore,
                          onChanged: _onStoreChanged,
                        );
                      },
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _startEndless() async {
    setState(() {
      _activeTheme = LevelTheme.space;
      _initialsSubmitted = false;
      _game.overlays
        ..clear()
        ..add(Overlays.hud);
    });
    _game.resumeEngine();
    await _game.startEndless();
    _audio.playMusic(MusicPaths.level3);
  }

  bool _qualifiesEndless(int score) {
    final scores = _loadEndlessScores();
    if (scores.length < 10) return score > 0;
    return score > scores.last.score;
  }

  Future<void> _submitEndlessHighScore(String initials) async {
    final s = _storage;
    if (s == null) return;
    await s.insertEndlessHighScore({
      'name': initials.trim().isEmpty ? '???' : initials,
      'score': _game.state.score,
      'wave': _game.state.currentWave,
      'dateIso': DateTime.now().toIso8601String(),
    });
    if (mounted) {
      setState(() {
        _initialsSubmitted = true;
      });
    }
  }

  List<HighScore> _loadEndlessScores() {
    final raw = _storage?.getEndlessHighScores() ?? [];
    return raw.map(HighScore.fromJson).toList();
  }

  void _showSettings() {
    setState(() {
      _game.overlays.add(Overlays.settings);
    });
  }

  void _hideSettings() {
    setState(() {
      _game.overlays.remove(Overlays.settings);
    });
  }

  void _showHighScores() {
    setState(() {
      _game.overlays.add(Overlays.highScores);
    });
  }

  void _hideHighScores() {
    setState(() {
      _game.overlays.remove(Overlays.highScores);
    });
  }

  Future<void> _onSettingsChanged(GameSettings settings) async {
    await _audio.setMusicVolume(settings.musicVolume);
    await _audio.setSfxVolume(settings.sfxVolume);
    await _audio.setMuted(settings.muted);
  }

  void _showStore() {
    setState(() {
      _game.overlays.add(Overlays.store);
    });
  }

  void _hideStore() {
    setState(() {
      _game.overlays.remove(Overlays.store);
    });
  }

  void _onStoreChanged() {
    _game.refreshPlayerFromEconomy();
    if (mounted) setState(() {});
  }
}

class _ThemedScreenBackground extends StatelessWidget {
  const _ThemedScreenBackground({required this.theme});

  final LevelTheme? theme;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      decoration: BoxDecoration(gradient: _gradientFor(theme)),
    );
  }

  Gradient _gradientFor(LevelTheme? theme) {
    if (theme == null) {
      return const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.black, Colors.black],
      );
    }

    switch (theme) {
      case LevelTheme.pasture:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF4FC3F7),
            Color(0xFFB3E5FC),
            Color(0xFF66BB6A),
            Color(0xFF388E3C),
          ],
          stops: [0.0, 0.55, 0.82, 1.0],
        );
      case LevelTheme.clouds:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF0D47A1),
            Color(0xFF1976D2),
            Color(0xFF42A5F5),
            Color(0xFF90CAF9),
          ],
        );
      case LevelTheme.space:
        return const RadialGradient(
          center: Alignment(0.0, -0.4),
          radius: 1.4,
          colors: [Colors.black, Colors.black],
        );
    }
  }
}
