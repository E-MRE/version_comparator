import 'package:package_info_plus_platform_interface/package_info_platform_interface.dart';
import 'package:version_comparator/src/utils/constants/constants.dart';

import '../results/data_result.dart';

/// Reads metadata from the installed application on web and Wasm runtimes.
mixin PackageInfoMixin {
  /// Reads the installed version string without its build number.
  Future<DataResult<String>> getCurrentAppVersion() async {
    try {
      final info = await PackageInfoPlatform.instance.getAll();
      return info.version.isEmpty
          ? DataResult.error(message: kErrorMessage.appVersionFetchError)
          : DataResult.success(data: info.version);
    } catch (exception) {
      return DataResult.error(message: kErrorMessage.appVersionFetchError);
    }
  }

  /// Reads the package name or bundle identifier.
  Future<DataResult<String>> getBundleId() async {
    try {
      final info = await PackageInfoPlatform.instance.getAll();
      return info.packageName.isEmpty
          ? DataResult.error(message: kErrorMessage.appBundleIdFetchError)
          : DataResult.success(data: info.packageName);
    } catch (exception) {
      return DataResult.error(message: kErrorMessage.appBundleIdFetchError);
    }
  }
}
