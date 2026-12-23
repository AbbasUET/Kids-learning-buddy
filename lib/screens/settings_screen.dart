import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class ReaderSettingsScreen extends StatefulWidget {
  const ReaderSettingsScreen({super.key, required this.voiceEnabled});
  final bool voiceEnabled;

  @override
  State<ReaderSettingsScreen> createState() => _ReaderSettingsScreenState();
}

class _ReaderSettingsScreenState extends State<ReaderSettingsScreen> {
  late bool _voiceEnabled = widget.voiceEnabled;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Reader settings')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
          ),
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: const Icon(Icons.volume_up_rounded, color: readerPurple),
            title: const Text(
              'Spoken words',
              style: TextStyle(color: readerInk, fontWeight: FontWeight.w800),
            ),
            subtitle: const Text('Speak words and reading feedback aloud.'),
            value: _voiceEnabled,
            onChanged: (value) => setState(() => _voiceEnabled = value),
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Voice practice listens only after you tap the microphone. Your device may ask for microphone and speech-recognition permission.',
          style: TextStyle(color: Colors.black54, height: 1.45),
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: () => Navigator.pop(context, _voiceEnabled),
          child: const Text('Save settings'),
        ),
      ],
    ),
  );
}
