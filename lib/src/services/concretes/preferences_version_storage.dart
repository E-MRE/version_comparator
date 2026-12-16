import 'package:shared_preferences/shared_preferences.dart';

import '../abstracts/version_storage.dart';

/// Persists choices and store metadata across application launches.
final class PreferencesVersionStorage implements VersionStorage {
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
