import 'package:flutter/material.dart';

import '../data/alphabet_data.dart';
import '../models/alphabet_item.dart';
import 'word_learning_screen.dart';

class AlphabetHomeScreen extends StatelessWidget {
  const AlphabetHomeScreen({
    super.key,
    required this.voiceEnabled,
    required this.onExit,
    this.onWordComplete,
  });

  final bool voiceEnabled;
  final VoidCallback onExit;
  final ValueChanged<AlphabetItem>? onWordComplete;

  void _openWord(BuildContext context, int index) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => WordLearningScreen(
          initialIndex: index,
          voiceEnabled: voiceEnabled,
          onWordComplete: onWordComplete,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: IconButton(
        onPressed: onExit,
        tooltip: 'Back',
        icon: const Icon(Icons.arrow_back_rounded),
      ),
      title: const Text('Alphabet words'),
      centerTitle: true,
    ),
    body: LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 430;
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            compact ? 16 : 24,
            16,
            compact ? 16 : 24,
            28,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 860),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Pick a letter to play!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF28324A),
                      fontSize: 25,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Learn a word, then build it one letter at a time.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 20),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: alphabetData.length,
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 140,
                          mainAxisExtent: 104,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                    itemBuilder: (context, index) {
                      final item = alphabetData[index];
                      final color = _letterColors[index % _letterColors.length];
                      return Semantics(
                        button: true,
                        label: '${item.letter} for ${item.word.toLowerCase()}',
                        child: Material(
                          color: color,
                          borderRadius: BorderRadius.circular(22),
                          child: InkWell(
                            onTap: () => _openWord(context, index),
                            borderRadius: BorderRadius.circular(22),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    item.pictureEmoji,
                                    style: const TextStyle(fontSize: 30),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.letter,
                                          style: const TextStyle(
                                            color: Color(0xFF28324A),
                                            fontSize: 22,
                                            height: 1,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          item.word,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Color(0xFF28324A),
                                            fontSize: 11,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}

const _letterColors = <Color>[
  Color(0xFFFFEAB1),
  Color(0xFFDDF5E7),
  Color(0xFFE0E8FF),
  Color(0xFFFFE0EA),
  Color(0xFFDDF4FA),
];
