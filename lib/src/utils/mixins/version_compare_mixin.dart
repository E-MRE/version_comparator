import '../constants/constants.dart';
import '../helpers/version_order.dart';

/// Orders numeric versions and their prerelease identifiers.
mixin VersionCompareMixin {
  /// Returns true only when both versions are recognized and the store is newer.
  ///
  /// Missing numeric components use [defaultValue]. Pre-release identifiers
  /// follow SemVer precedence. Build metadata does not affect the comparison.
  bool isCurrentVersionOld({
    required String currentVersion,
    required String storeVersion,
    int defaultValue = kZero,
  }) {
    final int? order = VersionOrder(defaultValue: defaultValue)
        .compare(currentVersion, storeVersion);
    return order != null && order < 0;
  }
}
