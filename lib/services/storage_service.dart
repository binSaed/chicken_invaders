import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  StorageService._(this._prefs);

  static const String keyLevelsCompleted = 'levels_completed';
  static const String keyEndlessUnlocked = 'endless_mode_unlocked';
  static const String keyLevelBestScores = 'level_best_scores';
  static const String keyHighScoresEndless = 'high_scores_endless';
  static const String keyCoins = 'coins';
  static const String keyUpgradesOwned = 'upgrades_owned';
  static const String keyCosmeticsOwned = 'cosmetics_owned';
  static const String keyEquippedCosmetics = 'equipped_cosmetics';
  static const String keyMusicVolume = 'settings.music_volume';
  static const String keySfxVolume = 'settings.sfx_volume';
  static const String keyMuted = 'settings.muted';
  static const String keyControlScheme = 'settings.control_scheme';
  static const String keyVersion = 'storage_version';

  static const int currentVersion = 1;

  final SharedPreferences _prefs;

  static Future<StorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    final service = StorageService._(prefs);
    await service._migrate();
    return service;
  }

  Future<void> _migrate() async {
    final version = _prefs.getInt(keyVersion) ?? 0;
    if (version < currentVersion) {
      await _prefs.setInt(keyVersion, currentVersion);
    }
  }

  Set<int> getLevelsCompleted() {
    final raw = _prefs.getString(keyLevelsCompleted);
    if (raw == null || raw.isEmpty) return <int>{};
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => e as int).toSet();
  }

  Future<void> setLevelsCompleted(Set<int> ids) async {
    await _prefs.setString(
      keyLevelsCompleted,
      jsonEncode(ids.toList()..sort()),
    );
  }

  Future<void> markLevelComplete(int id) async {
    final set = getLevelsCompleted()..add(id);
    await setLevelsCompleted(set);
  }

  bool isEndlessUnlocked() => _prefs.getBool(keyEndlessUnlocked) ?? false;

  Future<void> setEndlessUnlocked(bool value) async {
    await _prefs.setBool(keyEndlessUnlocked, value);
  }

  Map<int, int> getLevelBestScores() {
    final raw = _prefs.getString(keyLevelBestScores);
    if (raw == null || raw.isEmpty) return <int, int>{};
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return map.map((k, v) => MapEntry(int.parse(k), v as int));
  }

  Future<void> setLevelBestScore(int levelId, int score) async {
    final scores = getLevelBestScores();
    final existing = scores[levelId] ?? 0;
    if (score > existing) {
      scores[levelId] = score;
      await _prefs.setString(
        keyLevelBestScores,
        jsonEncode(scores.map((k, v) => MapEntry(k.toString(), v))),
      );
    }
  }

  List<Map<String, dynamic>> getEndlessHighScores() {
    final raw = _prefs.getString(keyHighScoresEndless);
    if (raw == null || raw.isEmpty) return <Map<String, dynamic>>[];
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<List<Map<String, dynamic>>> insertEndlessHighScore(
    Map<String, dynamic> entry,
  ) async {
    final list = getEndlessHighScores();
    list.add(entry);
    list.sort((a, b) => (b['score'] as int).compareTo(a['score'] as int));
    final top = list.take(10).toList();
    await _prefs.setString(keyHighScoresEndless, jsonEncode(top));
    return top;
  }

  int getCoins() => _prefs.getInt(keyCoins) ?? 0;

  Future<void> setCoins(int coins) async {
    await _prefs.setInt(keyCoins, coins);
  }

  Map<String, int> getUpgradesOwned() {
    final raw = _prefs.getString(keyUpgradesOwned);
    if (raw == null || raw.isEmpty) return <String, int>{};
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return map.map((k, v) => MapEntry(k, v as int));
  }

  Future<void> setUpgradesOwned(Map<String, int> upgrades) async {
    await _prefs.setString(keyUpgradesOwned, jsonEncode(upgrades));
  }

  Set<String> getCosmeticsOwned() {
    final raw = _prefs.getString(keyCosmeticsOwned);
    if (raw == null || raw.isEmpty) return <String>{};
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => e as String).toSet();
  }

  Future<void> setCosmeticsOwned(Set<String> ids) async {
    await _prefs.setString(keyCosmeticsOwned, jsonEncode(ids.toList()..sort()));
  }

  Map<String, String> getEquippedCosmetics() {
    final raw = _prefs.getString(keyEquippedCosmetics);
    if (raw == null || raw.isEmpty) return <String, String>{};
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return map.map((k, v) => MapEntry(k, v as String));
  }

  Future<void> setEquippedCosmetics(Map<String, String> equipped) async {
    await _prefs.setString(keyEquippedCosmetics, jsonEncode(equipped));
  }

  double getMusicVolume() => _prefs.getDouble(keyMusicVolume) ?? 0.7;

  Future<void> setMusicVolume(double v) =>
      _prefs.setDouble(keyMusicVolume, v.clamp(0, 1));

  double getSfxVolume() => _prefs.getDouble(keySfxVolume) ?? 0.8;

  Future<void> setSfxVolume(double v) =>
      _prefs.setDouble(keySfxVolume, v.clamp(0, 1));

  bool getMuted() => _prefs.getBool(keyMuted) ?? false;

  Future<void> setMuted(bool muted) => _prefs.setBool(keyMuted, muted);

  String getControlScheme() => _prefs.getString(keyControlScheme) ?? 'auto';

  Future<void> setControlScheme(String scheme) =>
      _prefs.setString(keyControlScheme, scheme);
}
