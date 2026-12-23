import '../models/lesson_model.dart';
import '../models/word_model.dart';

class WordController {
  WordController(this.lesson);

  final LessonModel lesson;
  int _index = 0;

  int get index => _index;
  WordModel get current => lesson.words[_index % lesson.words.length];

  void next() => _index = (_index + 1) % lesson.words.length;
}
