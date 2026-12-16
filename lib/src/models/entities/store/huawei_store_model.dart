import '../../../utils/constants/endpoint_constants.dart';
import 'base_store_model.dart';

/// AppGallery endpoint and application identifier.
final class HuaweiStoreModel extends BaseStoreModel {
  @override
  final String storeUrl;
  @override
  final String appId;
  @override
  final String versionQuery;

  /// Uses an explicit endpoint and pre-encoded query.
  const HuaweiStoreModel.custom(
      {required this.storeUrl,
      required this.appId,
      required this.versionQuery});

  /// Builds the default AppGallery query.
  const HuaweiStoreModel(this.appId)
      : versionQuery = 'method=internal.getTabDetail&uri=app%7C$appId',
        storeUrl = EndpointConstants.huaweiVersionControlUrl;
}
