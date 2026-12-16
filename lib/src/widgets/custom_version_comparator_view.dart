import 'package:flutter/material.dart';

import '../../version_comparator.dart';
import '../utils/constants/constants.dart';
import '../utils/extensions/update_actions_extension.dart';
import '../utils/mixins/version_result_validator_mixin.dart';
import 'version_result_error_dialog_content.dart';

part '../utils/mixins/custom_version_comparator_view_state_mixin.dart';
part '../utils/mixins/version_comparator_dialog_mixin.dart';

/// Runs a supplied comparison once when mounted. Pass the same policy to the callback for caching.
class CustomVersionComparatorView<TResult>
    extends VersionComparatorView<TResult> {
  /// Checks for updates and uses page builders before falling back to dialogs.
  CustomVersionComparatorView({
    super.key,
    this.policy,
    this.manual = false,
    required super.onVersionCompareCallback,
    required super.child,
    super.onStateChanged,
    super.onOutOfDateVersionError,
    super.versionDialogService,
    super.errorPageBuilder,
    super.outOfDateVersionPageBuilder,
    super.onAfterPopDialog,
    super.popVersionDialogResult,
    super.onCompareSuccess,
    super.onCompareError,
    super.invalidVersionDialogContentBuilder,
    super.loadingType = CheckVersionLoadingType.widget,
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
  });

  /// Keeps the child visible while checking and uses dialogs for errors and updates.
  CustomVersionComparatorView.alertDialog({
    super.key,
    this.policy,
    this.manual = false,
    required super.onVersionCompareCallback,
    required super.child,
    super.onStateChanged,
    super.versionDialogService,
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
  }) : super.alertDialog();

  /// Replaces the child with a custom page for errors and updates.
  const CustomVersionComparatorView.widget({
    super.key,
    this.policy,
    this.manual = false,
    required super.errorPageBuilder,
    required super.onVersionCompareCallback,
    required super.outOfDateVersionPageBuilder,
    required super.child,
    super.onStateChanged,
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
  }) : super.widget();

  /// Optional presentation rules. The callback owns fetching and caching.
  final VersionPolicy? policy;

  /// Shows skipped or deferred releases for a user-initiated check.
  final bool manual;

  @override
  State<CustomVersionComparatorView<TResult>> createState() =>
      _CustomVersionComparatorViewState<TResult>();
}

final class _CustomVersionComparatorViewState<TResult>
    extends State<CustomVersionComparatorView<TResult>>
    with
        VersionResultValidatorMixin,
        _VersionComparatorDialogMixin<TResult>,
        _CustomVersionComparatorViewStateMixin<TResult> {
  @override
  Widget build(BuildContext context) {
    if (_state is VersionComparatorErrorState) {
      final VersionComparatorErrorState errorState =
          _state as VersionComparatorErrorState;
      return errorState.isOldVersionError && errorState.data != null
          ? (widget.outOfDateVersionPageBuilder
                  ?.call(context, errorState.message, errorState.data!) ??
              widget.child)
          : (widget.errorPageBuilder?.call(context, errorState.message) ??
              widget.child);
    } else if (_state is VersionComparatorLoadingState) {
      return _buildLoadingBodyByType();
    }

    return widget.child;
  }

  Widget _buildLoadingBodyByType() {
    return widget.loadingType == CheckVersionLoadingType.alertDialog
        ? _buildAlertLoading()
        : _buildLoading();
  }

  Widget _buildChild() {
    return widget.isChildExpandedInStack
        ? Positioned.fill(child: widget.child)
        : widget.child;
  }

  Widget _buildAlertLoading() {
    return Stack(
      children: [
        _buildChild(),
        CheckVersionProgressDialog(
          customLoading: widget.loadingWidget,
          loadingWidgetSize: widget.loadingWidgetSize,
          loadingText: widget.loadingText,
          isTextVisible: widget.isLoadingTextVisible,
        ),
      ],
    );
  }

  Widget _buildLoading() {
    return widget.loadingWidget ??
        DefaultCheckVersionProgress(
          isLoadingTextVisible: widget.isLoadingTextVisible,
          loadingWidgetSize: widget.loadingWidgetSize,
          spaceAroundChild: widget.spaceAroundChild,
          loadingText: widget.loadingText,
          loadingWidget: widget.loadingWidget,
        );
  }
}
