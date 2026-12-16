/// Localizable comparison messages and action labels.
abstract class ComparatorInfoMessage {
  /// Creates a comparator info message set.
  const ComparatorInfoMessage();

  /// Message for a failed GET request.
  String get getDataError => 'Get Data Error';

  /// Message for a successful GET request.
  String get getDataSuccess => 'Get Data Success';

  /// Message for a failed submission.
  String get sendDataError => 'Send Data Error';

  /// Message for a successful submission.
  String get sendDataSuccess => 'Send Data Success';

  /// Fallback for an unexpected error.
  String get unExpectedError => 'Unexpected Error';

  /// Title for an optional update.
  String get versionDialogTitle => 'Update Available';

  /// Title for a required update.
  String get requiredVersionDialogTitle => 'Update Required';

  /// Label for dismissing an optional update.
  String get versionDialogCancelAction => 'Cancel';

  /// Label for opening the store.
  String get versionDialogUpdateAction => 'Update Now!';

  /// Describes the optional release and asks whether to update.
  String versionDialogContent(String oldVersion, String latestVersion) =>
      'App version ($oldVersion) out of date. New version is available ($latestVersion). Would you like to update?';

  /// Explains why an update is required.
  String requiredVersionDialogContent(
          String oldVersion, String latestVersion) =>
      'App version ($oldVersion) out of date. Please update app to latest version ($latestVersion).';

  /// Label displayed during a lookup.
  String get checkVersionLoadingMessage => 'App version checking...';

  /// Title for a failed lookup.
  String get checkVersionErrorDialogTitle => 'Error';

  /// Label for acknowledging a lookup error.
  String get checkVersionOkAction => 'OK';
}

/// Optional update actions for apps that customize [ComparatorInfoMessage].
mixin VersionPolicyInfoMessage on ComparatorInfoMessage {
  /// Label for postponing the current release.
  String get versionDialogRemindLaterAction => 'Remind me later';

  /// Label for skipping the current release.
  String get versionDialogSkipAction => 'Skip this version';
}
