import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:version_comparator/src/utils/helpers/version_compare_service_factory.dart';
import 'package:version_comparator/version_comparator.dart';

void main() {
  late MemoryVersionStorage storage;
  late DateTime now;
  late VersionPolicy policy;
  const duration = Duration(hours: 6);
  final release = VersionResponseModel(
      localVersion: '1.0',
      storeVersion: '2.0',
      updateLink: 'https://example.org');

  setUp(() {
    storage = MemoryVersionStorage();
    now = DateTime.utc(2026);
    policy = VersionPolicy(
      scope: 'demo',
      storage: storage,
      clock: () => now,
      cacheDuration: duration,
      remindLaterDuration: duration,
      allowSkipVersion: true,
    );
  });

  test('Store queries normalize the country and preserve the default URL', () {
    String query(AppPlatform platform, [String? country]) =>
        VersionCompareServiceFactory(platform: platform)
            .getCompareService(
                dataService: HttpRemoteDataManager(),
                bundleId: 'demo',
                countryCode: country)
            .store
            .versionQuery;
    expect(query(AppPlatform.android), 'id=demo');
    expect(query(AppPlatform.android, 'tr'), 'id=demo&gl=TR');
    expect(query(AppPlatform.ios, ' TR '), 'bundleId=demo&country=tr');
    expect(query(AppPlatform.ios), 'bundleId=demo');
    expect(query(AppPlatform.huawei, 'TR'), query(AppPlatform.huawei));
    expect(() => query(AppPlatform.ios, 'TR&x=1'), throwsArgumentError);
  });

  test('Reminders expire at the boundary and never hide a new release',
      () async {
    await policy.remindLater(release);
    expect(await policy.evaluate(release), UpdateDecision.deferred);
    final next = VersionResponseModel(
        localVersion: '1', storeVersion: '2.1', updateLink: release.updateLink);
    expect(await policy.evaluate(next), UpdateDecision.optional);
    now = now.add(duration);
    expect(await policy.evaluate(release), UpdateDecision.optional);
  });

  test('Skip survives a new policy and yields to manual checks and minimums',
      () async {
    await policy.skip(release);
    VersionPolicy reload(String minimum, [String scope = 'demo']) =>
        VersionPolicy(
            scope: scope,
            storage: storage,
            minimumSupportedVersion: minimum,
            allowSkipVersion: true);
    expect(await reload('1').evaluate(release), UpdateDecision.skipped);
    expect(
        await reload('1', 'other').evaluate(release), UpdateDecision.optional);
    expect(
        await policy.evaluate(release, manual: true), UpdateDecision.optional);
    expect(await reload('1.1').evaluate(release), UpdateDecision.required);
    expect(await reload('3').evaluate(release), UpdateDecision.skipped);
    await policy.clearChoice();
    expect(await policy.evaluate(release), UpdateDecision.optional);
  });

  test('Invalid configurations are rejected', () {
    expect(() => VersionPolicy(scope: ''), throwsArgumentError);
    expect(() => VersionPolicy(scope: 'demo', minimumSupportedVersion: '???'),
        throwsArgumentError);
    expect(
        () => VersionPolicy(scope: 'demo', remindLaterDuration: Duration.zero),
        throwsArgumentError);
  });

  test('Only valid store data is cached and the local version is read again',
      () async {
    var calls = 0;
    var body = '2.0';
    Future<DataResult<VersionResponseModel>> check(
            {String local = '1',
            String query = 'country=tr',
            bool refresh = false}) =>
        VersionComparator.instance.customCompare(
            localVersion: local,
            store: CustomStoreModel(
                storeUrl: 'https://example.org',
                appId: 'demo',
                versionQuery: query),
            onConvertVersion: (body) => body,
            policy: policy,
            forceRefresh: refresh);
    await http.runWithClient(() async {
      expect((await check()).data!.isAppVersionOld, isTrue);
      expect((await check(local: '2')).data!.isAppVersionOld, isFalse);
      expect(calls, 1);
      now = now.add(duration);
      await check();
      expect(calls, 2);
      await check(query: 'country=us');
      expect(calls, 3);
      await check(refresh: true);
      expect(calls, 4);
      await policy.clearCache();
      body = '';
      expect((await check()).isNotSuccess, isTrue);
      body = 'unknown';
      await check();
      body = '3.0';
      expect((await check()).data!.storeVersion, '3.0');
      expect(calls, 7);
    },
        () => MockClient((_) async {
              calls++;
              return http.Response(body, 200);
            }));
  });

  test('Default adapter shares preferences between policy instances', () async {
    final original = SharedPreferencesAsyncPlatform.instance;
    addTearDown(() => SharedPreferencesAsyncPlatform.instance = original);
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    VersionPolicy create() =>
        VersionPolicy(scope: 'store', allowSkipVersion: true);
    await create().skip(release);
    expect(await create().evaluate(release), UpdateDecision.skipped);
    await create().clearChoice();
    expect(await create().evaluate(release), UpdateDecision.optional);
  });

  test('Malformed records fall back to a fresh check and visible prompt',
      () async {
    final errors = <Object>[];
    final broken = VersionPolicy(
        scope: 'broken',
        storage: storage,
        cacheDuration: duration,
        allowSkipVersion: true,
        onStorageError: errors.add);
    await storage.write('version_comparator.choice.broken', '{');
    await storage.write('version_comparator.cache.broken', '{');
    final result = await broken.check(
        store: AndroidStoreModel('app'),
        localVersion: '1',
        fetch: () async => DataResult.success(data: release));
    expect(await broken.evaluate(result.data!), UpdateDecision.optional);
    expect(errors, [isA<FormatException>(), isA<FormatException>()]);
  });

  test('Raising the minimum bypasses cached versions below it', () async {
    final store = IosStoreModel('app');
    await policy.check(
        store: store,
        localVersion: '1',
        fetch: () async => DataResult.success(data: release));
    final raised = VersionPolicy(
        scope: 'demo',
        storage: storage,
        clock: () => now,
        minimumSupportedVersion: '3',
        cacheDuration: duration);
    final result = await raised.check(
        store: store,
        localVersion: '1',
        fetch: () async => DataResult.success(
            data: VersionResponseModel(
                localVersion: '1',
                storeVersion: '3',
                updateLink: release.updateLink)));
    expect(await raised.evaluate(result.data!), UpdateDecision.required);
  });

  test('Build metadata does not undo a skip and current versions never prompt',
      () async {
    await policy.skip(release);
    VersionResponseModel build(String local) => VersionResponseModel(
        localVersion: local,
        storeVersion: '2.0.0+123',
        updateLink: release.updateLink);
    expect(await policy.evaluate(build('1')), UpdateDecision.skipped);
    expect(await policy.evaluate(build('1'), isUpdateRequired: true),
        UpdateDecision.required);
    expect(await policy.evaluate(build('2'), isUpdateRequired: true),
        UpdateDecision.current);
    expect(await policy.evaluate(build('bad')), UpdateDecision.current);
  });

  test('Custom headers bypass the shared cache', () async {
    var calls = 0;
    await http.runWithClient(() async {
      for (var i = 1; i <= 2; i++) {
        final result = await VersionComparator.instance.customCompare(
            store: CustomStoreModel(
                storeUrl: 'https://example.org',
                versionQuery: '',
                appId: 'demo'),
            localVersion: '1',
            policy: policy,
            customHeader: {'x-channel': 'beta'},
            onConvertVersion: (body) => body);
        expect(result.data!.storeVersion, '$i');
      }
    }, () => MockClient((_) async => http.Response('${++calls}', 200)));
  });

  test('A failed refresh preserves the cached release and the saved choice',
      () async {
    final VersionPolicyService service = policy;
    final BaseStoreModel store = AndroidStoreModel('demo');
    await service.skip(release);
    await service.check(
        store: store,
        localVersion: '1',
        fetch: () async => DataResult.success(data: release));
    final DataResult<VersionResponseModel> failed = await service.check(
        store: store,
        localVersion: '1',
        forceRefresh: true,
        fetch: () async => DataResult.error(message: 'offline'));
    expect(failed.isNotSuccess, isTrue);
    final DataResult<VersionResponseModel> cached = await service.check(
        store: store,
        localVersion: '1',
        fetch: () => fail('Expected a cache hit'));
    expect(cached.data?.storeVersion, release.storeVersion);
    await service.clearCache();
    expect(await service.evaluate(release), UpdateDecision.skipped);
  });

  test('Invalid saved versions cannot suppress a valid release', () async {
    await storage.write(
        'version_comparator.choice.demo', '{"version":"bad","skip":true}');
    expect(await policy.evaluate(release), UpdateDecision.optional);
  });

  test('A skip compares prerelease identifiers and ignores build metadata',
      () async {
    VersionResponseModel candidate(String version) => VersionResponseModel(
        localVersion: '1',
        storeVersion: version,
        updateLink: release.updateLink);
    await policy.skip(candidate('2.0-rc.02+1'));
    expect(
        await policy.evaluate(candidate('2-rc.2+9')), UpdateDecision.skipped);
    expect(
        await policy.evaluate(candidate('2.0-rc.10')), UpdateDecision.optional);
    expect(await policy.evaluate(candidate('2.0')), UpdateDecision.optional);
  });
}
