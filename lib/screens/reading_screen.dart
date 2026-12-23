import 'dart:async';

import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_recognition_result.dart';

import '../models/word_model.dart';
import '../services/speech_to_text_service.dart';
import '../services/text_to_speech_service.dart';
import '../theme/app_theme.dart';
import '../widgets/voice_button.dart';
import '../widgets/word_card.dart';

class ReadingScreen extends StatefulWidget {
  const ReadingScreen({
    super.key,
    required this.word,
    required this.voiceEnabled,
  });
  final WordModel word;
  final bool voiceEnabled;

  @override
  State<ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends State<ReadingScreen> {
  final SpeechToTextService _speech = SpeechToTextService.instance;
  bool _available = false;
  bool _listening = false;
  bool _initializing = false;
  bool _stopping = false;
  bool _finished = false;
  String _recognized = '';
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.voiceEnabled) {
      TextToSpeechService.instance.speak('Your turn. Say ${widget.word.word}.');
    }
  }

  Future<void> _startListening() async {
    if (_initializing || _listening || _finished) return;
    setState(() {
      _error = null;
      _recognized = '';
      _initializing = true;
    });
    try {
      final available = await _speech.initialize(onStatus: _onStatus);
      if (!mounted) return;
      if (!available) {
        setState(() {
          _initializing = false;
          _error = 'Speech recognition is not available. You can try again or skip this word.';
        });
        return;
      }
      setState(() {
        _available = true;
        _initializing = false;
        _listening = true;
      });
      await _speech.listen(onResult: _onResult, onStatus: _onStatus);
      if (mounted && !_speech.isListening) setState(() => _listening = false);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _initializing = false;
        _listening = false;
        _error = error.toString().replaceFirst('Bad state: ', '');
      });
    }
  }

  void _onResult(SpeechRecognitionResult result) {
    if (!mounted || _finished) return;
    setState(() => _recognized = result.recognizedWords);
    if (result.finalResult && result.recognizedWords.trim().isNotEmpty) {
      unawaited(_finish(result.recognizedWords));
    }
  }

  void _onStatus(String status) {
    if (!mounted || _finished || status == 'listening') return;
    setState(() {
      _listening = false;
      if (_speech.lastError != null) _error = _speech.lastError;
    });
  }

  Future<void> _stopListening() async {
    if (_stopping || !_listening) return;
    setState(() => _stopping = true);
    try {
      await _speech.stop();
    } finally {
      if (mounted) setState(() {
        _listening = false;
        _stopping = false;
      });
    }
    if (mounted && _recognized.trim().isNotEmpty) await _finish(_recognized);
  }

  Future<void> _finish(String phrase) async {
    if (_finished) return;
    _finished = true;
    await _speech.stop();
    if (widget.voiceEnabled) {
      await TextToSpeechService.instance.speak('I heard: $phrase.');
    }
    if (mounted) Navigator.pop(context, phrase);
  }

  @override
  void dispose() {
    unawaited(_speech.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: IconButton(
        onPressed: () => Navigator.pop(context),
        icon: const Icon(Icons.arrow_back_rounded),
      ),
      title: const Text('Voice practice'),
    ),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Say this word out loud',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              color: readerInk,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 18),
          WordCard(word: widget.word),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Icon(
                  _listening
                      ? Icons.graphic_eq_rounded
                      : Icons.mic_none_rounded,
                  color: _listening ? Colors.redAccent : readerPurple,
                  size: 38,
                ),
                const SizedBox(height: 8),
                Text(
                  _initializing
                      ? 'Getting the microphone ready…'
                      : _listening
                      ? 'Listening…'
                      : _recognized.isNotEmpty
                      ? 'I heard “$_recognized”'
                      : 'Tap the microphone, then say “${widget.word.word}”.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: readerInk,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.deepOrange),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
          VoiceButton(
            onPressed: _initializing || _stopping
                ? null
                : _listening
                ? _stopListening
                : _startListening,
            enabled: !_initializing && !_stopping,
            listening: _listening || _initializing,
            label: _initializing
                ? 'Preparing microphone…'
                : _stopping
                ? 'Stopping…'
                : _listening
                ? 'Stop listening'
                : 'Start speaking',
          ),
          if (!_listening && _recognized.trim().isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: OutlinedButton.icon(
                onPressed: () => _finish(_recognized),
                icon: const Icon(Icons.check_rounded),
                label: const Text('Check what I said'),
              ),
            ),
          if (!_available && !_initializing && _error == null)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: Text(
                'Microphone access starts when you tap the button.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54),
              ),
            ),
        ],
      ),
    ),
  );
}
