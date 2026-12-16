/// Identifies the app and endpoint used by a version check.
abstract class BaseStoreModel {
  /// Endpoint without its query string.
  String get storeUrl;

  /// Bundle identifier or store-specific application ID.
  String get appId;

  /// Encoded query string without a leading question mark.
  String get versionQuery;
}
