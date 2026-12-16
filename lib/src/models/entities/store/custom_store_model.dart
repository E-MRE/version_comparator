import 'base_store_model.dart';

/// A custom endpoint for public or private release metadata.
///
/// Supply an empty [versionQuery] when the endpoint needs no parameters.
final class CustomStoreModel extends BaseStoreModel {
  @override
  final String storeUrl;

  @override
  final String appId;

  @override
  final String versionQuery;

  /// Creates a lookup using a base URL and an encoded query without a leading ?.
  const CustomStoreModel({
    required this.storeUrl,
    required this.appId,
    required this.versionQuery,
  });
}
