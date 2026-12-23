/// Shared content shape for letter-building games across learning topics.
class WordGameItem {
  const WordGameItem({
    required this.prompt,
    required this.word,
    required this.pictureEmoji,
    required this.pronunciation,
    this.imageAsset,
  });

  final String prompt;
  final String word;
  final String pictureEmoji;
  final String pronunciation;
  final String? imageAsset;
}
