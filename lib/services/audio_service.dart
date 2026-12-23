import 'package:flutter_tts/flutter_tts.dart';

class AudioService {
  AudioService._();
  static final AudioService instance = AudioService._();
  final FlutterTts _tts = FlutterTts();
  bool _ready = false;

  Future<void> _prepare() async {
    if (_ready) return;
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.42);
    await _tts.setPitch(1.08);
    await _tts.setVolume(1.0);
    _ready = true;
  }

  Future<void> speak(String phrase) async {
    try {
      await _prepare();
      await _tts.stop();
      await _tts.speak(phrase);
    } catch (_) {
      // Keep the lesson usable if a device has no speech engine available.
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }
}
