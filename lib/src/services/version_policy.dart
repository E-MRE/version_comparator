import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../models/entities/store/base_store_model.dart';
import '../models/version_response_model.dart';
import '../utils/helpers/regexp_helper.dart';
import '../utils/results/data_result.dart';
import 'abstracts/version_storage.dart';

/// Presentation decision for a successful comparison.
enum UpdateDecision {
  /// No recognizable newer release is available.
  current,

  /// A newer release is available and can be dismissed.
  optional,

  /// A newer release must be installed.
  required,

  /// The user skipped this release.
  skipped,

  /// The reminder deadline for this release has not elapsed.
  deferred,
}

/// Controls caching and update prompts independently of version comparison.
///
/// Use a distinct [scope] for each app, release channel and account.
/// Storage failures leave checks usable and can be observed via [onStorageError].
class VersionPolicy {
  /// Enables only the options supplied. Durations must be positive.
  VersionPolicy({
    required this.scope,
    this.minimumSupportedVersion,
    this.cacheDuration,
    this.remindLaterDuration,
    this.allowSkipVersion = false,
    this.remindLaterLabel = 'Remind me later',
    this.skipLabel = 'Skip this version',
    this.storage = const PreferencesVersionStorage(),
    this.onStorageError,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now {
    if (scope.trim().isEmpty) throw ArgumentError.value(scope, 'scope');
    final minimum = minimumSupportedVersion;
    if (minimum != null && !_valid(minimum)) {
      throw ArgumentError.value(minimum, 'minimumSupportedVersion');
    }
    for (final duration in [cacheDuration, remindLaterDuration]) {
      if (duration != null && duration <= Duration.zero) {
        throw ArgumentError.value(duration, 'duration', 'Must be positive');
      }
    }
  }

  /// Stable non-secret identifier shared across launches.
  final String scope;

  /// Oldest supported version. The store must offer at least this version.
  final String? minimumSupportedVersion;

  /// Maximum age of a successful lookup. Null disables caching.
  final Duration? cacheDuration;

  /// Time to suppress a release after tapping Later. Null hides the action.
  final Duration? remindLaterDuration;

  /// Whether a user may skip an optional release.
  final bool allowSkipVersion;

  /// Localized label for postponing an update.
  final String remindLaterLabel;

  /// Localized label for skipping the current store version.
  final String skipLabel;

  /// Backing store for this scope.
  final VersionStorage storage;

  /// Reports storage and decoding failures without blocking the user.
  final void Function(Object error)? onStorageError;
  final DateTime Function() _clock;

  String get _cacheKey => 'version_comparator.cache.$scope';
  String get _choiceKey => 'version_comparator.choice.$scope';
  int get _now => _clock().millisecondsSinceEpoch;
  bool _valid(String version) =>
      RegExpHelper.versionPatternRegExp.hasMatch(version.trim());

  /// Decides whether to prompt. Required updates override every saved choice.
  /// [manual] bypasses the saved choice without deleting it.
  Future<UpdateDecision> evaluate(VersionResponseModel data,
      {bool manual = false, bool isUpdateRequired = false}) async {
    if (!data.isAppVersionOld) return UpdateDecision.current;
    final minimum = minimumSupportedVersion;
    if (isUpdateRequired ||
        (minimum != null &&
            data.isCurrentVersionOld(
                currentVersion: data.localVersion, storeVersion: minimum) &&
            !data.isCurrentVersionOld(
                currentVersion: data.storeVersion, storeVersion: minimum))) {
      return UpdateDecision.required;
    }
    if (manual || (!allowSkipVersion && remindLaterDuration == null)) {
      return UpdateDecision.optional;
    }
    final choice = await _read(_choiceKey);
    final version = choice?['version'];
    if (version is String &&
        _valid(version) &&
        !data.isCurrentVersionOld(
            currentVersion: version, storeVersion: data.storeVersion) &&
        !data.isCurrentVersionOld(
            currentVersion: data.storeVersion, storeVersion: version)) {
      if (allowSkipVersion && choice?['skip'] == true) {
        return UpdateDecision.skipped;
      }
      final until = choice?['until'];
      if (remindLaterDuration != null && until is int && until > _now) {
        return UpdateDecision.deferred;
      }
    }
    return UpdateDecision.optional;
  }

  /// Hides this release until the next check after the reminder deadline.
  Future<void> remindLater(VersionResponseModel data) {
    final duration = remindLaterDuration;
    if (duration == null) throw StateError('Reminders are disabled');
    return _write(_choiceKey, {
      'version': data.storeVersion,
      'until': _now + duration.inMilliseconds
    });
  }

  /// Hides this release until a different version is offered.
  Future<void> skip(VersionResponseModel data) {
    if (!allowSkipVersion) throw StateError('Skipping is disabled');
    return _write(_choiceKey, {'version': data.storeVersion, 'skip': true});
  }

  /// Forgets the skip or reminder in this scope.
  Future<void> clearChoice() => storage.remove(_choiceKey);

  /// Removes the last cached store response without forgetting user choices.
  Future<void> clearCache() => storage.remove(_cacheKey);

  /// Reuses only the remote version and link for the same store request.
  ///
  /// [fetch] must supply a fresh comparison. [forceRefresh] bypasses reads
  /// and replaces the cache on success. Use only with public update links.
  Future<DataResult<VersionResponseModel>> check({
    required BaseStoreModel store,
    required String localVersion,
    required Future<DataResult<VersionResponseModel>> Function() fetch,
    bool forceRefresh = false,
    String source = 'custom',
  }) async {
    final ttl = cacheDuration;
    if (ttl == null) return fetch();
    final id = sha256
        .convert(utf8.encode(jsonEncode(
            [source, store.appId, store.storeUrl, store.versionQuery])))
        .toString();
    if (!forceRefresh) {
      final record = await _read(_cacheKey);
      final timestamp = record?['time'];
      final version = record?['version'];
      final link = record?['link'];
      if (record?['id'] == id &&
          timestamp is int &&
          version is String &&
          _valid(version) &&
          link is String &&
          link.trim().isNotEmpty) {
        final age = _now - timestamp;
        final data = VersionResponseModel(
            localVersion: localVersion,
            storeVersion: version,
            updateLink: link);
        final minimum = minimumSupportedVersion;
        if (age >= 0 &&
            age < ttl.inMilliseconds &&
            (minimum == null ||
                !data.isCurrentVersionOld(
                    currentVersion: version, storeVersion: minimum))) {
          return DataResult.success(data: data);
        }
      }
    }
    final result = await fetch();
    final data = result.data;
    if (result.isSuccess &&
        data != null &&
        _valid(data.storeVersion) &&
        data.updateLink.trim().isNotEmpty) {
      await _write(_cacheKey, {
        'id': id,
        'time': _now,
        'version': data.storeVersion,
        'link': data.updateLink
      });
    }
    return result;
  }

  Future<Map<String, dynamic>?> _read(String key) async {
    try {
      final raw = await storage.read(key);
      return raw == null ? null : jsonDecode(raw) as Map<String, dynamic>;
    } catch (error) {
      onStorageError?.call(error);
      return null;
    }
  }

  Future<void> _write(String key, Map<String, Object> record) async {
    try {
      await storage.write(key, jsonEncode(record));
    } catch (error) {
      onStorageError?.call(error);
    }
  }
}
