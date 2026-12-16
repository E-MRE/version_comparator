import '../utils/mixins/version_compare_mixin.dart';

/// A snapshot of a local version and an available store release.
final class VersionResponseModel with VersionCompareMixin {
  /// The current version of the app.
  final String localVersion;

  /// The most recent version of the app in the store.
  final String storeVersion;

  /// A link to the app store page where the app can be updated.
  final String updateLink;

  /// Whether [storeVersion] is newer than [localVersion].
  /// Returns false for unrecognized versions and ignores build metadata.
  bool get isAppVersionOld => isCurrentVersionOld(
      currentVersion: localVersion, storeVersion: storeVersion);

  /// Pairs a store release with the version used for this comparison.
  const VersionResponseModel({
    required this.localVersion,
    required this.storeVersion,
    required this.updateLink,
  });

  /// Returns the legacy map with values as keys. Duplicate values share a key.
  Map<String, dynamic> toJson() {
    return {
      localVersion.toString(): localVersion,
      storeVersion.toString(): storeVersion,
      updateLink.toString(): updateLink,
      isAppVersionOld.toString(): isAppVersionOld,
    };
  }
}
