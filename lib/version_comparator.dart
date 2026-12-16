/// Store and custom release checks, optional update policies and Flutter views.
library;

import 'src/models/index.dart';
import 'src/services/index.dart';
import 'src/utils/constants/constants.dart';
import 'src/utils/enums/app_platform.dart';
import 'src/utils/helpers/version_compare_service_factory.dart';
import 'src/utils/mixins/bundle_id_controller_mixin.dart';
import 'src/utils/results/data_result.dart';

export 'src/models/index.dart';
export 'src/services/index.dart';
export 'src/utils/index.dart';
export 'src/widgets/index.dart';

/// Checks the device's store with [versionCompare] or a supplied endpoint
/// with [customCompare]. Neither method displays a dialog.
final class VersionComparator extends BaseVersionComparator
    with BundleIdControllerMixin {
  static VersionComparator _instance = VersionComparator._init(
    dialogService: const VersionDialogManager(),
  );

  /// The shared comparator, including the configured dialog service.
  static VersionComparator get instance => _instance;

  /// Configures the shared comparator. For a single view, pass its
  /// `versionDialogService` directly to the widget instead.
  static VersionComparator getInstanceByDialogService({
    VersionDialogService? dialogService,
  }) {
    if (dialogService != null &&
        !identical(_instance.dialogService, dialogService)) {
      _instance = VersionComparator._init(dialogService: dialogService);
    }
    return _instance;
  }

  VersionComparator._init({required this.dialogService});

  @override
  final VersionDialogService dialogService;

  /// Convenience form of [versionCompare] that requires an AppGallery ID.
  /// The device still determines the store.
  @override
  Future<DataResult<VersionResponseModel>> versionCompareWithHuawei({
    RemoteDataService? dataService,
    required String huaweiId,
    String? androidId,
    String? iosId,
  }) {
    return versionCompare(
      dataService: dataService,
      androidId: androidId,
      iosId: iosId,
      huaweiId: huaweiId,
    );
  }

  /// Checks a custom endpoint. Caching is opt-in and disabled for requests
  /// with custom headers. Use a distinct policy scope for each response format.
  @override
  Future<DataResult<VersionResponseModel>> customCompare({
    required String localVersion,
    required BaseStoreModel store,
    required String? Function(String responseBody) onConvertVersion,
    RemoteDataService? dataService,
    String? Function(String responseBody)? customUpdateLink,
    Map<String, String>? customHeader,
    VersionPolicy? policy,
    bool forceRefresh = false,
  }) {
    Future<DataResult<VersionResponseModel>> fetch() => super.customCompare(
        localVersion: localVersion,
        store: store,
        onConvertVersion: onConvertVersion,
        dataService: dataService,
        customUpdateLink: customUpdateLink,
        customHeader: customHeader);
    if (policy == null || customHeader != null) return fetch();
    return policy.check(
        store: store,
        localVersion: localVersion,
        fetch: fetch,
        forceRefresh: forceRefresh);
  }

  /// Checks Google Play, the App Store or AppGallery for the current device.
  /// [countryCode] selects the Play or Apple storefront using two letters.
  /// AppGallery keeps its default region. Pass [forceRefresh] to bypass the
  /// cache in [policy] and refresh it after a successful lookup.
  /// Supply [huaweiId] for Huawei devices. Use [customCompare] on web and desktop.
  @override
  Future<DataResult<VersionResponseModel>> versionCompare({
    RemoteDataService? dataService,
    String? androidId,
    String? iosId,
    String? huaweiId,
    String? customLocalVersion,
    String? countryCode,
    VersionPolicy? policy,
    bool forceRefresh = false,
  }) async {
    final AppPlatform platform = await getPlatform();
    final VersionCompareServiceFactory serviceFactory =
        VersionCompareServiceFactory(platform: platform);
    if (!serviceFactory.isSupported) {
      return DataResult.error(
          message: kErrorMessage.platformNotSupportedForThis);
    }

    final DataResult<String> bundleResult = await getBundleByOptionalId(
      platform: platform,
      androidId: androidId,
      iosId: iosId,
      huaweiId: huaweiId,
    );
    if (bundleResult.isNotSuccess) {
      return DataResult.error(message: bundleResult.message);
    }

    String? local = customLocalVersion;
    if (policy?.cacheDuration != null && local == null) {
      final DataResult<String> installed = await getCurrentAppVersion();
      if (installed.isNotSuccess || installed.data == null) {
        return DataResult.error(message: installed.message);
      }
      local = installed.data;
    }
    final VersionCompareService service = serviceFactory.getCompareService(
      dataService: dataService ?? const HttpRemoteDataManager(),
      bundleId: bundleResult.data ?? kEmpty,
      customLocalVersion: local,
      countryCode: countryCode,
    );
    setVersionComparator(service);
    if (policy == null || local == null) return service.getVersion();
    return policy.check(
        store: service.store,
        source: platform.name,
        localVersion: local,
        fetch: service.getVersion,
        forceRefresh: forceRefresh);
  }
}
