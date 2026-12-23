import 'package:flutter/material.dart';

import '../controllers/progress_controller.dart';
import '../models/word_model.dart';
import '../theme/app_theme.dart';
import 'practice_activity_screen.dart';

class ReaderCatalogScreen extends StatelessWidget {
  const ReaderCatalogScreen({
    super.key,
    required this.title,
    required this.items,
    required this.voiceEnabled,
    required this.progress,
  });

  final String title;
  final List<WordModel> items;
  final bool voiceEnabled;
  final ProgressController progress;

  void _open(BuildContext context, LearningMode mode, {int index = 0}) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => PracticeActivityScreen(
          title: title,
          items: items,
          voiceEnabled: voiceEnabled,
          progress: progress,
          initialMode: mode,
          initialIndex: index,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
      children: [
        const Text(
          'Pick an activity',
          style: TextStyle(
            color: readerInk,
            fontSize: 22,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: LearningMode.values
              .map(
                (mode) => ActionChip(
                  avatar: Icon(mode.icon, color: readerPurple, size: 19),
                  label: Text(mode.label),
                  backgroundColor: Colors.white,
                  onPressed: () => _open(context, mode),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 22),
        Text(
          '${items.length} learning cards',
          style: const TextStyle(
            color: readerInk,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: .9,
          ),
          itemBuilder: (context, index) {
            final item = items[index];
            return Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              child: InkWell(
                onTap: () => _open(context, LearningMode.listen, index: index),
                borderRadius: BorderRadius.circular(22),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            item.emoji,
                            style: const TextStyle(fontSize: 42),
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        item.traceCharacter == null
                            ? item.word
                            : item.traceCharacter!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: readerInk,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    ),
  );
}
