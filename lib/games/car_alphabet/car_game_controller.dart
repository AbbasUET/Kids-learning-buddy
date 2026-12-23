import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../features/alphabet/data/alphabet_data.dart';

class CarGameController extends ChangeNotifier {
  int _index = 0;
  int _stars = 0;
  int _lives = 3;

  int get index => _index;
  int get stars => _stars;
  int get lives => _lives;
  String get targetLetter =>
      isComplete ? alphabetData.last.letter : alphabetData[_index].letter;
  bool get isComplete => _index >= alphabetData.length;
  bool get isGameOver => _lives <= 0;
  int get total => alphabetData.length;

  List<String> get choices {
    if (isComplete) return const [];
    final values = <String>{targetLetter};
    for (final offset in [1, 3, 6]) {
      values.add(alphabetData[(_index + offset) % alphabetData.length].letter);
    }
    final result = values.toList()..shuffle(Random(_index * 19 + 7));
    return result;
  }

  bool collect(String letter) {
    if (isComplete || isGameOver || letter != targetLetter) return false;
    _index++;
    _stars++;
    notifyListeners();
    return true;
  }

  void miss() {
    if (isComplete || isGameOver) return;
    _lives = (_lives - 1).clamp(0, 3).toInt();
    notifyListeners();
  }

  void restart() {
    _index = 0;
    _stars = 0;
    _lives = 3;
    notifyListeners();
  }
}
