import 'package:flutter/foundation.dart';

class ProgressController extends ChangeNotifier {
  int wordsRead = 0;
  int stars = 0;

  void markCorrect() {
    wordsRead++;
    stars += 1;
    notifyListeners();
  }
}
