import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:version_comparator/version_comparator.dart';

String? _extractVersion(String body) => body;

void main() {
  const bundle = 'com.example.app';
  const link = 'https://example.org/update';

  test('Public immutable models, results and stateless services support const',
      () {
    const response = VersionResponseModel(
      localVersion: '1.0.0',
      storeVersion: '1.1.0',
      updateLink: link,
    );
    const ok = Result.success();
    const data = DataResult<VersionResponseModel>.success(data: response);
    const emptyEntity = EmptyEntityModel.empty();
    const customStore = CustomStoreModel(
      storeUrl: 'https://example.org/version',
      appId: bundle,
      versionQuery: 'id=$bundle',
    );
    const androidStore = AndroidStoreModel.custom(
      storeUrl: 'https://example.org/play',
      appId: bundle,
      versionQuery: 'id=$bundle',
    );
    const iosStore = IosStoreModel.custom(
      storeUrl: 'https://example.org/apple',
      appId: bundle,
      versionQuery: 'bundleId=$bundle',
    );
    const huaweiStore = HuaweiStoreModel('C123');
    const httpManager = HttpRemoteDataManager();
    const androidConverter = AndroidVersionConvertManager();
    const iosConverter = IosVersionConvertManager();
    const dialogManager = VersionDialogManager();
    const parameter = CustomVersionCompareParameterModel<EmptyEntityModel>(
      parseModel: emptyEntity,
      currentAppVersion: '1.0.0',
      versionConvertService: androidConverter,
      store: customStore,
    );
    const customManager = CustomVersionCompareManager.httpService(
      localVersion: '1.0.0',
      onConvertVersion: _extractVersion,
      store: customStore,
    );

    expect(ok.isSuccess, isTrue);
    expect(data.data?.isAppVersionOld, isTrue);
    expect(androidStore.appId, bundle);
    expect(iosStore.appId, bundle);
    expect(huaweiStore.appId, 'C123');
    expect(httpManager, isA<RemoteDataService>());
    expect(iosConverter, isA<VersionConvertService>());
    expect(dialogManager, isA<VersionDialogService>());
    expect(parameter.store, same(customStore));
    expect(customManager.store, same(customStore));
  });

  for (final (store, query) in [
    (AndroidStoreModel(bundle), 'id=$bundle'),
    (IosStoreModel(bundle), 'bundleId=$bundle'),
    (
      const HuaweiStoreModel('C123'),
      'method=internal.getTabDetail&uri=app%7CC123'
    ),
  ]) {
    test('customCompare uses the supplied callbacks for ${store.runtimeType}',
        () async {
      final headers =
          store is HuaweiStoreModel ? {'Interface-Code': 'sample_123'} : null;
      final result = await http.runWithClient(
        () => VersionComparator.instance.customCompare(
          localVersion: '1.2.3',
          store: store,
          customHeader: headers,
          customUpdateLink: (body) => jsonDecode(body)['link'],
          onConvertVersion: (body) => jsonDecode(body)['version'],
        ),
        () => MockClient((request) async {
          expect(request.url.query, query);
          if (headers != null) {
            expect(request.headers['interface-code'], 'sample_123');
          }
          return http.Response('{"version":"1.2.3","link":"$link"}', 200);
        }),
      );
      expect(result.isSuccess, isTrue, reason: result.message);
      expect(result.data?.storeVersion, '1.2.3');
      expect(result.data?.updateLink, link);
      expect(result.data?.isAppVersionOld, isFalse);
    });
  }
}
