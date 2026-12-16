import 'dart:convert';

import '../abstracts/version_storage.dart';

/// Encodes policy records and isolates storage failures from version checks.
final class VersionPolicyRecords {
  /// Reports read and write failures through the policy callback.
  const VersionPolicyRecords(this._storage, this._onStorageError);

  final VersionStorage _storage;
  final void Function(Object error)? _onStorageError;

  /// Returns null when a record is missing or cannot be read.
  Future<Map<String, dynamic>?> read(String key) async {
    try {
      final String? raw = await _storage.read(key);
      return raw == null ? null : jsonDecode(raw) as Map<String, dynamic>;
    } catch (error) {
      _onStorageError?.call(error);
      return null;
    }
  }

  /// Saves a JSON record without turning a successful lookup into a failure.
  Future<void> write(String key, Map<String, Object> record) async {
    try {
      await _storage.write(key, jsonEncode(record));
    } catch (error) {
      _onStorageError?.call(error);
    }
  }

  /// Explicit resets propagate failures to the caller.
  Future<void> remove(String key) => _storage.remove(key);
}
