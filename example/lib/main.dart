import 'package:flutter/material.dart';
import 'package:version_comparator/version_comparator.dart';

import 'models/custom_error_message.dart';
import 'models/custom_info_message.dart';
import 'models/my_store_model.dart';
import 'models/my_version_response_model.dart';
import 'services/my_version_convert_manager.dart';

void main() => runApp(const MyApp());

/// Demonstrates both local fixtures and a custom Apple lookup.
final class MyApp extends StatelessWidget {
  const MyApp({super.key, this.storage = const PreferencesVersionStorage()});

  final VersionStorage storage;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff006b62)),
        scaffoldBackgroundColor: const Color(0xfff5f8fa),
      ),
      home: MyHomePage(storage: storage),
    );
  }
}

/// Offers separate controls for the offline and online examples.
final class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.storage});

  final VersionStorage storage;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

final class _MyHomePageState extends State<MyHomePage> {
  static const _link = 'https://apps.apple.com/tr/app/focus/id1531322770';
  final _release = const VersionResponseModel(
    localVersion: '1.0.0',
    storeVersion: '1.0.1',
    updateLink: _link,
  );
  late final _policy = VersionPolicy(
    scope: 'demo.local',
    storage: widget.storage,
    minimumSupportedVersion: '1.0.0',
    remindLaterDuration: const Duration(days: 1),
    allowSkipVersion: true,
  );
  late final _live = VersionPolicy(
    scope: 'demo.focus.tr',
    storage: widget.storage,
    cacheDuration: const Duration(hours: 6),
  );
  int _checks = 0;
  bool _loading = false;
  String _status = '';

  @override
  void initState() {
    super.initState();
    VersionComparator.instance.setInfoMessages(const CustomInfoMessage());
    VersionComparator.instance.setErrorMessages(const CustomErrorMessage());
  }

  Future<void> _compare() async {
    setState(() => _loading = true);
    String? link;
    final result = await VersionComparator.instance.customCompare(
      localVersion: '2.0.45',
      policy: _live,
      store: const MyStoreModel(appId: 'com.mars.FocusId'),
      customUpdateLink: (_) => link ?? _link,
      onConvertVersion: (body) {
        final response = MyVersionResponseModel.fromResponse(body);
        link = response.updateLink;
        return const MyVersionConvertManager().convert(response).data;
      },
    );
    if (!mounted) return;
    final data = result.data;
    setState(() {
      _loading = false;
      _status = result.isSuccess && data != null
          ? 'Store version ${data.storeVersion}'
          : result.message;
    });
    if (data != null && result.isSuccess && data.isAppVersionOld) {
      await VersionComparator.instance.showSimpleVersionDialog(context, data);
    }
  }

  Future<void> _reset() async {
    await _policy.clearChoice();
    await _live.clearCache();
    if (mounted) setState(() => _status = 'Saved choices and cache cleared');
  }

  @override
  Widget build(BuildContext context) {
    final page = Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 410),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Version Comparator',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Card.filled(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text('Offline preview'),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Text(
                                _release.localVersion,
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineMedium,
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 16),
                                child: Icon(Icons.arrow_forward_rounded),
                              ),
                              Text(
                                _release.storeVersion,
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineMedium,
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          FilledButton(
                            onPressed: () => setState(() {
                              _status = '';
                              _checks++;
                            }),
                            child: const Text('Check with saved choices'),
                          ),
                          TextButton(
                            onPressed: () => VersionComparator.instance
                                .showSimpleVersionDialog(context, _release),
                            child: const Text('Show Alert Dialog'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  const Text('App Store · Türkiye'),
                  const SizedBox(height: 6),
                  const Text(
                    'Compare Focus 2.0.45 with the published release.',
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: _loading ? null : _compare,
                    child: Text(_loading ? 'Checking…' : 'Compare App Version'),
                  ),
                  TextButton(
                    onPressed: _loading ? null : _reset,
                    child: const Text('Reset choices and cache'),
                  ),
                  if (_status.isNotEmpty)
                    Text(_status, textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (_checks == 0) return page;
    return CustomVersionComparatorView.alertDialog(
      key: ValueKey(_checks),
      policy: _policy,
      onVersionCompareCallback: () async => DataResult.success(data: _release),
      onStateChanged: (state) {
        if (state is VersionComparatorSuppressedState) {
          setState(
            () => _status = state.decision == UpdateDecision.skipped
                ? 'You skipped this version.'
                : 'Reminder postponed for this version.',
          );
        }
      },
      child: page,
    );
  }
}
