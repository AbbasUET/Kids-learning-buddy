import 'package:flutter/material.dart';

import '../models/alphabet_item.dart';

class LetterCard extends StatelessWidget {
  const LetterCard({
    super.key,
    required this.item,
    required this.index,
    required this.showWord,
  });

  final AlphabetItem item;
  final int index;
  final bool showWord;

  static const _colors = <Color>[
    Color(0xFFFFEAB1),
    Color(0xFFDDF5E7),
    Color(0xFFE0E8FF),
    Color(0xFFFFE0EA),
  ];

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 350),
    curve: Curves.easeOut,
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: _colors[index % _colors.length],
      borderRadius: BorderRadius.circular(30),
    ),
    child: Row(
      children: [
        Expanded(
          child: Center(
            child: item.imageAsset == null
                ? Text(item.pictureEmoji, style: const TextStyle(fontSize: 82))
                : Image.asset(
                    item.imageAsset!,
                    height: 112,
                    fit: BoxFit.contain,
                  ),
          ),
        ),
        Container(width: 2, height: 90, color: Colors.white.withOpacity(.8)),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                transitionBuilder: (child, animation) => ScaleTransition(
                  scale: CurvedAnimation(
                    parent: animation,
                    curve: Curves.elasticOut,
                  ),
                  child: FadeTransition(opacity: animation, child: child),
                ),
                child: Text(
                  item.letter,
                  key: ValueKey(item.letter),
                  style: const TextStyle(
                    color: Color(0xFF28324A),
                    fontSize: 76,
                    height: 1,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(height: 5),
              SizedBox(
                height: 22,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: showWord
                      ? Text(
                          item.word,
                          key: ValueKey(item.word),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFF28324A),
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1,
                          ),
                        )
                      : const SizedBox.shrink(key: ValueKey('word-hidden')),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
