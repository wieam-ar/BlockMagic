import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:blockmagic/core/services/storage_service.dart';

/// All sound effects used by the game. Files live in assets/sounds/.
enum Sfx { tap, pick, place, invalid, clear, combo, win, gameOver, booster, coin }

/// Efficient, non-blocking SFX pool + looping background music.
/// Every call fails silently and quickly, so hardware audio codec issues never freeze the game.
class AudioService {
  AudioService(this._storage);

  final StorageService _storage;

  static const String _musicFile = 'sounds/music.wav';
  static const Map<Sfx, String> _files = {
    Sfx.tap: 'sounds/tap.wav',
    Sfx.pick: 'sounds/pick.wav',
    Sfx.place: 'sounds/place.wav',
    Sfx.invalid: 'sounds/invalid.wav',
    Sfx.clear: 'sounds/clear.wav',
    Sfx.combo: 'sounds/combo.wav',
    Sfx.win: 'sounds/win.wav',
    Sfx.gameOver: 'sounds/game_over.wav',
    Sfx.booster: 'sounds/booster.wav',
    Sfx.coin: 'sounds/coin.wav',
  };

  final List<AudioPlayer> _pool = [];
  final AudioPlayer _music = AudioPlayer();
  int _next = 0;
  bool _musicStarted = false;

  Future<void> init() async {
    for (var i = 0; i < 4; i++) {
      final p = AudioPlayer();
      _pool.add(p);
    }
  }

  /// Fire-and-forget sound effect with strict timeout to prevent UI thread lockups.
  void play(Sfx sfx, {double volume = 1.0, double rate = 1.0}) {
    if (!_storage.getSoundEnabled()) return;
    final file = _files[sfx];
    if (file == null || _pool.isEmpty) return;

    final player = _pool[_next];
    _next = (_next + 1) % _pool.length;

    unawaited(() async {
      try {
        await player.stop().timeout(const Duration(milliseconds: 150), onTimeout: () {});
        await player.setVolume(volume.clamp(0.0, 1.0));
        await player.play(AssetSource(file)).timeout(const Duration(milliseconds: 500), onTimeout: () {});
      } catch (e) {
        debugPrint('SFX $sfx handled: $e');
      }
    }());
  }

  Future<void> startMusic() async {
    if (!_storage.getMusicEnabled()) return;
    try {
      await _music.setReleaseMode(ReleaseMode.loop);
      await _music.setVolume(0.3);
      await _music.play(AssetSource(_musicFile)).timeout(const Duration(milliseconds: 1500), onTimeout: () {});
      _musicStarted = true;
    } catch (e) {
      debugPrint('Music failed: $e');
    }
  }

  /// Call after the music toggle changes in Settings.
  Future<void> syncMusic() async {
    if (_storage.getMusicEnabled()) {
      if (_musicStarted) {
        try {
          await _music.resume();
        } catch (_) {}
      } else {
        await startMusic();
      }
    } else {
      try {
        await _music.pause();
      } catch (_) {}
    }
  }

  Future<void> pauseMusic() async {
    try {
      await _music.pause();
    } catch (_) {}
  }

  Future<void> resumeMusic() async {
    if (!_storage.getMusicEnabled() || !_musicStarted) return;
    try {
      await _music.resume();
    } catch (_) {}
  }

  Future<void> dispose() async {
    for (final p in _pool) {
      await p.dispose();
    }
    await _music.dispose();
  }
}
