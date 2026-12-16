import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:package_info_plus_platform_interface/package_info_data.dart';
import 'package:package_info_plus_platform_interface/package_info_platform_interface.dart';
import 'package:version_comparator/src/models/entities/huawei/huawei_version_entity_model.dart';
import 'package:version_comparator/src/models/entities/ios_version_entity_model.dart';
import 'package:version_comparator/src/services/concretes/android/android_version_compare_manager.dart';
import 'package:version_comparator/src/services/concretes/huawei/huawei_version_compare_manager.dart';
import 'package:version_comparator/src/services/concretes/ios/ios_version_compare_manager.dart';
import 'package:version_comparator/src/utils/constants/constants.dart';
import 'package:version_comparator/src/utils/helpers/version_compare_service_factory.dart';
import 'package:version_comparator/version_comparator.dart';

const _bundle = 'com.example.app';
const _link = 'https://apps.apple.com/tr/app/example/id123';
const _apple =
    '{"resultCount":1,"results":[{"version":"2.0.33","trackName":"My App","trackViewUrl":"$_link"}]}';
const _huawei = '{"layoutData":[{"dataList":[{"versionName":"2.0.29"}]}]}';

class _Comparator extends BaseVersionComparator {
  @override
  final dialogService = VersionDialogManager();

  @override
  Future<DataResult<VersionResponseModel>> versionCompareWithHuawei({
    RemoteDataService? dataService,
    required String huaweiId,
    String? androidId,
    String? iosId,
  }) =>
      IosVersionCompareManager.httpService(bundleId: iosId!).getVersion();
}

class _Converter<T extends EntityModel<T>> extends VersionConvertService<T> {
  _Converter(this.callback);
  final DataResult<String> Function(T) callback;

  @override
  DataResult<String> convert(T entity) => callback(entity);
}

