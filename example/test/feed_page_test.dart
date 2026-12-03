import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stagger_example/main.dart';

void main() {
  testWidgets('feed settles and replays from the app bar', (tester) async {
    await tester.pumpWidget(const StaggerExampleApp());
    await tester.pumpAndSettle();
    expect(find.text('Transfer to Ada'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.replay));
    await tester.pump(const Duration(milliseconds: 16));
    expect(find.text('Transfer to Kofi'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Salary'), findsOneWidget);
  });
}
