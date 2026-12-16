import 'src/models/index.dart';
import 'src/services/index.dart';
import 'src/utils/constants/constants.dart';
import 'src/utils/helpers/version_compare_service_factory.dart';
import 'src/utils/mixins/bundle_id_controller_mixin.dart';
import 'src/utils/results/data_result.dart';

export 'src/models/index.dart';
export 'src/services/index.dart';
export 'src/utils/index.dart';
export 'src/widgets/index.dart';

/// Checks the device's store with [versionCompare] or a supplied endpoint
/// with [customCompare]. Neither method displays a dialog.
class VersionComparator extends BaseVersionComparator
    with BundleIdControllerMixin {
  static VersionComparator _instance = VersionComparator._init(
    dialogService: VersionDialogManager(),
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

  /// Checks Google Play, the App Store or AppGallery for the current device.
  /// Supply [huaweiId] for Huawei devices. Use [customCompare] on web and desktop.
  @override
  Future<DataResult<VersionResponseModel>> versionCompare({
    RemoteDataService? dataService,
    String? androidId,
    String? iosId,
    String? huaweiId,
    String? customLocalVersion,
  }) async {
    final platform = await getPlatform();
    final serviceFactory = VersionCompareServiceFactory(platform: platform);
    if (!serviceFactory.isSupported) {
      return DataResult.error(
          message: kErrorMessage.platformNotSupportedForThis);
    }

    final bundleResult = await getBundleByOptionalId(
      platform: platform,
      androidId: androidId,
      iosId: iosId,
      huaweiId: huaweiId,
    );
    if (bundleResult.isNotSuccess) {
      return DataResult.error(message: bundleResult.message);
    }

    final service = serviceFactory.getCompareService(
      dataService: dataService ?? HttpRemoteDataManager(),
      bundleId: bundleResult.data ?? kEmpty,
      customLocalVersion: customLocalVersion,
    );
    setVersionComparator(service);
    return service.getVersion();
  }
}
