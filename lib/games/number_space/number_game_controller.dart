import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../features/numbers/data/numbers_data.dart';

class NumberGameController extends ChangeNotifier {
  int _index = 0;
  int _stars = 0;

  int get index => _index;
  int get stars => _stars;
  int get targetNumber =>
      isComplete ? numbersData.last.value : numbersData[_index].value;
  bool get isComplete => _index >= numbersData.length;
  int get total => numbersData.length;

  List<int> get targets {
    if (isComplete) return const [];
    final target = targetNumber;
    final values = <int>{target};
    for (final offset in [2, 5, 9]) {
      values.add((target - 1 + offset) % numbersData.length + 1);
    }
    final result = values.toList()..shuffle(Random(target * 31));
    return result;
  }

  bool hit(int value) {
    if (isComplete || value != targetNumber) return false;
    _index++;
    _stars++;
    notifyListeners();
    return true;
  }

  void restart() {
    _index = 0;
    _stars = 0;
    notifyListeners();
  }
}