Future<DataResult<VersionResponseModel>> _lookup(
    VersionCompareService Function() create, String body) {
  return http.runWithClient(() => create().getVersion(customHeader: {}),
      () => MockClient((_) async => http.Response(body, 200)));
}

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
  setUp(() {
    _mockPackageInfo(
      appName: 'Example',
      packageName: _bundle,
      version: '1.0.0',
      buildNumber: '1',
    );
  });

  test('Custom local version applies only to the requested comparison',
      () async {
    final comparator = _Comparator();
    await http.runWithClient(() async {
      final custom = await comparator.versionCompare(
          iosId: _bundle, customLocalVersion: '3.0.0');
      final normal = await comparator.versionCompare(iosId: _bundle);
      expect(custom.data?.localVersion, '3.0.0');
      expect(custom.data?.isAppVersionOld, isFalse);
      expect(custom.data?.updateLink, _link);
      expect(normal.data?.localVersion, '1.0.0');
      expect(normal.data?.isAppVersionOld, isTrue);
    }, () => MockClient((_) async => http.Response(_apple, 200)));
  });

  for (final (platform, body) in [
    (AppPlatform.android, ',[[["2.0.33"]],'),
    (AppPlatform.ios, _apple),
    (AppPlatform.huawei, _huawei),
  ]) {
    test('$platform can use an override without installed version metadata',
        () async {
      _mockPackageInfo(
        appName: 'Example',
        packageName: _bundle,
        version: '',
        buildNumber: '1',
      );
      final result = await _lookup(
          () => VersionCompareServiceFactory(platform: platform)
              .getCompareService(
                  dataService: HttpRemoteDataManager(),
                  bundleId: platform == AppPlatform.huawei ? 'C123' : _bundle,
                  customLocalVersion: '3.0.0'),
          body);
      expect(result.data?.localVersion, '3.0.0');
      expect(result.data?.isAppVersionOld, isFalse);
    });
  }

  for (final (body, version) in [
    (',[[["2.0.33"]],', '2.0.33'),
    ('"141":[[["2.0.33"]],[[[36]]]]', '2.0.33'),
    (',[[["2.0.33a"]],', '2.0.33a'),
    ('"141": [[["2.1.0-rc.2+17"]],', '2.1.0-rc.2+17'),
    (',[[["1.2"]],"141":[[["2.0.33"]],', '2.0.33'),
  ]) {
    test('Play reads $body', () async {
      final result = await _lookup(
          () => AndroidVersionCompareManager.httpService(bundleId: _bundle),
          body);
      expect(result.data?.storeVersion, version);
      expect(result.data?.updateLink,
          'https://play.google.com/store/apps/details?id=$_bundle');
    });
  }

  for (final body in [
    '<html>not found</html>',
    ',[[["1,2"]],',
    ',[[["..."]],',
    ',[[["1.2.3+1+2"]],',
    ',[[["1.0.0-rc..2"]],',
  ]) {
    test('Play rejects $body', () {
      expect(
          AndroidVersionConvertManager()
              .convert(EmptyEntityModel.fromResponse(body))
              .isNotSuccess,
          isTrue);
    });
  }

  test('Apple refreshes the hourly lookup URL without changing the cache key',
      () async {
    final IosVersionCompareManager manager =
        IosVersionCompareManager.httpService(
            bundleId: _bundle, countryCode: 'TR');
    late Uri lookup;
    final DateTime before = DateTime.now().toUtc();
    final DataResult<VersionResponseModel> result = await http.runWithClient(
      () => manager.getVersion(),
      () => MockClient((request) async {
        lookup = request.url;
        return http.Response(_apple, 200);
      }),
    );
    final DateTime after = DateTime.now().toUtc();
    String hour(DateTime time) => time
        .toIso8601String()
        .substring(0, 13)
        .replaceAll('-', '')
        .replaceAll('T', '');
    expect(lookup.queryParameters['bundleId'], _bundle);
    expect(lookup.queryParameters['country'], 'tr');
    expect(lookup.queryParameters['_cb'], isIn([hour(before), hour(after)]));
    expect(manager.store.versionQuery, 'bundleId=$_bundle&country=tr');
    expect(result.data?.updateLink, _link);
  });

  test('Apple reads the version and link for the requested bundle', () async {
    final result = await _lookup(
        () => IosVersionCompareManager.httpService(bundleId: _bundle),
        '{"results":[{"bundleId":"other","version":"9","trackViewUrl":"https://example.org"},'
        '{"bundleId":"$_bundle","version":"2","trackViewUrl":"$_link"}]}');
    expect(result.data?.storeVersion, '2');
    expect(result.data?.updateLink, _link);
  });

  test('Apple converter receives intact JSON data once', () async {
    var calls = 0;
    final result = await _lookup(
        () => IosVersionCompareManager.httpService(
              bundleId: _bundle,
              versionConvertService:
                  _Converter<IosVersionEntityModel>((entity) {
                calls++;
                expect(entity.results!.first['trackName'], 'My App');
                expect(entity.responseBody, _apple);
                return DataResult.success(data: '3.0.0');
              }),
            ),
        _apple);
    expect(calls, 1);
    expect(result.data?.storeVersion, '3.0.0');
    expect(result.data?.updateLink, _link);
  });

  test('Huawei converter errors propagate without an update link', () async {
    final result = await _lookup(
        () => HuaweiVersionCompareManager.httpService(
              appId: 'C123',
              versionConvertService: _Converter<HuaweiVersionEntityModel>(
                  (_) => DataResult.error(message: 'conversion failed')),
            ),
        _huawei);
    expect(result.isNotSuccess, isTrue);
    expect(result.message, 'conversion failed');
    expect(result.data, isNull);
  });

  for (final (store, create, invalid) in [
    (
      'Apple',
      () => IosVersionCompareManager.httpService(bundleId: _bundle),
      [
        '{"results":[]}',
        '{"results":[null]}',
        '{"results":[{"version":"1.0"}]}',
        '{"results":[{"version":"1.0"},{"trackViewUrl":"$_link"}]}'
      ]
    ),
    (
      'Huawei',
      () => HuaweiVersionCompareManager.httpService(appId: 'C123'),
      ['{"layoutData":[]}', '{"layoutData":[{"dataList":[1]}]}']
    ),
  ]) {
    for (final body in ['{', '[]', 'null', ...invalid]) {
      test('$store returns an error for $body', () async {
        final result = await _lookup(create, body);
        expect(result.isNotSuccess, isTrue);
        expect(result.message, isNotEmpty);
        expect(result.data, isNull);
      });
    }
  }

  test('Huawei requests the interface code before app details', () async {
    final requests = <http.Request>[];
    final result = await http.runWithClient(
      () => HuaweiVersionCompareManager.httpService(appId: 'C123').getVersion(),
      () => MockClient((request) async {
        requests.add(request);
        return http.Response(requests.length == 1 ? '"sample"' : _huawei, 200);
      }),
    );
    expect(requests.first.url.path, '/webedge/getInterfaceCode');
    expect(requests.last.url.queryParameters['uri'], 'app|C123');
    expect(requests.last.headers['interface-code'], matches(r'^sample_\d+$'));
    expect(result.data?.storeVersion, '2.0.29');
    expect(result.data?.updateLink, 'https://appgallery.huawei.com/app/C123');
  });

  test('Empty Apple results report an app lookup failure', () async {
    final result = await _lookup(
        () => IosVersionCompareManager.httpService(bundleId: _bundle),
        '{"resultCount":0,"results":[]}');
    expect(result.message, kErrorMessage.appNotFound);
  });
}
