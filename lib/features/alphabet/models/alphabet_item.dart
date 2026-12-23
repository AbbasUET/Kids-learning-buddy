import 'word_game_item.dart';

class AlphabetItem extends WordGameItem {
  const AlphabetItem({
    required this.letter,
    required this.letterPronunciation,
    required String wordPronunciation,
    required String word,
    required String pictureEmoji,
    String? imageAsset,
  }) : super(
         prompt: letter,
         word: word,
         pictureEmoji: pictureEmoji,
         imageAsset: imageAsset,
         pronunciation: wordPronunciation,
       );

  final String letter;
  final String letterPronunciation;
  String get wordPronunciation => pronunciation;
}

class LetterChoice {
  const LetterChoice({required this.id, required this.letter});

  /// Unique per occurrence, so repeated letters such as both Ps in APPLE work.
  final int id;
  final String letter;
}
