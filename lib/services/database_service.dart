import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show debugPrint;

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

  /// Makes sure a profile document exists, without blocking sign-in.
  ///
  /// Firebase Authentication can succeed while Firestore is temporarily
  /// unreachable (for example, `[cloud_firestore/unavailable] Failed to get
  /// document because the client is offline`). That must not strand the
  /// child on the login screen: the app enters with local defaults and the
  /// profile can sync on a later visit.
  Future<void> ensureProfile(User user) async {
    try {
      final ref = _user(user.uid);
      final snapshot = await ref.get().timeout(const Duration(seconds: 8));
      if (!snapshot.exists) {
        await createProfile(
          user,
          user.displayName ?? 'Little Explorer',
        ).timeout(const Duration(seconds: 8));
      }
    } catch (error) {
      debugPrint('Profile sync skipped for now: $error');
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

  /// Returns the saved profile, or null when Firestore cannot be reached.
  ///
  /// A null result means "use local defaults for this visit", not "login
  /// failed", so an offline Firestore never blocks entry to the app.
  Future<Map<String, dynamic>?> getProfile(String uid) async {
    try {
      final snapshot = await _user(uid)
          .get()
          .timeout(const Duration(seconds: 8));
      return snapshot.data();
    } catch (error) {
      debugPrint('Could not load profile, using local defaults: $error');
      return null;
    }
  }

  Future<void> claimBonus(String uid) => _user(uid).update({
    'stars': FieldValue.increment(5),
    'bonusClaimed': true,
    'updatedAt': FieldValue.serverTimestamp(),
  });
}
