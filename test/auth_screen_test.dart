import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:semester_projest_4/main.dart';

void main() {
  testWidgets('invalid email is explained before login is attempted', (
    tester,
  ) async {
    var authenticateCalls = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: AuthScreen(
          onAuthenticate: (email, password, name, create) async {
            authenticateCalls++;
          },
          onGoogleSignIn: () async {},
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 700));

    await tester.enterText(find.byType(TextField).first, 'abbas@123gmai.');
    await tester.enterText(find.byType(TextField).at(1), 'secret1');
    await tester.ensureVisible(find.text('Login'));
    await tester.tap(find.text('Login'));
    await tester.pump();

    expect(authenticateCalls, 0);
    expect(
      find.textContaining('Please enter a valid email address'),
      findsOneWidget,
    );
  });

  testWidgets('disabled Google provider shows Firebase setup guidance', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AuthScreen(
          onAuthenticate: (email, password, name, create) async {},
          onGoogleSignIn: () async {
            throw FirebaseAuthException(code: 'operation-not-allowed');
          },
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 700));

    await tester.ensureVisible(find.text('Continue with Google'));
    await tester.tap(find.text('Continue with Google'));
    await tester.pump();

    expect(
      find.textContaining('Google sign-in is not enabled in Firebase yet'),
      findsOneWidget,
    );
  });
}
