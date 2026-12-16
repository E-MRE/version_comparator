import '../../models/entities/store/base_store_model.dart';
import '../../models/version_response_model.dart';
import '../../utils/constants/constants.dart';
import '../../utils/enums/update_decision.dart';
import '../../utils/helpers/version_order.dart';
import '../../utils/results/data_result.dart';
import '../abstracts/version_policy_service.dart';
import '../abstracts/version_storage.dart';
import 'preferences_version_storage.dart';
import 'version_cache.dart';
import 'version_policy_records.dart';

/// Controls caching and update prompts independently of version comparison.
///
/// Use a distinct [scope] for each app, release channel and account.
/// Storage failures leave checks usable and can be observed via [onStorageError].
final class VersionPolicy extends VersionPolicyService {
  /// Enables only the options supplied. Durations must be positive.
  VersionPolicy({
    required this.scope,
    this.minimumSupportedVersion,
    this.cacheDuration,
    this.remindLaterDuration,
    this.allowSkipVersion = false,
    String? remindLaterLabel,
    String? skipLabel,
    this.storage = const PreferencesVersionStorage(),
    this.onStorageError,
    DateTime Function()? clock,
  })  : _clock = clock ?? DateTime.now,
        _remindLaterLabel = remindLaterLabel,
        _skipLabel = skipLabel {
    _validateOptions();
  }

  /// Stable non-secret identifier shared across launches.
  final String scope;

  /// Oldest supported version. The store must offer at least this version.
  final String? minimumSupportedVersion;

  @override
  final Duration? cacheDuration;

  @override
  final Duration? remindLaterDuration;

  @override
  final bool allowSkipVersion;

  final String? _remindLaterLabel;
  final String? _skipLabel;

  @override
  String get remindLaterLabel =>
      _remindLaterLabel ?? kPolicyInfoMessage.versionDialogRemindLaterAction;

  @override
  String get skipLabel =>
      _skipLabel ?? kPolicyInfoMessage.versionDialogSkipAction;

  /// Backing store for this scope.
  final VersionStorage storage;

  /// Reports storage and decoding failures without blocking the user.
  final void Function(Object error)? onStorageError;

  final DateTime Function() _clock;
  final VersionOrder _order = const VersionOrder();
  late final VersionPolicyRecords _records =
      VersionPolicyRecords(storage, onStorageError);
  late final VersionCache _cache = VersionCache(
    scope: scope,
    records: _records,
    clock: _clock,
    minimumSupportedVersion: minimumSupportedVersion,
  );

  String get _choiceKey => 'version_comparator.choice.$scope';

  void _validateOptions() {
    if (scope.trim().isEmpty) throw ArgumentError.value(scope, 'scope');
    if (minimumSupportedVersion case final String minimum) {
      if (!_order.isValid(minimum)) {
        throw ArgumentError.value(minimum, 'minimumSupportedVersion');
      }
    }
    for (final Duration? duration in [cacheDuration, remindLaterDuration]) {
      if (duration != null && duration <= Duration.zero) {
        throw ArgumentError.value(
            duration, 'duration', kPolicyErrorMessage.invalidPolicyDuration);
      }
    }
  }

  /// Required updates override saved choices. [manual] ignores the choice
  /// without removing it.
  @override
  Future<UpdateDecision> evaluate(VersionResponseModel data,
      {bool manual = false, bool isUpdateRequired = false}) async {
    if (!data.isAppVersionOld) return UpdateDecision.current;
    if (isUpdateRequired || _requiresUpdate(data)) {
      return UpdateDecision.required;
    }
    if (manual || (!allowSkipVersion && remindLaterDuration == null)) {
      return UpdateDecision.optional;
    }
    return _savedDecision(data.storeVersion, await _records.read(_choiceKey));
  }

  bool _requiresUpdate(VersionResponseModel data) {
    final String? minimum = minimumSupportedVersion;
    if (minimum == null) return false;
    return data.isCurrentVersionOld(
            currentVersion: data.localVersion, storeVersion: minimum) &&
        !data.isCurrentVersionOld(
            currentVersion: data.storeVersion, storeVersion: minimum);
  }

  UpdateDecision _savedDecision(String release, Map<String, dynamic>? choice) {
    final Object? version = choice?['version'];
    if (version is! String || _order.compare(version, release) != 0) {
      return UpdateDecision.optional;
    }
    if (allowSkipVersion && choice?['skip'] == true) {
      return UpdateDecision.skipped;
    }
    final Object? until = choice?['until'];
    if (remindLaterDuration != null &&
        until is int &&
        until > _clock().millisecondsSinceEpoch) {
      return UpdateDecision.deferred;
    }
    return UpdateDecision.optional;
  }

  /// Hides this release until the next check after the reminder deadline.
  @override
  Future<void> remindLater(VersionResponseModel data) {
    final Duration? duration = remindLaterDuration;
    if (duration == null) {
      throw StateError(kPolicyErrorMessage.remindersDisabled);
    }
    return _records.write(_choiceKey, {
      'version': data.storeVersion,
      'until': _clock().millisecondsSinceEpoch + duration.inMilliseconds
    });
  }

  /// Hides this release until a different version is offered.
  @override
  Future<void> skip(VersionResponseModel data) {
    if (!allowSkipVersion) {
      throw StateError(kPolicyErrorMessage.skippingDisabled);
    }
    return _records
        .write(_choiceKey, {'version': data.storeVersion, 'skip': true});
  }

  @override
  Future<void> clearChoice() => _records.remove(_choiceKey);

  @override
  Future<void> clearCache() => _cache.clear();

  /// Reuses remote data for the same store request. [forceRefresh] bypasses
  /// reads and replaces the cache on success. Use only with public update links.
  @override
  Future<DataResult<VersionResponseModel>> check({
    required BaseStoreModel store,
    required String localVersion,
    required Future<DataResult<VersionResponseModel>> Function() fetch,
    bool forceRefresh = false,
    String source = 'custom',
  }) async {
    final Duration? lifetime = cacheDuration;
    if (lifetime == null) return fetch();

    final String id = _cache.requestId(store, source);
    if (!forceRefresh) {
      final VersionResponseModel? cached =
          await _cache.lookup(id, localVersion, lifetime);
      if (cached != null) return DataResult.success(data: cached);
    }

    final DataResult<VersionResponseModel> result = await fetch();
    await _cache.saveIfValid(id, result);
    return result;
  }
}
