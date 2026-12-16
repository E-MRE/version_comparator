import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:package_info_plus_platform_interface/package_info_data.dart';
import 'package:package_info_plus_platform_interface/package_info_platform_interface.dart';
import 'package:version_comparator/src/utils/constants/constants.dart';
import 'package:version_comparator/version_comparator.dart';

class _FakePackageInfoPlatform extends PackageInfoPlatform {
  _FakePackageInfoPlatform(this.data);
  final PackageInfoData data;

  @override
  Future<PackageInfoData> getAll({String? baseUrl}) async => data;
}

void _mockPackageInfo({
  required String appName,
  required String packageName,
  required String version,
  required String buildNumber,
}) {
  PackageInfo.setMockInitialValues(
    appName: appName,
    packageName: packageName,
    version: version,
    buildNumber: buildNumber,
    buildSignature: '',
  );
  PackageInfoPlatform.instance = _FakePackageInfoPlatform(
    PackageInfoData(
      appName: appName,
      packageName: packageName,
      version: version,
      buildNumber: buildNumber,
      buildSignature: '',
    ),
  );
}

void main() {
  final comparator = VersionComparator.instance;
  setUp(() {
    _mockPackageInfo(
      appName: '',
      packageName: '',
      version: '',
      buildNumber: '',
    );
  });

  test('Each store selects its own explicit ID without package metadata',
      () async {
    for (final entry in {
      AppPlatform.android: 'org.example.android',
      AppPlatform.ios: 'org.example.ios',
      AppPlatform.huawei: 'C123',
    }.entries) {
      final result = await comparator.getBundleByOptionalId(
        platform: entry.key,
        androidId: 'org.example.android',
        iosId: 'org.example.ios',
        huaweiId: 'C123',
      );
      expect(result.data, entry.value);
    }
  });

  test('Missing IDs use package metadata except on AppGallery', () async {
    final missing =
        await comparator.getBundleByOptionalId(platform: AppPlatform.android);
    expect(missing.isNotSuccess, isTrue);
    expect(missing.message, kErrorMessage.bundleIdAndCustomIdNotValid);

    _mockPackageInfo(
      appName: 'Demo',
      packageName: 'org.example.demo',
      version: '1.0.0',
      buildNumber: '1',
    );
    for (final platform in [AppPlatform.android, AppPlatform.ios]) {
      final result = await comparator.getBundleByOptionalId(platform: platform);
      expect(result.data, 'org.example.demo');
    }
    final huawei = await comparator.getBundleByOptionalId(
        platform: AppPlatform.huawei, huaweiId: '');
    expect(huawei.isNotSuccess, isTrue);
    expect(huawei.message, kErrorMessage.huaweiAppIdNullOrEmpty);
  });

  test(
      'Automatic comparison reports unsupported platforms before reading metadata',
      () async {
    final platform = await comparator.getPlatform();
    if (kIsWeb) {
      expect(platform, AppPlatform.web);
    } else {
      expect(platform,
          isIn([AppPlatform.macOs, AppPlatform.linux, AppPlatform.windows]));
    }

    for (final result in [
      await comparator.versionCompare(),
      await comparator.versionCompareWithHuawei(huaweiId: 'C123'),
    ]) {
      expect(result.isNotSuccess, isTrue);
      expect(result.message, kErrorMessage.platformNotSupportedForThis);
    }
  });

  test('Custom comparisons use the supplied endpoint without device metadata',
      () async {
    const url = 'https://example.org/releases';
    final result = await http.runWithClient(
      () => comparator.customCompare(
        localVersion: '1.0.25',
        store: CustomStoreModel(
            storeUrl: url, appId: 'demo', versionQuery: 'app=demo'),
        onConvertVersion: (body) => jsonDecode(body)['version'],
        customUpdateLink: (body) => jsonDecode(body)['url'],
      ),
      () => MockClient((request) async {
        expect(request.url.toString(), '$url?app=demo');
        return http.Response('{"version":"1.1.0","url":"$url/download"}', 200);
      }),
    );
    expect(result.isSuccess, isTrue, reason: result.message);
    expect(result.data?.isAppVersionOld, isTrue);
    expect(result.data?.updateLink, '$url/download');
  });

  test('Overlapping requests keep their own versions and links', () async {
    final first = Completer<http.Response>();
    final started = Completer<void>();
    Future<DataResult<VersionResponseModel>> compare(String id) =>
        comparator.customCompare(
          localVersion: '1.0.0',
          store: CustomStoreModel(
              storeUrl: 'https://example.org/$id', versionQuery: '', appId: id),
          onConvertVersion: (body) => body,
        );

    await http.runWithClient(() async {
      final pending = compare('one');
      await started.future;
      final second = await compare('two');
      first.complete(http.Response('2.0.0', 200));
      final original = await pending;
      expect(original.data?.storeVersion, '2.0.0');
      expect(original.data?.updateLink, 'https://example.org/one');
      expect(second.data?.storeVersion, '3.0.0');
      expect(second.data?.updateLink, 'https://example.org/two');
      expect(comparator.versionComparator?.store.appId, 'two');
    },
        () => MockClient((request) async {
              if (request.url.path == '/one') {
                started.complete();
                return first.future;
              }
              return http.Response('3.0.0', 200);
            }));
  });

  test('A different dialog service of the same type is honored', () {
    final original = VersionComparator.instance.dialogService;
    addTearDown(() {
      VersionComparator.getInstanceByDialogService(dialogService: original);
    });
    final replacement = VersionDialogManager();
    final configured = VersionComparator.getInstanceByDialogService(
        dialogService: replacement);
    expect(configured.dialogService, same(replacement));
    expect(VersionComparator.instance, same(configured));
  });
}
