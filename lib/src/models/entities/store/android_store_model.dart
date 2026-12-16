import '../../../utils/constants/endpoint_constants.dart';
import '../../../utils/helpers/store_country.dart';
import 'base_store_model.dart';

/// Google Play endpoint and application identifier.
class AndroidStoreModel extends BaseStoreModel {
  @override
  final String storeUrl;
  @override
  final String appId;
  @override
  final String versionQuery;

  /// Uses an explicit endpoint and pre-encoded query.
  AndroidStoreModel.custom(
      {required this.storeUrl,
      required this.appId,
      required this.versionQuery});

  /// Builds the default Google Play query. A two-letter country code selects the storefront.
  AndroidStoreModel(String bundleId, {String? countryCode})
      : appId = bundleId,
        versionQuery =
            'id=$bundleId${countryParameter(countryCode, key: 'gl')}',
        storeUrl = EndpointConstants.androidStoreUrl;
}
