import 'audio_service.dart';

class TextToSpeechService {
  TextToSpeechService._();
  static final TextToSpeechService instance = TextToSpeechService._();

  Future<void> speak(String text) => AudioService.instance.speak(text);
  Future<void> stop() => AudioService.instance.stop();
}
