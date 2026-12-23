import 'package:flutter/material.dart';

import '../controllers/progress_controller.dart';
import '../data/reader_catalog_data.dart';
import '../features/alphabet/screens/alphabet_home_screen.dart';
import '../features/numbers/screens/number_learning_screen.dart';
import '../models/word_model.dart';
import '../theme/app_theme.dart';
import '../widgets/progress_bar.dart';
import 'practice_activity_screen.dart';
import 'reader_catalog_screen.dart';
import 'settings_screen.dart';

class ReaderHomeScreen extends StatefulWidget {
  const ReaderHomeScreen({super.key});

  @override
  State<ReaderHomeScreen> createState() => _ReaderHomeScreenState();
}

class _ReaderHomeScreenState extends State<ReaderHomeScreen> {
  final ProgressController _progress = ProgressController();
  bool _voiceEnabled = true;

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  void _openCatalog(String title, List<WordModel> items) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ReaderCatalogScreen(
          title: title,
          items: items,
          voiceEnabled: _voiceEnabled,
          progress: _progress,
        ),
      ),
    );
  }

  void _openNumbers() => Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (routeContext) => NumberLearningScreen(
        voiceEnabled: _voiceEnabled,
        onExit: () => Navigator.of(routeContext).pop(),
      ),
    ),
  );

  void _openAlphabet() => Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (routeContext) => AlphabetHomeScreen(
        voiceEnabled: _voiceEnabled,
        onExit: () => Navigator.of(routeContext).pop(),
        onWordComplete: (_) => _progress.markCorrect(),
      ),
    ),
  );

  Future<void> _openSettings() async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ReaderSettingsScreen(voiceEnabled: _voiceEnabled),
      ),
    );
    if (result != null && mounted) setState(() => _voiceEnabled = result);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Endless Reader'),
      actions: [
        IconButton(
          tooltip: 'Reader settings',
          onPressed: _openSettings,
          icon: const Icon(Icons.settings_rounded),
        ),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFB7E9FF), Color(0xFFDDF7FF)],
            ),
            borderRadius: BorderRadius.circular(28),
          ),
          child: const Row(
            children: [
              Text('\u{1F426}', style: TextStyle(fontSize: 58)),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hello, Little Explorer!',
                      style: TextStyle(
                        fontSize: 21,
                        color: readerInk,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Listen, learn, and say it out loud.',
                      style: TextStyle(color: readerInk),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        const Text(
          'Choose what to learn',
          style: TextStyle(
            color: readerInk,
            fontSize: 22,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.22,
          children: [
            _CategoryCard(
              title: 'Numbers',
              subtitle: '1 to 100',
              icon: Icons.pin_rounded,
              color: const Color(0xFF62DB70),
              onTap: _openNumbers,
            ),
            _CategoryCard(
              title: 'Alphabet',
              subtitle: 'A to Z',
              icon: Icons.abc_rounded,
              color: const Color(0xFFE482F4),
              onTap: _openAlphabet,
            ),
            _CategoryCard(
              title: 'Colors',
              subtitle: '10 colors',
              icon: Icons.palette_rounded,
              color: const Color(0xFFFFD44E),
              onTap: () => _openCatalog('Colors', colorItems),
            ),
            _CategoryCard(
              title: 'Animals',
              subtitle: '15 animals',
              icon: Icons.pets_rounded,
              color: const Color(0xFFFFB84E),
              onTap: () => _openCatalog('Animals', animalItems),
            ),
          ],
        ),
        const SizedBox(height: 22),
        const Text(
          'Practice',
          style: TextStyle(
            color: readerInk,
            fontSize: 22,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Choose an activity and practice all topics.',
          style: TextStyle(color: Colors.black54),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: LearningMode.values
              .map(
                (mode) => ActionChip(
                  avatar: Icon(mode.icon, size: 19, color: readerPurple),
                  label: Text(mode.label),
                  backgroundColor: Colors.white,
                  onPressed: () => Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (_) => PracticeActivityScreen(
                        title: 'Mixed practice',
                        items: allReaderItems,
                        voiceEnabled: _voiceEnabled,
                        progress: _progress,
                        initialMode: mode,
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 22),
        AnimatedBuilder(
          animation: _progress,
          builder: (context, _) => Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Your learning journey',
                        style: TextStyle(
                          fontSize: 18,
                          color: readerInk,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Text(
                      '\u{2B50} ${_progress.stars}',
                      style: const TextStyle(
                        color: readerInk,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ReaderProgressBar(
                  value: (_progress.wordsRead % 10) / 10,
                  label: '${_progress.wordsRead} correct answers',
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: color,
    borderRadius: BorderRadius.circular(24),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, size: 42, color: readerInk),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: readerInk,
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(subtitle, style: const TextStyle(color: readerInk)),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

