import 'word_model.dart';

class LessonModel {
  const LessonModel({
    required this.id,
    required this.title,
    required this.description,
    required this.words,
  });

  final String id;
  final String title;
  final String description;
  final List<WordModel> words;
}
