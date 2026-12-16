/// Localizable errors for metadata, store requests and update links.
abstract class ComparatorErrorMessage {
  /// Creates a comparator error message set.
  const ComparatorErrorMessage();

  /// 'App isn\'t found in the store. Please check your bundle and try again.'
  String get appNotFound =>
      'App isn\'t found in the store. Please check your bundle and try again.';

  /// 'Downloaded app version can\'t fetch.'
  String get appVersionFetchError => 'Downloaded app version can\'t fetch.';

  /// 'Downloaded app bundle id can\'t fetch.'
  String get appBundleIdFetchError => 'Downloaded app bundle id can\'t fetch.';

  /// 'Version information is not found in the response'
  String get versionNotMatch =>
      'Version information is not found in the response';

  /// 'Url can\'t launch'
  String get notLaunchUrl => 'Url can\'t launch';

  /// 'Version comparator service is not set. You must set it!'
  String get versionComparatorNotSet =>
      'Version comparator service is not set. You must set it!';

  /// 'Others platforms are not supported'
  String get otherPlatformsNotSupported => 'Others platforms are not supported';

  /// 'You must add Huawei Store App Id for compare versions'
  String get huaweiAppIdNullOrEmpty =>
      'You must add Huawei Store App Id for compare versions';

  /// 'App bundle Id and custom app Id are not valid. Version compare is not possible'
  String get bundleIdAndCustomIdNotValid =>
      'App bundle Id and custom app Id are not valid. Version compare is not possible';

  /// 'This app platform is not handled'
  String get unHandledAppPlatformException =>
      'This app platform is not handled';

  ///If data is null than this message displays.
  String get versionResponseNull => 'Data is null. App version can\'t compare';

  /// Returns an error message indicating that the current platform is not supported
  /// for automatic version comparison.
  String get platformNotSupportedForThis =>
      'Current platform is not supported to the automatic version compare. Please use custom comparator in this platform';
}

/// Configuration and action errors for apps that customize [ComparatorErrorMessage].
mixin VersionPolicyErrorMessage on ComparatorErrorMessage {
  /// A configured cache or reminder duration must be positive.
  String get invalidPolicyDuration => 'Must be positive';

  /// The country code must contain two ASCII letters.
  String get invalidStoreCountry => 'Expected two letters';

  /// A reminder was requested without configuring a duration.
  String get remindersDisabled => 'Reminders are disabled';

  /// A skip was requested while skipping is disabled.
  String get skippingDisabled => 'Skipping is disabled';
}
