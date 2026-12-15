import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:version_comparator/version_comparator.dart';

void main() {
  const child = Text('App');
  final update = VersionResponseModel(
      localVersion: '1.0.0',
      storeVersion: '1.1.0',
      updateLink: 'https://example.org');

  testWidgets('A failed check calls the error callback once', (tester) async {
    final errors = <String>[];
    await tester.pumpWidget(MaterialApp(
        home: CustomVersionComparatorView.alertDialog(
      onVersionCompareCallback: () async =>
          DataResult.error(message: 'offline'),
      onCompareError: errors.add,
      child: child,
    )));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextButton));
    await tester.pumpAndSettle();
    expect(errors, ['offline']);
  });

  testWidgets('The error dialog respects barrier dismissal', (tester) async {
    await tester.pumpWidget(MaterialApp(
        home: CustomVersionComparatorView.alertDialog(
      onVersionCompareCallback: () async =>
          DataResult.error(message: 'offline'),
      isDismissibleWhenGetDataError: true,
      child: child,
    )));
    await tester.pumpAndSettle();
    expect(find.text('offline'), findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.text('offline'), findsNothing);
  });

  testWidgets('A page builder handles an update without a second dialog',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
        home: CustomVersionComparatorView(
      onVersionCompareCallback: () async => DataResult.success(data: update),
      outOfDateVersionPageBuilder: (_, message, data) =>
          Text(data.storeVersion),
      child: child,
    )));
    await tester.pumpAndSettle();
    expect(find.text('1.1.0'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('An update dialog uses the provided content builder',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
        home: CustomVersionComparatorView(
      onVersionCompareCallback: () async => DataResult.success(data: update),
      outOfDateVersionDialogContentBuilder: (_, message, data) =>
          Text('Get ${data.storeVersion}'),
      child: child,
    )));
    await tester.pumpAndSettle();
    expect(find.text('Get 1.1.0'), findsOneWidget);
  });

  testWidgets('Disposed views ignore late results', (tester) async {
    final pending = Completer<DataResult<VersionResponseModel>>();
    await tester.pumpWidget(MaterialApp(
        home: CustomVersionComparatorView(
      onVersionCompareCallback: () => pending.future,
      child: child,
    )));
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    pending.complete(DataResult.error(message: 'offline'));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('The loading overlay can fill the stack with the child',
      (tester) async {
    final pending = Completer<DataResult<VersionResponseModel>>();
    await tester.pumpWidget(MaterialApp(
      home: CustomVersionComparatorView.alertDialog(
        onVersionCompareCallback: () => pending.future,
        isChildExpandedInStack: true,
        child: child,
      ),
    ));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.text('App')),
        tester.getSize(find.byType(CheckVersionProgressDialog)));
    pending.complete(DataResult.success(
        data: VersionResponseModel(
      localVersion: '1.0.0',
      storeVersion: '1.0.0',
      updateLink: update.updateLink,
    )));
    await tester.pumpAndSettle();
    expect(find.byType(CheckVersionProgressDialog), findsNothing);
  });
}
