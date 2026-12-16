import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:version_comparator/version_comparator.dart';

class _DelayedStorage extends MemoryVersionStorage {
  final Completer<String?> pending = Completer<String?>();

  @override
  Future<String?> read(String key) => pending.future;
}

void main() {
  testWidgets('A disposed view ignores a delayed saved decision',
      (tester) async {
    final _DelayedStorage storage = _DelayedStorage();
    final List<VersionComparatorState> states = <VersionComparatorState>[];
    await tester.pumpWidget(MaterialApp(
      home: CustomVersionComparatorView.alertDialog(
        policy: VersionPolicy(
            scope: 'app', storage: storage, allowSkipVersion: true),
        onStateChanged: states.add,
        onVersionCompareCallback: () async => DataResult.success(
            data: VersionResponseModel(
                localVersion: '1',
                storeVersion: '2',
                updateLink: 'https://example.org')),
        child: const Text('Home'),
      ),
    ));
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    storage.pending.complete(null);
    await tester.pump();
    expect(states, [isA<VersionComparatorLoadingState>()]);
    expect(tester.takeException(), isNull);
  });

  for (final action in ['Remind me later', 'Skip this version']) {
    testWidgets('$action suppresses optional prompts only', (tester) async {
      final storage = MemoryVersionStorage();
      Future<void> open({String? minimum, bool manual = false}) async {
        await tester.pumpWidget(MaterialApp(
            home: CustomVersionComparatorView.alertDialog(
          key: UniqueKey(),
          policy: VersionPolicy(
              scope: 'app',
              storage: storage,
              allowSkipVersion: true,
              remindLaterDuration: const Duration(days: 1),
              minimumSupportedVersion: minimum),
          manual: manual,
          onVersionCompareCallback: () async => DataResult.success(
              data: VersionResponseModel(
                  localVersion: '1',
                  storeVersion: '2',
                  updateLink: 'https://example.org')),
          child: const Text('Home'),
        )));
        await tester.pumpAndSettle();
      }

      await open();
      await tester.tap(find.text(action));
      await tester.pumpAndSettle();
      await open();
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Home'), findsOneWidget);
      await open(manual: true);
      expect(find.text(action), findsOneWidget);
      await tester.tapAt(const Offset(4, 4));
      await tester.pumpAndSettle();
      await open(minimum: '2');
      expect(find.text('Update Required'), findsOneWidget);
      expect(find.byType(TextButton), findsOneWidget);
    });
  }
}
