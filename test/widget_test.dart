import 'package:flutter_test/flutter_test.dart';

import 'package:semester_projest_4/main.dart';

void main() {
  testWidgets('Smart Kids app shows its splash screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SmartKidsApp());

    expect(find.text('Smart Kids'), findsOneWidget);
    expect(find.text('Learning Buddy'), findsOneWidget);
  });
}
