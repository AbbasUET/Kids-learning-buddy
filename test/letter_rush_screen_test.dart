import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:semester_projest_4/games/letter_rush/letter_rush_screen.dart';

Future<void> pumpGame(
  WidgetTester tester, {
  Size size = const Size(1200, 900),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    const MaterialApp(home: LetterRushScreen(voiceEnabled: false)),
  );
  await tester.pump();
}

Future<void> startGame(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('letter-rush-start')));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  testWidgets('start overlay leads to HUD with target A', (tester) async {
    await pumpGame(tester);

    expect(find.text('Letter Rush 3D'), findsOneWidget);
    expect(find.text('Start Game'), findsOneWidget);

    await startGame(tester);

    expect(find.text('Score: 0'), findsOneWidget);
    expect(find.text('Collect All Letters A to Z!'), findsOneWidget);
    expect(find.text('Find: A'), findsOneWidget);
    expect(find.text('A is for Apple'), findsOneWidget);
    expect(find.byIcon(Icons.favorite), findsNWidgets(3));
  });

  testWidgets('pause freezes the game and resume works', (tester) async {
    await pumpGame(tester);
    await startGame(tester);

    await tester.tap(find.byKey(const ValueKey('letter-rush-pause')));
    await tester.pump();
    expect(find.text('Paused'), findsOneWidget);
    expect(find.text('Resume'), findsOneWidget);

    // Time passing while paused must not change the score or end pause.
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Paused'), findsOneWidget);
    expect(find.text('Score: 0'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('letter-rush-resume')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Paused'), findsNothing);
    expect(find.text('Collect All Letters A to Z!'), findsOneWidget);
  });

  testWidgets('steering and boost buttons work without error', (tester) async {
    await pumpGame(tester);
    await startGame(tester);

    await tester.tap(find.byKey(const ValueKey('letter-rush-right')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(const ValueKey('letter-rush-left')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(const ValueKey('letter-rush-left')));
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.byKey(const ValueKey('letter-rush-boost')));
    await tester.pump(const Duration(milliseconds: 100));

    // Boost is on cooldown now, so its button is disabled.
    final boostButton = tester.widget<ElevatedButton>(
      find.byKey(const ValueKey('letter-rush-boost')),
    );
    expect(boostButton.onPressed, isNull);

    expect(tester.takeException(), isNull);
    expect(find.text('Score: 0'), findsOneWidget);
  });

  testWidgets('start button is reachable on a small landscape screen', (
    tester,
  ) async {
    await pumpGame(tester, size: const Size(800, 360));

    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.byKey(const ValueKey('letter-rush-start')));
    await tester.pump();
    await startGame(tester);

    expect(find.text('Find: A'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('start button is reachable on a phone portrait screen', (
    tester,
  ) async {
    await pumpGame(tester, size: const Size(390, 700));

    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.byKey(const ValueKey('letter-rush-start')));
    await tester.pump();
    await startGame(tester);

    expect(find.text('Find: A'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
