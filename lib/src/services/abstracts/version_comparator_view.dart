import 'package:flutter/material.dart';

import '../../../version_comparator.dart';
import '../../utils/constants/constants.dart';

/// Handles a failed lookup.
typedef VoidCompareErrorCallback = void Function(String message);

/// Handles an available update.
typedef VoidOutOfDateVersionErrorCallback = void Function(
    String message, VersionResponseModel data);

/// Handles an up-to-date result.
typedef VoidVersionComparatorSuccessCallback = void Function(
    VersionResponseModel data);

/// Asynchronously obtains a comparison result.
typedef FutureVersionResponseCallback = Future<DataResult<VersionResponseModel>>
    Function();

/// Builds a view from a lookup failure.
typedef VersionCompareErrorViewBuilder = Widget Function(
    BuildContext context, String message);

/// Builds a view from a newer release.
typedef VersionOutOfDateViewBuilder = Widget Function(
    BuildContext context, String message, VersionResponseModel data);

/// Shared configuration for automatic and callback-driven comparison views.
abstract class VersionComparatorView<TResult> extends StatefulWidget {
  /// Uses custom pages when provided and dialogs otherwise.
  VersionComparatorView({
    super.key,
    required this.onVersionCompareCallback,
    required this.child,
    this.onStateChanged,
    this.onOutOfDateVersionError,
    VersionDialogService? versionDialogService,
    this.errorPageBuilder,
    this.outOfDateVersionPageBuilder,
    this.onAfterPopDialog,
    this.popVersionDialogResult,
    this.onCompareSuccess,
    this.onCompareError,
    this.invalidVersionDialogContentBuilder,
    this.loadingType = CheckVersionLoadingType.widget,
    this.outOfDateVersionDialogContentBuilder,
    this.loadingWidgetSize = kLoadingWidgetSize,
    this.isLoadingTextVisible = true,
    this.isChildExpandedInStack = false,
    this.isDismissibleWhenGetDataError = false,
    this.isUpdateRequired = false,
    this.isCancelActionVisible = true,
    this.spaceAroundChild = kMediumSpace,
    this.loadingWidget,
    this.loadingText,
  }) : dialogService =
            versionDialogService ?? VersionComparator.instance.dialogService;

  /// Displays progress above the child and reports results through dialogs.
  VersionComparatorView.alertDialog({
    super.key,
    required this.onVersionCompareCallback,
    required this.child,
    this.onStateChanged,
    this.onOutOfDateVersionError,
    VersionDialogService? versionDialogService,
    this.onAfterPopDialog,
    this.popVersionDialogResult,
    this.onCompareSuccess,
    this.onCompareError,
    this.invalidVersionDialogContentBuilder,
    this.outOfDateVersionDialogContentBuilder,
    this.loadingWidgetSize = kLoadingWidgetSize,
    this.isLoadingTextVisible = true,
    this.isChildExpandedInStack = false,
    this.isDismissibleWhenGetDataError = false,
    this.isUpdateRequired = false,
    this.isCancelActionVisible = true,
    this.spaceAroundChild = kMediumSpace,
    this.loadingWidget,
    this.loadingText,
  })  : errorPageBuilder = null,
        outOfDateVersionPageBuilder = null,
        loadingType = CheckVersionLoadingType.alertDialog,
        dialogService =
            versionDialogService ?? VersionComparator.instance.dialogService;

  /// Uses page builders for failures and outdated versions.
  const VersionComparatorView.widget({
    super.key,
    this.errorPageBuilder,
    this.outOfDateVersionPageBuilder,
    required this.onVersionCompareCallback,
    required this.child,
    this.onStateChanged,
    this.onOutOfDateVersionError,
    this.onCompareSuccess,
    this.onCompareError,
    this.loadingWidgetSize = kLoadingWidgetSize,
    this.isLoadingTextVisible = true,
    this.isChildExpandedInStack = false,
    this.isUpdateRequired = false,
    this.spaceAroundChild = kMediumSpace,
    this.loadingWidget,
    this.loadingText,
  })  : loadingType = CheckVersionLoadingType.widget,
        dialogService = null,
        isCancelActionVisible = false,
        isDismissibleWhenGetDataError = false,
        invalidVersionDialogContentBuilder = null,
        outOfDateVersionDialogContentBuilder = null,
        popVersionDialogResult = null,
        onAfterPopDialog = null;

  /// Builds a page for a failed check.
  final VersionCompareErrorViewBuilder? errorPageBuilder;

  /// Builds a replacement dialog for a failed check.
  final VersionCompareErrorViewBuilder? invalidVersionDialogContentBuilder;

  /// Builds a page when an update is available.
  final VersionOutOfDateViewBuilder? outOfDateVersionPageBuilder;

  /// Replaces the update dialog body.
  final VersionOutOfDateViewBuilder? outOfDateVersionDialogContentBuilder;

  /// Fetches the versions when this view first mounts.
  final FutureVersionResponseCallback onVersionCompareCallback;

  /// Receives the lookup failure message.
  final VoidCompareErrorCallback? onCompareError;

  /// Receives an update that should be presented.
  final VoidOutOfDateVersionErrorCallback? onOutOfDateVersionError;

  /// Receives a result with no detected update.
  final VoidVersionComparatorSuccessCallback? onCompareSuccess;

  /// Receives the route result after dismissal.
  final void Function(TResult? result)? onAfterPopDialog;

  /// Observes comparison state transitions.
  final void Function(VersionComparatorState state)? onStateChanged;

  /// App content displayed when no replacement page is needed.
  final Widget child;

  /// Overrides the progress indicator.
  final Widget? loadingWidget;

  /// Presents dialogs when page builders are absent.
  final VersionDialogService? dialogService;

  /// Selects inline or overlay progress.
  final CheckVersionLoadingType loadingType;

  /// Result returned by the default dialog actions.
  final TResult? popVersionDialogResult;

  /// Fills the overlay stack with the child.
  final bool isChildExpandedInStack;

  /// Shows text below the progress indicator.
  final bool isLoadingTextVisible;

  /// Allows barrier taps to dismiss a failed lookup.
  final bool isDismissibleWhenGetDataError;

  /// Forces every recognized update, overriding the minimum version.
  final bool isUpdateRequired;

  /// Shows Cancel on optional prompts without a reminder action.
  final bool isCancelActionVisible;

  /// Side length of the progress indicator.
  final double loadingWidgetSize;

  /// Spacing around loading content.
  final double spaceAroundChild;

  /// Overrides the default progress label.
  final String? loadingText;
}
