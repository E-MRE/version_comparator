import 'package:flutter/foundation.dart' show protected;

import '../../models/entities/entity_model.dart';
import '../../models/entities/store/base_store_model.dart';
import '../../models/parameters/get_data_service_parameter_model.dart';
import '../../models/version_response_model.dart';
import '../../utils/constants/constants.dart';
import '../../utils/mixins/launch_url_mixin.dart';
import '../../utils/mixins/package_info_mixin.dart';
import '../../utils/results/data_result.dart';
import 'remote_data_service.dart';
import 'version_convert_service.dart';

part 'store_version_compare_service.dart';

/// Looks up a release from a single store using the selected transport.
abstract class VersionCompareService with PackageInfoMixin, LaunchUrlMixin {
  /// Creates a version compare service.
  const VersionCompareService();

  /// Store identity and request parameters for this check.
  BaseStoreModel get store;

  /// Transport used for the remote lookup.
  RemoteDataService get dataService;

  /// Returns installed and store versions, or a lookup error.
  Future<DataResult<VersionResponseModel>> getVersion(
      {Map<String, String>? customHeader});
}

/// Compares versions obtained from a GET response using caller-supplied parsers.
abstract class VersionCompareByQueryService extends VersionCompareService {
  /// Uses the installed version unless a local override is provided.
  const VersionCompareByQueryService({String? customLocalVersion})
      : _customLocalVersion = customLocalVersion;

  final String? _customLocalVersion;

  Future<DataResult<String>> _localVersion() async {
    if (_customLocalVersion != null) {
      return DataResult.success(data: _customLocalVersion);
    }
    return getCurrentAppVersion();
  }

  /// Compares the installed app version using custom response callbacks.
  Future<DataResult<VersionResponseModel>> getVersionByQuery({
    required String? Function(String responseBody) onConvertVersion,
    String? Function(String responseBody)? customUpdateLink,
    Map<String, String>? customHeader,
  }) async {
    final appVersionResult = await _localVersion();
    if (appVersionResult.isNotSuccess) {
      return DataResult.error(message: appVersionResult.message);
    }

    return getStoreVersionByQuery(
      customHeader: customHeader,
      onConvertVersion: onConvertVersion,
      customUpdateLink: customUpdateLink,
      localVersion: appVersionResult.data ?? kEmpty,
    );
  }

  /// Compares a supplied local version using custom response callbacks.
  Future<DataResult<VersionResponseModel>> getStoreVersionByQuery({
    required String? Function(String responseBody) onConvertVersion,
    required String localVersion,
    String? Function(String responseBody)? customUpdateLink,
    Map<String, String>? customHeader,
  }) {
    return _query(
      localVersion: localVersion,
      customHeader: customHeader,
      convert: (body) => DataResult.success(data: onConvertVersion(body)),
      updateLink: customUpdateLink,
    );
  }

  Future<DataResult<VersionResponseModel>> _query({
    required String localVersion,
    required DataResult<String> Function(String body) convert,
    String? Function(String body)? updateLink,
    String? requestQuery,
    Map<String, String>? customHeader,
  }) async {
    final parameter = GetDataServiceParameterModel(
      url: store.storeUrl,
      query: requestQuery ?? store.versionQuery,
      header: customHeader,
    );
    final response = await dataService.getData(parameter);
    final body = response.data;
    if (response.isNotSuccess || body == null) {
      return DataResult.error(message: response.message, code: response.code);
    }

    final result = convert(body);
    if (result.isNotSuccess) {
      return DataResult.error(message: result.message, code: result.code);
    }

    final version = result.data;
    if (version == null || version.trim().isEmpty) {
      return DataResult.error(message: kErrorMessage.versionResponseNull);
    }

    final link = updateLink?.call(body) ?? parameter.getUrl();
    if (link.trim().isEmpty) {
      return DataResult.error(message: kErrorMessage.notLaunchUrl);
    }

    return DataResult.success(
      data: VersionResponseModel(
        localVersion: localVersion,
        storeVersion: version,
        updateLink: link,
      ),
    );
  }
}
