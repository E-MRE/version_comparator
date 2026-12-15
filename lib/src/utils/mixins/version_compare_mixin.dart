import '../constants/constants.dart';

mixin VersionCompareMixin {
  static final _versionPattern = RegExp(
    r'^(\d+(?:\.\d+)*)'
    r'(?:-([0-9A-Za-z-]+(?:\.[0-9A-Za-z-]+)*))?'
    r'(?:\+[0-9A-Za-z-]+(?:\.[0-9A-Za-z-]+)*)?$',
  );
  static final _numericIdentifier = RegExp(r'^\d+$');

  /// Returns true only when both versions are recognized and the store is newer.
  ///
  /// Missing numeric components use [defaultValue]. Pre-release identifiers
  /// follow SemVer precedence. Build metadata does not affect the comparison.
  bool isCurrentVersionOld({
    required String currentVersion,
    required String storeVersion,
    int defaultValue = kZero,
  }) {
    final current = _versionPattern.firstMatch(currentVersion.trim());
    final store = _versionPattern.firstMatch(storeVersion.trim());
    if (current == null || store == null) return false;

    final currentParts = current[1]!.split(kVersionSplitter);
    final storeParts = store[1]!.split(kVersionSplitter);
    final fallback = BigInt.from(defaultValue);

    for (var i = 0; i < currentParts.length || i < storeParts.length; i++) {
      final local =
          i < currentParts.length ? BigInt.parse(currentParts[i]) : fallback;
      final remote =
          i < storeParts.length ? BigInt.parse(storeParts[i]) : fallback;
      if (local != remote) return local < remote;
    }

    return _isPreReleaseOld(current[2], store[2]);
  }

  bool _isPreReleaseOld(String? current, String? store) {
    if (current == null) return false;
    if (store == null) return true;

    final currentParts = current.split(kVersionSplitter);
    final storeParts = store.split(kVersionSplitter);
    for (var i = 0; i < currentParts.length && i < storeParts.length; i++) {
      final local = currentParts[i];
      final remote = storeParts[i];
      if (local == remote) continue;

      final localNumeric = _numericIdentifier.hasMatch(local);
      final remoteNumeric = _numericIdentifier.hasMatch(remote);
      if (localNumeric != remoteNumeric) return localNumeric;

      final order = localNumeric
          ? BigInt.parse(local).compareTo(BigInt.parse(remote))
          : local.compareTo(remote);
      if (order != 0) return order < 0;
    }

    return currentParts.length < storeParts.length;
  }
}
