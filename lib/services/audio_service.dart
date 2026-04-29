import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/services.dart';

import '../models/settings.dart';
import '../services/storage_service.dart';

abstract class AudioBackend {
  Future<void> preloadSfx(List<String> paths);
  Future<void> playSfx(String path, {double volume = 1});
  Future<void> playMusic(String path, {double volume = 1, bool loop = true});
  Future<void> stopMusic();
  Future<void> setMusicVolume(double volume);
}

class FlameAudioBackend implements AudioBackend {
  bool _musicPlaying = false;

  @override
  Future<void> preloadSfx(List<String> paths) async {
    if (paths.isEmpty) return;
    await FlameAudio.audioCache.loadAll(paths);
  }

  @override
  Future<void> playSfx(String path, {double volume = 1}) async {
    if (volume <= 0) return;
    await FlameAudio.play(path, volume: volume);
  }

  @override
  Future<void> playMusic(
    String path, {
    double volume = 1,
    bool loop = true,
  }) async {
    if (volume <= 0) {
      await stopMusic();
      return;
    }
    if (loop) {
      await FlameAudio.bgm.play(path, volume: volume);
    } else {
      await FlameAudio.play(path, volume: volume);
    }
    _musicPlaying = true;
  }

  @override
  Future<void> stopMusic() async {
    if (!_musicPlaying) return;
    await FlameAudio.bgm.stop();
    _musicPlaying = false;
  }

  @override
  Future<void> setMusicVolume(double volume) async {
    if (!_musicPlaying) return;
    try {
      // ignore: invalid_use_of_internal_member
      await FlameAudio.bgm.audioPlayer.setVolume(volume);
    } catch (_) {
      // best-effort; flame_audio API may differ across versions
    }
  }
}

class FakeAudioBackend implements AudioBackend {
  final List<String> sfxPlays = <String>[];
  final List<String> musicPlays = <String>[];
  String? currentMusic;
  bool musicStopped = true;
  double currentMusicVolume = 1;

  @override
  Future<void> playMusic(String path, {double volume = 1, bool loop = true}) async {
    musicPlays.add(path);
    currentMusic = path;
    musicStopped = false;
    currentMusicVolume = volume;
  }

  @override
  Future<void> playSfx(String path, {double volume = 1}) async {
    sfxPlays.add(path);
  }

  @override
  Future<void> preloadSfx(List<String> paths) async {}

  @override
  Future<void> stopMusic() async {
    musicStopped = true;
    currentMusic = null;
  }

  @override
  Future<void> setMusicVolume(double volume) async {
    currentMusicVolume = volume;
  }
}

class AudioService {
  AudioService({
    AudioBackend? backend,
    GameSettings? settings,
    StorageService? storage,
  })  : _backend = backend ?? FlameAudioBackend(),
        _settings = settings ?? GameSettings(),
        _storage = storage;

  final AudioBackend _backend;
  GameSettings _settings;
  final StorageService? _storage;
  bool? _hasAudio;

  GameSettings get settings => _settings;

  Future<bool> _ensureAudioAvailable() async {
    if (_hasAudio != null) return _hasAudio!;
    if (_backend is! FlameAudioBackend) {
      _hasAudio = true;
      return true;
    }
    for (final probe in const [
      'assets/audio/music/menu.wav',
      'assets/audio/sfx/laser.wav',
    ]) {
      try {
        await rootBundle.load(probe);
        _hasAudio = true;
        return true;
      } catch (_) {}
    }
    _hasAudio = false;
    return false;
  }

  Future<void> applySettingsFromStorage() async {
    final s = _storage;
    if (s == null) return;
    _settings = GameSettings(
      musicVolume: s.getMusicVolume(),
      sfxVolume: s.getSfxVolume(),
      muted: s.getMuted(),
      controlScheme: controlSchemeFromString(s.getControlScheme()),
    );
    await _backend.setMusicVolume(_settings.effectiveMusicVolume());
  }

  Future<void> setMusicVolume(double volume) async {
    _settings.musicVolume = volume.clamp(0, 1);
    await _backend.setMusicVolume(_settings.effectiveMusicVolume());
    await _storage?.setMusicVolume(_settings.musicVolume);
  }

  Future<void> setSfxVolume(double volume) async {
    _settings.sfxVolume = volume.clamp(0, 1);
    await _storage?.setSfxVolume(_settings.sfxVolume);
  }

  Future<void> setMuted(bool muted) async {
    _settings.muted = muted;
    await _backend.setMusicVolume(_settings.effectiveMusicVolume());
    await _storage?.setMuted(muted);
  }

  Future<void> setControlScheme(ControlScheme scheme) async {
    _settings.controlScheme = scheme;
    await _storage?.setControlScheme(controlSchemeToString(scheme));
  }

  Future<void> preloadSfx(List<String> paths) => _backend.preloadSfx(paths);

  Future<void> playSfx(String path) async {
    if (!await _ensureAudioAvailable()) return;
    try {
      await _backend.playSfx(path, volume: _settings.effectiveSfxVolume());
    } catch (_) {}
  }

  Future<void> playMusic(String path) async {
    if (!await _ensureAudioAvailable()) return;
    try {
      await _backend.playMusic(path, volume: _settings.effectiveMusicVolume());
    } catch (_) {}
  }

  Future<void> stopMusic() async {
    try {
      await _backend.stopMusic();
    } catch (_) {}
  }
}
