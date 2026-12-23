import 'package:flutter/foundation.dart';

import '../data/alphabet_data.dart';
import '../models/alphabet_item.dart';
import '../models/word_game_item.dart';

class WordGameController<T extends WordGameItem> extends ChangeNotifier {
  WordGameController({required List<T> items, int initialIndex = 0})
    : _items = List.unmodifiable(items),
      _index = initialIndex.clamp(0, items.length - 1).toInt() {
    _makeChoices();
  }

  final List<T> _items;
  int _index;
  List<LetterChoice> _choices = const [];
  final Set<int> _usedChoiceIds = {};
  final List<int> _answerChoiceIds = [];
  int? _wrongChoiceId;
  int _wrongVersion = 0;

  T get item => _items[_index];
  List<T> get items => _items;
  List<LetterChoice> get choices => _choices;
  Set<int> get usedChoiceIds => Set.unmodifiable(_usedChoiceIds);
  List<String> get answerLetters => [
    for (final id in _answerChoiceIds)
      _choices.firstWhere((choice) => choice.id == id).letter,
  ];
  String get answer => answerLetters.join();
  bool get isComplete => _answerChoiceIds.length == item.word.length;
  int? get wrongChoiceId => _wrongChoiceId;
  int get wrongVersion => _wrongVersion;
  int get index => _index;

  bool choose(int choiceId) {
    final choice = _choices.firstWhere((entry) => entry.id == choiceId);
    if (_usedChoiceIds.contains(choiceId) || isComplete) return false;

    final expected = item.word[_answerChoiceIds.length];
    if (choice.letter == expected) {
      _usedChoiceIds.add(choiceId);
      _answerChoiceIds.add(choiceId);
      _wrongChoiceId = null;
      notifyListeners();
      return true;
    }

    _wrongChoiceId = choiceId;
    _wrongVersion++;
    notifyListeners();
    return false;
  }

  bool next() {
    if (!isComplete || _index == _items.length - 1) return false;
    _index++;
    _resetWord();
    notifyListeners();
    return true;
  }

  void selectIndex(int index) {
    if (index < 0 || index >= _items.length) return;
    _index = index;
    _resetWord();
    notifyListeners();
  }

  void _resetWord() {
    _usedChoiceIds.clear();
    _answerChoiceIds.clear();
    _wrongChoiceId = null;
    _wrongVersion = 0;
    _makeChoices();
  }

  void _makeChoices() => _choices = choicesFor(item);
}
