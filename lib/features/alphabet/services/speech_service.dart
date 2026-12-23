import 'package:flutter_tts/flutter_tts.dart';

class AlphabetSpeechService {
  AlphabetSpeechService._();

  static final AlphabetSpeechService instance = AlphabetSpeechService._();

  final FlutterTts _tts = FlutterTts();
  bool _ready = false;

  Future<void> _prepare() async {
    if (_ready) return;
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(.42);
    await _tts.setPitch(1.08);
    await _tts.setVolume(1);
    await _tts.awaitSpeakCompletion(true);
    _ready = true;
  }

  Future<void> speak(String words) async {
    try {
      await _prepare();
      await _tts.stop();
      await _tts.speak(words);
    } catch (_) {
      // Keep the activity usable if text-to-speech is unavailable.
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
