import '../../version_comparator.dart';
import '../utils/constants/constants.dart';

/// Selects the device store when mounted. Manual checks bypass cache and prompt suppression.
final class AppVersionComparatorView<TResult>
    extends CustomVersionComparatorView<TResult> {
  /// Checks for updates and uses page builders before falling back to dialogs.
  AppVersionComparatorView({
    super.key,
    super.policy,
    super.manual,
    String? countryCode,
    required super.child,
    super.onStateChanged,
    String? androidId,
    String? iosId,
    String? huaweiId,
    String? customLocalVersion,
    RemoteDataService? dataService,
    super.onOutOfDateVersionError,
    super.versionDialogService,
    super.errorPageBuilder,
    super.outOfDateVersionPageBuilder,
    super.onAfterPopDialog,
    super.popVersionDialogResult,
    super.onCompareSuccess,
    super.onCompareError,
    super.invalidVersionDialogContentBuilder,
    super.outOfDateVersionDialogContentBuilder,
    super.loadingType = CheckVersionLoadingType.widget,
    super.loadingWidgetSize = kLoadingWidgetSize,
    super.isLoadingTextVisible = true,
    super.isChildExpandedInStack = false,
    super.isDismissibleWhenGetDataError = false,
    super.isUpdateRequired = false,
    super.isCancelActionVisible = true,
    super.spaceAroundChild = kMediumSpace,
    super.loadingWidget,
    super.loadingText,
  }) : super(
          onVersionCompareCallback: () =>
              VersionComparator.instance.versionCompare(
            policy: policy,
            forceRefresh: manual,
            countryCode: countryCode,
            androidId: androidId,
            iosId: iosId,
            huaweiId: huaweiId,
            customLocalVersion: customLocalVersion,
            dataService: dataService,
          ),
        );

  /// Keeps the child visible while checking and uses dialogs for errors and updates.
  AppVersionComparatorView.alertDialog({
    super.key,
    super.policy,
    super.manual,
    String? countryCode,
    required super.child,
    super.versionDialogService,
    super.onStateChanged,
    String? androidId,
    String? iosId,
    String? huaweiId,
    String? customLocalVersion,
    RemoteDataService? dataService,
    super.onOutOfDateVersionError,
    super.onAfterPopDialog,
    super.popVersionDialogResult,
    super.onCompareSuccess,
    super.onCompareError,
    super.invalidVersionDialogContentBuilder,
    super.outOfDateVersionDialogContentBuilder,
    super.loadingWidgetSize = kLoadingWidgetSize,
    super.isLoadingTextVisible = true,
    super.isChildExpandedInStack = false,
    super.isDismissibleWhenGetDataError = false,
    super.isUpdateRequired = false,
    super.isCancelActionVisible = true,
    super.spaceAroundChild = kMediumSpace,
    super.loadingWidget,
    super.loadingText,
  }) : super.alertDialog(
          onVersionCompareCallback: () =>
              VersionComparator.instance.versionCompare(
            policy: policy,
            forceRefresh: manual,
            countryCode: countryCode,
            androidId: androidId,
            iosId: iosId,
            huaweiId: huaweiId,
            customLocalVersion: customLocalVersion,
            dataService: dataService,
          ),
        );

  /// Replaces the child with a custom page for errors and updates.
  AppVersionComparatorView.widget({
    super.key,
    super.policy,
    super.manual,
    String? countryCode,
    required super.errorPageBuilder,
    required super.outOfDateVersionPageBuilder,
    required super.child,
    super.onStateChanged,
    String? androidId,
    String? iosId,
    String? huaweiId,
    String? customLocalVersion,
    RemoteDataService? dataService,
    super.onOutOfDateVersionError,
    super.onCompareSuccess,
    super.onCompareError,
    super.loadingWidgetSize = kLoadingWidgetSize,
    super.isLoadingTextVisible = true,
    super.isChildExpandedInStack = false,
    super.isUpdateRequired = false,
    super.spaceAroundChild = kMediumSpace,
    super.loadingWidget,
    super.loadingText,
  }) : super.widget(
          onVersionCompareCallback: () =>
              VersionComparator.instance.versionCompare(
            policy: policy,
            forceRefresh: manual,
            countryCode: countryCode,
            androidId: androidId,
            iosId: iosId,
            huaweiId: huaweiId,
            customLocalVersion: customLocalVersion,
            dataService: dataService,
          ),
        );
}
