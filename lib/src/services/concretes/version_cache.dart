import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../../models/entities/store/base_store_model.dart';
import '../../models/version_response_model.dart';
import '../../utils/helpers/version_order.dart';
import '../../utils/results/data_result.dart';
import 'version_policy_records.dart';

/// Stores the last valid remote release for a policy scope.
final class VersionCache {
  /// Uses the policy's clock for both expiration and write timestamps.
  const VersionCache({
    required String scope,
    required this.records,
    required this.clock,
    required String? minimumSupportedVersion,
  })  : _minimumSupportedVersion = minimumSupportedVersion,
        _key = 'version_comparator.cache.$scope';

  final String _key;
  final VersionPolicyRecords records;
  final DateTime Function() clock;
  final String? _minimumSupportedVersion;
  final VersionOrder _order = const VersionOrder();

  /// Distinguishes endpoints and storefronts without storing raw request keys.
  String requestId(BaseStoreModel store, String source) {
    final String request =
        jsonEncode([source, store.appId, store.storeUrl, store.versionQuery]);
    return sha256.convert(utf8.encode(request)).toString();
  }

  /// Rebuilds a comparison with the current local version for a valid hit.
  Future<VersionResponseModel?> lookup(
      String id, String localVersion, Duration lifetime) async {
    final Map<String, dynamic>? record = await records.read(_key);
    if (record
        case {
          'id': final String savedId,
          'time': final int timestamp,
          'version': final String version,
          'link': final String link,
        }) {
      if (savedId != id || !_isFresh(timestamp, lifetime)) return null;
      if (!_isValid(version, link) || _belowMinimum(version)) return null;
      return VersionResponseModel(
          localVersion: localVersion, storeVersion: version, updateLink: link);
    }
    return null;
  }

  bool _isFresh(int timestamp, Duration lifetime) {
    final int age = clock().millisecondsSinceEpoch - timestamp;
    return age >= 0 && age < lifetime.inMilliseconds;
  }

  bool _belowMinimum(String version) =>
      _minimumSupportedVersion != null &&
      (_order.compare(version, _minimumSupportedVersion) ?? 0) < 0;

  bool _isValid(String version, String link) =>
      _order.isValid(version) && link.trim().isNotEmpty;

  /// Saves only the remote version and update URL alongside lookup metadata.
  Future<void> saveIfValid(
      String id, DataResult<VersionResponseModel> result) async {
    final VersionResponseModel? data = result.data;
    if (result.isNotSuccess ||
        data == null ||
        !_isValid(data.storeVersion, data.updateLink)) {
      return;
    }
    await records.write(_key, {
      'id': id,
      'time': clock().millisecondsSinceEpoch,
      'version': data.storeVersion,
      'link': data.updateLink,
    });
  }

  /// Removes the saved lookup for this scope.
  Future<void> clear() => records.remove(_key);
}
