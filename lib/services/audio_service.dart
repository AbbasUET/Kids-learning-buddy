import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_tts/flutter_tts.dart';

class AudioService {
  AudioService._();
  static final AudioService instance = AudioService._();
  final FlutterTts _tts = FlutterTts();
  bool _ready = false;

  Future<void> _prepare() async {
    if (_ready) return;
    final englishAvailable = await _tts.isLanguageAvailable('en-US');
    await _tts.setLanguage(englishAvailable == true ? 'en-US' : 'en');
    await _tts.setSpeechRate(0.42);
    await _tts.setPitch(1.08);
    await _tts.setVolume(1.0);
    _ready = true;
  }

  Future<void> speak(String phrase) async {
    try {
      await _prepare();
      await _tts.stop();
      final result = await _tts.speak(phrase);
      if (result != 1) {
        debugPrint(
          'Text-to-speech did not start (result: $result). '
          'On an emulator, install/enable Speech Services by Google '
          'and download an English voice.',
        );
      }
    } catch (error) {
      debugPrint('Text-to-speech unavailable: $error');
      // Keep the lesson usable if a device has no speech engine available.
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }
}
