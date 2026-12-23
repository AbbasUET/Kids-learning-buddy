import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _user(String uid) =>
      _db.collection('users').doc(uid);

  Future<void> createProfile(User user, String name) => _user(user.uid).set({
    'displayName': name,
    'email': user.email,
    'stars': 20,
    'xp': 0,
    'correctAnswers': 0,
    'lessonsCompleted': 0,
    'bonusClaimed': false,
    'createdAt': FieldValue.serverTimestamp(),
    'updatedAt': FieldValue.serverTimestamp(),
  });

  Future<void> ensureProfile(User user) async {
    final ref = _user(user.uid);
    if (!(await ref.get()).exists) {
      await createProfile(user, user.displayName ?? 'Little Explorer');
    }
  }

  Stream<Map<String, dynamic>?> watchProfile(String uid) =>
      _user(uid).snapshots().map((snapshot) => snapshot.data());

  Future<void> updateDisplayName(String uid, String name) => _user(uid).set({
    'displayName': name.trim(),
    'updatedAt': FieldValue.serverTimestamp(),
  }, SetOptions(merge: true));

  Future<void> recordCorrectAnswer(String uid, String category) async {
    await _user(uid).update({
      'stars': FieldValue.increment(10),
      'xp': FieldValue.increment(10),
      'correctAnswers': FieldValue.increment(1),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await _user(uid).collection('activity').add({
      'category': category,
      'type': 'correct_answer',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> completeLesson(String uid, String category) async {
    await _user(uid).update({
      'lessonsCompleted': FieldValue.increment(1),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await _user(uid).collection('activity').add({
      'category': category,
      'type': 'lesson_complete',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<Map<String, dynamic>?> getProfile(String uid) async =>
      (await _user(uid).get()).data();

  Future<void> claimBonus(String uid) => _user(uid).update({
    'stars': FieldValue.increment(5),
    'bonusClaimed': true,
    'updatedAt': FieldValue.serverTimestamp(),
  });
}
