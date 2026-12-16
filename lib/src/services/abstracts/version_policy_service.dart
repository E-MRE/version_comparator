import '../../models/entities/store/base_store_model.dart';
import '../../models/version_response_model.dart';
import '../../utils/enums/update_decision.dart';
import '../../utils/results/data_result.dart';

/// Controls remote lookups and the presentation of optional or required updates.
abstract class VersionPolicyService {
  /// Creates a version policy service.
  const VersionPolicyService();

  /// Maximum age of a saved lookup. Null disables caching.
  Duration? get cacheDuration;

  /// Time to hide a postponed update. Null disables reminders.
  Duration? get remindLaterDuration;

  /// Whether this policy offers a skip action.
  bool get allowSkipVersion;

  /// Localized label for postponing a release.
  String get remindLaterLabel;

  /// Localized label for skipping a release.
  String get skipLabel;

  /// Determines how a successful lookup should be presented.
  Future<UpdateDecision> evaluate(VersionResponseModel data,
      {bool manual = false, bool isUpdateRequired = false});

  /// Postpones the optional update in [data].
  Future<void> remindLater(VersionResponseModel data);

  /// Hides the optional release in [data].
  Future<void> skip(VersionResponseModel data);

  /// Forgets a previous reminder or skip.
  Future<void> clearChoice();

  /// Removes cached release information.
  Future<void> clearCache();

  /// Returns a cached or freshly fetched comparison for the selected store.
  Future<DataResult<VersionResponseModel>> check({
    required BaseStoreModel store,
    required String localVersion,
    required Future<DataResult<VersionResponseModel>> Function() fetch,
    bool forceRefresh = false,
    String source = 'custom',
  });
}
