import '../../../utils/constants/endpoint_constants.dart';
import '../../../utils/helpers/store_country.dart';
import 'base_store_model.dart';

/// App Store endpoint and application identifier.
final class IosStoreModel extends BaseStoreModel {
  @override
  final String storeUrl;
  @override
  final String appId;
  @override
  final String versionQuery;

  /// Uses an explicit endpoint and pre-encoded query.
  const IosStoreModel.custom(
      {required this.storeUrl,
      required this.appId,
      required this.versionQuery});

  /// Builds the default App Store query. A two-letter country code selects the storefront.
  IosStoreModel(String bundleId, {String? countryCode})
      : appId = bundleId,
        versionQuery =
            'bundleId=$bundleId${StoreCountry(countryCode).appleQuery}',
        storeUrl = EndpointConstants.iosStoreUrl;
}
