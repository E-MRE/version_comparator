import 'package:version_comparator/src/services/concretes/android/android_version_compare_manager.dart';
import 'package:version_comparator/src/services/concretes/huawei/huawei_version_compare_manager.dart';
import 'package:version_comparator/src/services/concretes/ios/ios_version_compare_manager.dart';
import 'package:version_comparator/src/utils/constants/constants.dart';
import 'package:version_comparator/version_comparator.dart';

final class VersionCompareServiceFactory {
  final AppPlatform platform;

  const VersionCompareServiceFactory({required this.platform});

  bool get isSupported => switch (platform) {
        AppPlatform.android || AppPlatform.ios || AppPlatform.huawei => true,
        _ => false,
      };

  VersionCompareService getCompareService({
    required RemoteDataService dataService,
    required String bundleId,
    String? customLocalVersion,
    String? countryCode,
  }) {
    switch (platform) {
      case AppPlatform.android:
        return AndroidVersionCompareManager(
          versionConvertService: const AndroidVersionConvertManager(),
          customLocalVersion: customLocalVersion,
          dataService: dataService,
          countryCode: countryCode,
          bundleId: bundleId,
        );

      case AppPlatform.ios:
        return IosVersionCompareManager(
            customLocalVersion: customLocalVersion,
            dataService: dataService,
            countryCode: countryCode,
            bundleId: bundleId);

      case AppPlatform.huawei:
        return HuaweiVersionCompareManager(
            customLocalVersion: customLocalVersion,
            dataService: dataService,
            appId: bundleId);

      case AppPlatform.web:
      case AppPlatform.linux:
      case AppPlatform.macOs:
      case AppPlatform.windows:
      case AppPlatform.invalid:
        throw Exception(kErrorMessage.unHandledAppPlatformException);
    }
  }
}
