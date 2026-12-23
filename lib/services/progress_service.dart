import 'package:firebase_auth/firebase_auth.dart';

import 'database_service.dart';

class ProgressService {
  ProgressService._();
  static final ProgressService instance = ProgressService._();

  Future<void> recordCorrectAnswer(String category) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await DatabaseService.instance.recordCorrectAnswer(user.uid, category);
    }
  }

  Future<void> claimBonus() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) await DatabaseService.instance.claimBonus(user.uid);
  }

  Future<void> completeLesson(String category) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await DatabaseService.instance.completeLesson(user.uid, category);
    }
  }
}
