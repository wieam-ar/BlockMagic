import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _keyBestScore = 'best_score';
  static const String _keyTotalGames = 'total_games';
  static const String _keyBlocksPlaced = 'blocks_placed';
  static const String _keyLinesCleared = 'lines_cleared';
  static const String _keySoundEnabled = 'sound_enabled';
  static const String _keyMusicEnabled = 'music_enabled';
  static const String _keyVibrationEnabled = 'vibration_enabled';
  static const String _keyHammerCount = 'hammer_count';
  static const String _keyBombCount = 'bomb_count';
  static const String _keyShuffleCount = 'shuffle_count';
  static const String _keyUndoCount = 'undo_count';
  static const String _keyLevelProgress = 'level_progress';

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Scores & Stats
  int getBestScore() => _prefs?.getInt(_keyBestScore) ?? 0;
  Future<void> setBestScore(int score) async {
    if (score > getBestScore()) {
      await _prefs?.setInt(_keyBestScore, score);
    }
  }

  int getTotalGames() => _prefs?.getInt(_keyTotalGames) ?? 0;
  Future<void> incrementTotalGames() async {
    await _prefs?.setInt(_keyTotalGames, getTotalGames() + 1);
  }

  int getBlocksPlaced() => _prefs?.getInt(_keyBlocksPlaced) ?? 0;
  Future<void> addBlocksPlaced(int count) async {
    await _prefs?.setInt(_keyBlocksPlaced, getBlocksPlaced() + count);
  }

  int getLinesCleared() => _prefs?.getInt(_keyLinesCleared) ?? 0;
  Future<void> addLinesCleared(int count) async {
    await _prefs?.setInt(_keyLinesCleared, getLinesCleared() + count);
  }

  // Settings
  bool getSoundEnabled() => _prefs?.getBool(_keySoundEnabled) ?? true;
  Future<void> setSoundEnabled(bool enabled) async => await _prefs?.setBool(_keySoundEnabled, enabled);

  bool getMusicEnabled() => _prefs?.getBool(_keyMusicEnabled) ?? true;
  Future<void> setMusicEnabled(bool enabled) async => await _prefs?.setBool(_keyMusicEnabled, enabled);

  bool getVibrationEnabled() => _prefs?.getBool(_keyVibrationEnabled) ?? true;
  Future<void> setVibrationEnabled(bool enabled) async => await _prefs?.setBool(_keyVibrationEnabled, enabled);

  // Boosters
  int getHammerCount() => _prefs?.getInt(_keyHammerCount) ?? 3;
  Future<void> setHammerCount(int count) async => await _prefs?.setInt(_keyHammerCount, count);

  int getBombCount() => _prefs?.getInt(_keyBombCount) ?? 2;
  Future<void> setBombCount(int count) async => await _prefs?.setInt(_keyBombCount, count);

  int getShuffleCount() => _prefs?.getInt(_keyShuffleCount) ?? 3;
  Future<void> setShuffleCount(int count) async => await _prefs?.setInt(_keyShuffleCount, count);

  int getUndoCount() => _prefs?.getInt(_keyUndoCount) ?? 3;
  Future<void> setUndoCount(int count) async => await _prefs?.setInt(_keyUndoCount, count);

  // Level Progress
  int getUnlockedLevel() => _prefs?.getInt(_keyLevelProgress) ?? 1;
  Future<void> setUnlockedLevel(int level) async {
    if (level > getUnlockedLevel()) {
      await _prefs?.setInt(_keyLevelProgress, level);
    }
  }

  // Level Stars
  int getLevelStars(int level) => _prefs?.getInt('level_stars_$level') ?? 0;
  Future<void> setLevelStars(int level, int stars) async {
    final current = getLevelStars(level);
    if (stars > current) {
      await _prefs?.setInt('level_stars_$level', stars);
    }
  }

  // Reset Progress
  Future<void> resetProgress() async {
    await _prefs?.clear();
  }
}
