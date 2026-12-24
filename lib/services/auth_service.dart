import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart'
    show
        TargetPlatform,
        debugPrint,
        debugPrintStack,
        defaultTargetPlatform,
        kIsWeb;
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

  Future<void> _initializeGoogleSignIn() {
    return _googleSignInInitialization ??= GoogleSignIn.instance.initialize(
      // iOS/macOS need the iOS OAuth client ID from Firebase; Android uses
      // the Web client ID below as the ID-token audience (serverClientId).
      clientId: DefaultFirebaseOptions.currentPlatform.iosClientId,
      serverClientId: _googleServerClientId,
    );
  }

  Future<UserCredential> signInWithGoogle() async {
    if (kIsWeb) {
      // Always show Google's account chooser instead of silently reusing
      // whichever account the browser used last time.
      final provider = GoogleAuthProvider()
        ..setCustomParameters(const {'prompt': 'select_account'});
      final result = await _auth.signInWithPopup(provider);
      if (result.user != null) {
        await DatabaseService.instance.ensureProfile(result.user!);
      }
      return result;
    }

    // The google_sign_in plugin supports Android, iOS, macOS and Web.
    // On Windows/Linux there is no Google account picker to show, so say
    // that plainly instead of failing with a confusing plugin error.
    if (defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.linux) {
      throw FirebaseAuthException(
        code: 'google-sign-in-unsupported-platform',
        message:
            'Google sign-in is not available in the Windows/Linux app. '
            'Please use email login here, or Google sign-in on Android, '
            'iOS or Web.',
      );
    }

    final googleSignIn = GoogleSignIn.instance;
    await _initializeGoogleSignIn();
    if (!googleSignIn.supportsAuthenticate()) {
      throw FirebaseAuthException(
        code: 'google-sign-in-unsupported-platform',
        message:
            'Google sign-in is not available on this device. '
            'Please use email login instead.',
      );
    }

    // Clear any previous Google session first so Android/iOS show the
    // account picker and the family can choose a different account.
    try {
      await googleSignIn.signOut();
    } catch (_) {
      // No previous session to clear; the picker can still be shown.
    }

    late final GoogleSignInAccount googleUser;
    try {
      googleUser = await googleSignIn.authenticate();
    } on GoogleSignInException catch (error) {
      debugPrint('Google sign-in failed: $error');
      throw _googleSignInFailure(error);
    }
    final idToken = googleUser.authentication.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw FirebaseAuthException(
        code: 'google-sign-in-no-token',
        message:
            'Google did not return a sign-in token. Please try again, '
            'or use email login.',
      );
    }
    final credential = GoogleAuthProvider.credential(idToken: idToken);
    final result = await _auth.signInWithCredential(credential);
    if (result.user != null) {
      await DatabaseService.instance.ensureProfile(result.user!);
    }
    return result;
  }

  /// Turns plugin failures into messages a parent can act on.
  ///
  /// On Android, a missing SHA-1 fingerprint in Firebase (or a wrong Web
  /// client ID) is reported by Credential Manager as a cancellation with
  /// descriptions such as "[16] Account reauth failed" or "[28444]
  /// Developer console is not set up correctly". Treating those as "the
  /// user cancelled" hides the real setup problem, so they are reported
  /// as a configuration error instead.
  FirebaseAuthException _googleSignInFailure(GoogleSignInException error) {
    final description = (error.description ?? '').toLowerCase();
    final looksLikeSetupProblem =
        description.contains('reauth') ||
        description.contains('developer console') ||
        description.contains('28444') ||
        description.contains('not registered') ||
        description.contains('serverclientid') ||
        description.contains('client id');
    if (looksLikeSetupProblem ||
        error.code == GoogleSignInExceptionCode.clientConfigurationError ||
        error.code == GoogleSignInExceptionCode.providerConfigurationError) {
      return FirebaseAuthException(
        code: 'google-sign-in-not-configured',
        message:
            'Google sign-in is not set up for this app yet. In Firebase, '
            'enable the Google provider, add this Android app SHA-1 '
            'fingerprint, then download a fresh google-services.json. '
            'Email login still works. '
            'Google error: ${error.code.name}'
            '${error.description == null ? '' : ' - ${error.description}'}',
      );
    }
    return switch (error.code) {
      GoogleSignInExceptionCode.canceled => FirebaseAuthException(
        code: 'google-sign-in-cancelled',
        message: 'Google sign-in was cancelled.',
      ),
      GoogleSignInExceptionCode.interrupted ||
      GoogleSignInExceptionCode.uiUnavailable => FirebaseAuthException(
        code: 'google-sign-in-interrupted',
        message: 'Google sign-in was interrupted. Please try again.',
      ),
      _ => FirebaseAuthException(
        code: 'google-sign-in-failed',
        message:
            'Could not sign in with Google. Check your connection and '
            'try again, or use email login.',
      ),
    };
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
              message: 'Account creation timed out. Check your connection and try again.',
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

  Future<void> signOut() async {
    // Sign out of Google as well as Firebase, otherwise the next Google
    // sign-in silently reuses the same account with no picker.
    if (!kIsWeb &&
        defaultTargetPlatform != TargetPlatform.windows &&
        defaultTargetPlatform != TargetPlatform.linux) {
      try {
        await _initializeGoogleSignIn();
        await GoogleSignIn.instance.signOut();
      } catch (error) {
        debugPrint('Google sign-out skipped: $error');
      }
    }
    await _auth.signOut();
  }
}
