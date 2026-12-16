import '../../models/version_response_model.dart';
import '../../utils/enums/update_decision.dart';
import '../abstracts/version_comparator_state.dart';

/// The comparison has not started yet.
final class VersionComparatorInitialState extends VersionComparatorState {
  /// Represents a newly mounted view.
  const VersionComparatorInitialState();
}

/// A lookup or a saved prompt decision is pending.
final class VersionComparatorLoadingState extends VersionComparatorState {
  /// Indicates that the view is waiting for a result.
  const VersionComparatorLoadingState();
}

/// The lookup completed without finding a newer release.
final class VersionComparatorSuccessState extends VersionComparatorState {
  /// Carries the completed comparison.
  const VersionComparatorSuccessState(this.data);

  /// Versions returned by the check.
  final VersionResponseModel data;
}

/// A lookup failed or an update needs to be presented.
final class VersionComparatorErrorState extends VersionComparatorState {
  /// Distinguishes lookup failures from outdated versions.
  const VersionComparatorErrorState(
      {required this.message, this.data, required this.isOldVersionError});

  /// Display text for the failed check or available update.
  final String message;

  /// Whether the state describes an available update.
  final bool isOldVersionError;

  /// Release details when an update was found.
  final VersionResponseModel? data;
}

/// A newer release exists but the user has skipped or postponed it.
final class VersionComparatorSuppressedState extends VersionComparatorState {
  /// Records the release and the user choice that suppressed the prompt.
  const VersionComparatorSuppressedState(this.data, this.decision);

  /// The comparison that found an optional update.
  final VersionResponseModel data;

  /// Either [UpdateDecision.skipped] or [UpdateDecision.deferred].
  final UpdateDecision decision;
}
