import 'package:example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:version_comparator/version_comparator.dart';

void main() {
  testWidgets('Shows the example versions and dismisses the update dialog', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Compare App Version'), findsOneWidget);

    await tester.tap(find.text('Show Alert Dialog'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Update from 1.0.0 to 1.0.1?'), findsOneWidget);
    expect(find.text('Update'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('Skip and reset work without contacting a store', (tester) async {
    await tester.pumpWidget(MyApp(storage: MemoryVersionStorage()));
    final check = find.text('Check with saved choices');
    await tester.tap(check);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip this version'));
    await tester.pumpAndSettle();
    await tester.tap(check);
    await tester.pumpAndSettle();
    expect(find.text('You skipped this version.'), findsOneWidget);
    await tester.tap(find.text('Reset choices and cache'));
    await tester.pumpAndSettle();
    await tester.tap(check);
    await tester.pumpAndSettle();
    expect(find.text('Remind me later'), findsOneWidget);
  });
}
