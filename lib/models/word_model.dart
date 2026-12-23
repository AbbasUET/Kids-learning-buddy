class WordModel {
  const WordModel({
    required this.word,
    required this.emoji,
    required this.phonics,
    required this.sentence,
    this.traceCharacter,
  });

  final String word;
  final String emoji;
  final String phonics;
  final String sentence;
  final String? traceCharacter;

  String get firstLetter =>
      traceCharacter ?? word.substring(0, 1).toUpperCase();
}
