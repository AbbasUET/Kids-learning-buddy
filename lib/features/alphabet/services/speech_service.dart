import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_tts/flutter_tts.dart';

class AlphabetSpeechService {
  AlphabetSpeechService._();

  static final AlphabetSpeechService instance = AlphabetSpeechService._();

  final FlutterTts _tts = FlutterTts();
  bool _ready = false;

  Future<void> _prepare() async {
    if (_ready) return;
    final englishAvailable = await _tts.isLanguageAvailable('en-US');
    await _tts.setLanguage(englishAvailable == true ? 'en-US' : 'en');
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
      final result = await _tts.speak(words);
      if (result != 1) {
        debugPrint(
          'Text-to-speech did not start (result: $result). '
          'On an emulator, install/enable Speech Services by Google '
          'and download an English voice.',
        );
      }
    } catch (error) {
      debugPrint('Text-to-speech unavailable: $error');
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
