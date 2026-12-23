import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart'
    show debugPrint, debugPrintStack, kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';

import '../firebase_options.dart';
import 'database_service.dart';

class AuthService {
  static const _googleServerClientId =
      '1021513228194-c9pr217pagk232ha0d33lppet7jmumsd.apps.googleusercontent.com';

  AuthService._();
  static final AuthService instance = AuthService._();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  Future<void>? _googleSignInInitialization;

  static bool get isConfigured {
    try {
      return DefaultFirebaseOptions.currentPlatform.apiKey != 'YOUR_API_KEY';
    } on UnsupportedError {
      return false;
    }
  }

  static Future<bool> initialize() async {
    if (!isConfigured) return false;
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
    return true;
  }

  User? get currentUser => _auth.currentUser;

  Future<UserCredential> signIn(String email, String password) async {
    final result = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await DatabaseService.instance.ensureProfile(result.user!);
    return result;
  }

  Future<UserCredential> signInWithGoogle() async {
    if (kIsWeb) {
      final result = await _auth.signInWithPopup(GoogleAuthProvider());
      if (result.user != null) {
        await DatabaseService.instance.ensureProfile(result.user!);
      }
      return result;
    }

    final googleSignIn = GoogleSignIn.instance;
    await (_googleSignInInitialization ??= googleSignIn.initialize(
      serverClientId: _googleServerClientId,
    ));

    late final GoogleSignInAccount googleUser;
    try {
      googleUser = await googleSignIn.authenticate();
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) {
        throw FirebaseAuthException(
          code: 'google-sign-in-cancelled',
          message: 'Google sign-in was cancelled.',
        );
      }
      rethrow;
    }
    final googleAuth = googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );
    final result = await _auth.signInWithCredential(credential);
    if (result.user != null) {
      await DatabaseService.instance.ensureProfile(result.user!);
    }
    return result;
  }

  Future<UserCredential> register(
    String email,
    String password,
    String name,
  ) async {
    try {
      final result = await _auth
          .createUserWithEmailAndPassword(
            email: email.trim(),
            password: password,
          )
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () => throw FirebaseAuthException(
              code: 'network-request-failed',
              message:
                  'Account creation timed out. Check your connection and try again.',
            ),
          );
      final user = result.user;
      if (user == null) {
        throw FirebaseAuthException(
          code: 'user-not-found',
          message: 'Firebase did not return the newly created account.',
        );
      }

      // The profile and display name are ancillary to account creation. Bound
      // their wait so a slow Firestore/Auth profile request cannot strand the
      // signup screen after Firebase has created the account.
      try {
        await Future.wait<void>([
          user.updateDisplayName(name.trim()),
          DatabaseService.instance.createProfile(user, name.trim()),
        ]).timeout(const Duration(seconds: 15));
      } catch (error, stackTrace) {
        debugPrint('Signup profile sync failed: $error');
        debugPrintStack(stackTrace: stackTrace);
      }

      return result;
    } on FirebaseAuthException catch (error) {
      debugPrint('Firebase signup error [${error.code}]: ${error.message}');
      rethrow;
    } catch (error, stackTrace) {
      debugPrint('Unexpected signup error: $error');
      debugPrintStack(stackTrace: stackTrace);
      rethrow;
    }
  }

  Future<void> signOut() => _auth.signOut();
}
