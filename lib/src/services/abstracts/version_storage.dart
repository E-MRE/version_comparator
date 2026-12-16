import 'package:shared_preferences/shared_preferences.dart';

/// Stores small, non-sensitive version records. Keys are scoped by the policy.
abstract interface class VersionStorage {
  /// Reads a record, returning null when the key is absent.
  Future<String?> read(String key);

  /// Replaces the record at [key].
  Future<void> write(String key, String value);

  /// Deletes a record, including when it has already expired.
  Future<void> remove(String key);
}

/// Persists choices and store metadata across application launches.
class PreferencesVersionStorage implements VersionStorage {
  /// Creates a lazy adapter. No plugin calls are made until the first operation.
  const PreferencesVersionStorage();

  @override
  Future<String?> read(String key) => SharedPreferencesAsync().getString(key);

  @override
  Future<void> write(String key, String value) =>
      SharedPreferencesAsync().setString(key, value);

  @override
  Future<void> remove(String key) => SharedPreferencesAsync().remove(key);
}

/// Keeps records for the lifetime of this instance. Useful for tests or sessions.
class MemoryVersionStorage implements VersionStorage {
  final _values = <String, String>{};

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async {
    _values[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    _values.remove(key);
  }
}
