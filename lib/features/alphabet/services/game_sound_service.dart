import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

/// Shared sound effects and haptics for learning games.
class GameSoundService {
  GameSoundService._();

  static final GameSoundService instance = GameSoundService._();
  final AudioPlayer _player = AudioPlayer();

  Future<void> _play(String filename, SystemSoundType fallback) async {
    try {
      await _player.stop();
      await _player.play(AssetSource('audio/$filename'));
    } catch (_) {
      try {
        await SystemSound.play(fallback);
      } catch (_) {
        // Keep the activity usable if audio is unavailable.
      }
    }
  }

  Future<void> playCollect() async {
    await _play('correct.wav', SystemSoundType.click);
    try {
      await HapticFeedback.selectionClick();
    } catch (_) {}
  }

  Future<void> playLetterPlaced() => playCollect();

  Future<void> playWrong() async {
    await _play('wrong.wav', SystemSoundType.alert);
    try {
      await HapticFeedback.lightImpact();
    } catch (_) {}
  }

  Future<void> playWrongLetter() => playWrong();

  Future<void> playSuccess() async {
    await _play('correct.wav', SystemSoundType.alert);
    try {
      await HapticFeedback.mediumImpact();
    } catch (_) {}
  }
}
