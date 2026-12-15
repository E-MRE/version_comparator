import '../../../version_comparator.dart';
import '../../utils/constants/constants.dart';
import '../../utils/mixins/package_info_mixin.dart';

/// Shared configuration and custom endpoint comparisons.
abstract class BaseVersionComparator
    with PlatformDeciderMixin, PackageInfoMixin, VersionDialogMixin {
  VersionCompareService? _versionComparator;

  /// Most recently selected service. An overlapping request may change this
  /// value. Use the result returned by each comparison to identify its data.
  VersionCompareService? get versionComparator => _versionComparator;

  /// Records the selected service for callers inspecting [versionComparator].
  void setVersionComparator(VersionCompareService service) {
    _versionComparator = service;
  }

  ///It sets custom info messages to the package. You can use for handle the package info messages.
  void setInfoMessages(ComparatorInfoMessage infoMessage) {
    AppConstants.setInfoMessage(infoMessage);
  }

  ///It sets custom error messages to the package. You can use for handle the package error messages.
  void setErrorMessages(ComparatorErrorMessage errorMessage) {
    AppConstants.setErrorMessage(errorMessage);
  }

  /// Checks the device's store with a required AppGallery identifier.
  Future<DataResult<VersionResponseModel>> versionCompareWithHuawei({
    RemoteDataService? dataService,
    required String huaweiId,
    String? androidId,
    String? iosId,
  });

  /// Checks the device's store using [customLocalVersion] when supplied.
  /// Subclasses implementing only [versionCompareWithHuawei] retain their
  /// existing lookup and apply the override to its successful result.
  Future<DataResult<VersionResponseModel>> versionCompare({
    RemoteDataService? dataService,
    String? androidId,
    String? iosId,
    String? huaweiId,
    String? customLocalVersion,
  }) async {
    final result = await versionCompareWithHuawei(
      dataService: dataService,
      androidId: androidId,
      iosId: iosId,
      huaweiId: huaweiId ?? kEmpty,
    );

    final version = result.data;
    if (customLocalVersion == null || result.isNotSuccess || version == null) {
      return result;
    }

    return DataResult.success(
      code: result.code,
      message: result.message,
      data: VersionResponseModel(
        localVersion: customLocalVersion,
        storeVersion: version.storeVersion,
        updateLink: version.updateLink,
      ),
    );
  }

  /// Custom compares the local version of the app with the remote version.
  ///
  /// [localVersion] The current version of the app.
  /// [dataService] An optional RemoteDataService instance used to fetch remote data.
  /// [store] A BaseStoreModel instance used to store the response data.
  /// [customUpdateLink] An optional function that can be used to customize the update link in the response.
  /// [onConvertVersion] A required function that is used to convert the response body into a version string.
  ///
  /// Returns a `DataResult<VersionResponseModel>` with the comparison result.
  Future<DataResult<VersionResponseModel>> customCompare({
    ///Local version info of app. Etc: '1.2.3'
    required String localVersion,

    ///Http (GET, POST) methods manager. You can set [dataService] with custom manager.
    RemoteDataService? dataService,

    ///Store info model for comparing app version
    required BaseStoreModel store,

    ///Customize update link using response body.
    String? Function(String responseBody)? customUpdateLink,

    ///Custom header for fetch data from API.
    Map<String, String>? customHeader,

    ///It's required for converting API request. It must be return version like '1.2.3'
    required String? Function(String responseBody) onConvertVersion,
  }) async {
    final service = CustomVersionCompareManager(
      store: store,
      localVersion: localVersion,
      customUpdateLink: customUpdateLink,
      onConvertVersion: onConvertVersion,
      dataService: dataService ?? HttpRemoteDataManager(),
    );
    setVersionComparator(service);
    return service.getVersion(customHeader: customHeader);
  }
}
