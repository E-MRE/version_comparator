import '../../models/parameters/get_data_service_parameter_model.dart';
import '../../utils/constants/constants.dart';
import '../../utils/constants/endpoint_constants.dart';
import '../../utils/extensions/string_extension.dart';
import '../../utils/mixins/http_header_key_value_mixin.dart';
import '../../utils/results/data_result.dart';
import 'version_compare_service.dart';

/// Prepares AppGallery requests using a timestamped interface code.
abstract class HuaweiVersionCompareService extends StoreVersionCompareService
    with HttpHeaderKeyValueMixin {
  /// Creates an AppGallery lookup with an optional version override.
  const HuaweiVersionCompareService({super.customLocalVersion});

  /// Retrieves the interface code used by AppGallery.
  Future<DataResult<String>> getInterfaceCode() async {
    final result = await dataService.getData(
      const GetDataServiceParameterModel(
          url: EndpointConstants.huaweiInterfaceCodeUrl),
    );

    return result;
  }

  /// Builds headers or falls back to the default headers if the lookup fails.
  Future<Map<String, String>> generateHeaderByInterfaceCode() async {
    final interfaceCodeResult = await getInterfaceCode();

    if (interfaceCodeResult.isNotSuccess ||
        (interfaceCodeResult.data?.isNullOrEmpty ?? true)) {
      return dataService.baseHeader;
    }

    return createInterfaceCodeHeader(interfaceCodeResult.data);
  }

  /// Appends the current Unix timestamp in milliseconds to the code.
  String getInterfaceCodeByTimestamp(String? code) {
    String interfaceCode = code?.replaceAll('"', kEmpty) ?? kEmpty;
    interfaceCode += '_${DateTime.now().millisecondsSinceEpoch}';
    return interfaceCode;
  }

  /// Returns the JSON and AppGallery headers for a lookup.
  Map<String, String> createInterfaceCodeHeader(String? interfaceCode) {
    return Map.fromEntries([
      getApplicationJsonContentTypeEntry(),
      getInterfaceCodeEntry(getInterfaceCodeByTimestamp(interfaceCode)),
    ]);
  }
}
