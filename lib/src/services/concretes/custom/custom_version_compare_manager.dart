import '../../../models/entities/store/base_store_model.dart';
import '../../../models/version_response_model.dart';
import '../../../utils/results/data_result.dart';
import '../../abstracts/remote_data_service.dart';
import '../../abstracts/version_compare_service.dart';
import '../http_remote_data_manager.dart';

/// Checks a custom endpoint using the supplied version and link parsers.
class CustomVersionCompareManager extends VersionCompareByQueryService {
  /// Checks a custom store using the provided transport.
  const CustomVersionCompareManager({
    required this.dataService,
    required this.localVersion,
    required this.onConvertVersion,
    required this.store,
    this.customUpdateLink,
  });

  /// Checks a custom store using the default HTTP transport.
  const CustomVersionCompareManager.httpService({
    required this.localVersion,
    required this.onConvertVersion,
    required this.store,
    this.customUpdateLink,
  }) : dataService = const HttpRemoteDataManager();

  @override
  final BaseStoreModel store;

  @override
  final RemoteDataService dataService;

  /// Version to compare against the remote release.
  final String localVersion;

  /// Extracts the store version from a successful response.
  final String? Function(String responseBody) onConvertVersion;

  /// Extracts a public update URL when the lookup URL is unsuitable.
  final String? Function(String responseBody)? customUpdateLink;

  @override
  Future<DataResult<VersionResponseModel>> getVersion(
      {Map<String, String>? customHeader}) async {
    return getStoreVersionByQuery(
      localVersion: localVersion,
      customHeader: customHeader,
      onConvertVersion: onConvertVersion,
      customUpdateLink: customUpdateLink,
    );
  }
}
