import '../../../version_comparator.dart';
import '../../utils/constants/constants.dart';
import '../../utils/mixins/package_info_mixin.dart';

/// Common entry points for device detection, store checks and dialogs.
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

  /// Replaces shared labels for dialogs, actions and progress indicators.
  void setInfoMessages(ComparatorInfoMessage infoMessage) {
    AppConstants.setInfoMessage(infoMessage);
  }

  /// Replaces shared store and comparison error messages.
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

  /// Compares [localVersion] with a release parsed from [store].
  ///
  /// [onConvertVersion] extracts a version from the response body. Return null
  /// if no version can be extracted. If [customUpdateLink] is omitted or returns
  /// null, the request URL becomes the update link.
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
      dataService: dataService ?? const HttpRemoteDataManager(),
    );
    setVersionComparator(service);
    return service.getVersion(customHeader: customHeader);
  }
}
