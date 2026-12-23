import 'package:flutter_tts/flutter_tts.dart';

/// Keeps text-to-speech setup separate from the number lesson widgets.
class NumberSpeechService {
  NumberSpeechService._();

  static final NumberSpeechService instance = NumberSpeechService._();

  final FlutterTts _tts = FlutterTts();
  bool _ready = false;

  Future<void> _prepare() async {
    if (_ready) return;
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.38);
    await _tts.setPitch(1.08);
    await _tts.setVolume(1.0);
    await _tts.awaitSpeakCompletion(true);
    _ready = true;
  }

  Future<void> speak(String text) async {
    try {
      await _prepare();
      await _tts.stop();
      await _tts.speak(text);
    } catch (_) {
      // The visual lesson remains usable if speech isn't available.
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {
      // Ignore speech engine shutdown errors.
    }
  }
}
