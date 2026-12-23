import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:semester_projest_4/features/numbers/screens/number_drag_game_screen.dart';

Future<void> placeNumber(WidgetTester tester, int value) async {
  await tester.tap(find.byKey(ValueKey('drag-number-$value')));
  await tester.pump();
  await tester.tap(find.byKey(ValueKey('number-slot-$value')));
  await tester.pump();
}

void main() {
  testWidgets('child can place 1 to 5 and move to the next round', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: NumberDragGameScreen(voiceEnabled: false)),
    );

    expect(find.text('Put the numbers in order!'), findsOneWidget);
    expect(find.text('Round 1 of 20'), findsOneWidget);
    expect(find.text('1–5'), findsOneWidget);

    for (var value = 1; value <= 5; value++) {
      await placeNumber(tester, value);
    }

    expect(find.text('Great job! You finished 1 to 5!'), findsOneWidget);
    expect(find.text('Next numbers 6–10'), findsOneWidget);

    await tester.ensureVisible(find.text('Next numbers 6–10'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next numbers 6–10'));
    await tester.pump();

    expect(find.text('Round 2 of 20'), findsOneWidget);
    expect(find.text('6–10'), findsOneWidget);
  });

  testWidgets('last round finishes at 100 and reports completion', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    int? completedRounds;
    await tester.pumpWidget(
      MaterialApp(
        home: NumberDragGameScreen(
          voiceEnabled: false,
          initialRound: 19,
          onComplete: (rounds) => completedRounds = rounds,
        ),
      ),
    );

    expect(find.text('96–100'), findsOneWidget);

    for (var value = 96; value <= 100; value++) {
      await placeNumber(tester, value);
    }

    expect(find.text('Amazing! You reached 100!'), findsOneWidget);
    expect(find.text('Play again from 1'), findsOneWidget);
    expect(completedRounds, 1);
  });
}
