import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

class SpeechToTextService {
  SpeechToTextService._();
  static final SpeechToTextService instance = SpeechToTextService._();

  final SpeechToText _speech = SpeechToText();
  bool _initialized = false;
  bool _startingListening = false;
  bool _activeListening = false;
  Future<bool>? _initialization;
  String? lastError;
  void Function(String status)? _statusListener;

  bool get isListening =>
      _startingListening || _activeListening || _speech.isListening;

  Future<bool> initialize({void Function(String status)? onStatus}) {
    _statusListener = onStatus;
    if (_initialized) return Future<bool>.value(true);
    final pending = _initialization;
    if (pending != null) return pending;
    final future = _initialize();
    _initialization = future;
    return future.whenComplete(() {
      if (identical(_initialization, future)) _initialization = null;
    });
  }

  Future<bool> _initialize() async {
    try {
      lastError = null;
      _initialized = await _speech.initialize(
        onStatus: _handleStatus,
        onError: (error) {
          lastError = error.errorMsg;
          _startingListening = false;
          _activeListening = false;
          _statusListener?.call('notListening');
        },
      );
      return _initialized;
    } catch (error) {
      lastError = error.toString();
      return false;
    }
  }

  Future<void> listen({
    required void Function(SpeechRecognitionResult result) onResult,
    void Function(String status)? onStatus,
  }) async {
    if (!_initialized && !await initialize(onStatus: onStatus)) {
      throw StateError(lastError ?? 'Speech recognition is unavailable.');
    }
    lastError = null;
    if (onStatus != null) _statusListener = onStatus;
    if (_startingListening) return;
    if (_activeListening || _speech.isListening) {
      try {
        await _speech.cancel();
      } catch (_) {
        // Reset local state even if the browser has already ended recognition.
      } finally {
        _startingListening = false;
        _activeListening = false;
      }
      await Future<void>.delayed(const Duration(milliseconds: 120));
    }

    _startingListening = true;
    _activeListening = true;
    try {
      await _speech.listen(
        onResult: onResult,
        listenOptions: SpeechListenOptions(
          partialResults: true,
          listenFor: const Duration(seconds: 8),
          pauseFor: const Duration(seconds: 2),
        ),
      );
      _startingListening = false;
    } catch (_) {
      _startingListening = false;
      _activeListening = false;
      try {
        await _speech.cancel();
      } catch (_) {}
      rethrow;
    }
  }

  void _handleStatus(String status) {
    final normalized = status.toLowerCase();
    if (normalized == 'listening') {
      _startingListening = false;
      _activeListening = true;
    } else if (normalized == 'notlistening' || normalized == 'done') {
      _startingListening = false;
      _activeListening = false;
    }
    _statusListener?.call(status);
  }

  Future<void> stop() async {
    try {
      await _speech.stop();
    } finally {
      _startingListening = false;
      _activeListening = false;
    }
  }

  Future<void> cancel() async {
    try {
      await _speech.cancel();
    } finally {
      _startingListening = false;
      _activeListening = false;
    }
  }
}
