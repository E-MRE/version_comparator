/// Stores small, non-sensitive version records. Keys are scoped by the policy.
abstract interface class VersionStorage {
  /// Reads a record, returning null when the key is absent.
  Future<String?> read(String key);

  /// Replaces the record at [key].
  Future<void> write(String key, String value);

  /// Deletes a record, including when it has already expired.
  Future<void> remove(String key);
}
