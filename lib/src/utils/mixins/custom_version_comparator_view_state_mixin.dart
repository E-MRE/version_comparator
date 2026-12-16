part of '../../widgets/custom_version_comparator_view.dart';

mixin _CustomVersionComparatorViewStateMixin<TResult>
    on State<CustomVersionComparatorView<TResult>>
    implements VersionResultValidatorMixin {
  late VersionComparatorState _state;

  @override
  void initState() {
    super.initState();
    _state = const VersionComparatorInitialState();
    Future.microtask(_startVersionComparator);
  }

  Future<void> _startVersionComparator() async {
    if (!mounted) return;
    _setState(const VersionComparatorLoadingState());
    final result = await widget.onVersionCompareCallback();
    if (!mounted) return;

    final validation = isVersionResultValid(result);
    final data = result.data;
    if (validation.isNotSuccess || data == null) {
      _setState(VersionComparatorErrorState(
        message: validation.message,
        isOldVersionError: false,
      ));
      if (widget.errorPageBuilder == null) {
        await _showInvalidVersionAlert(validation.message);
      }
      if (mounted) widget.onCompareError?.call(validation.message);
    } else if (data.isAppVersionOld) {
      final policy = widget.policy;
      var requiredUpdate = widget.isUpdateRequired;
      if (policy != null) {
        final decision = await policy.evaluate(data,
            manual: widget.manual, isUpdateRequired: requiredUpdate);
        if (!mounted) return;
        if (decision == UpdateDecision.skipped ||
            decision == UpdateDecision.deferred) {
          _setState(VersionComparatorSuppressedState(data, decision));
          return;
        }
        requiredUpdate = decision == UpdateDecision.required;
      }
      final message = _getOutOfDateMessage(data, requiredUpdate);
      _setState(VersionComparatorErrorState(
        message: message,
        data: data,
        isOldVersionError: true,
      ));
      widget.onOutOfDateVersionError?.call(message, data);
      if (widget.outOfDateVersionPageBuilder == null) {
        await _showOldVersionAlert(message, data, requiredUpdate);
      }
    } else {
      widget.onCompareSuccess?.call(data);
      _setState(VersionComparatorSuccessState(data));
    }
  }

  Future<void> _showInvalidVersionAlert(String message) async {
    if (!mounted) return;
    final service = widget.dialogService;
    if (service == null) return;
    final alertResult = await service.showCustomVersionDialog<TResult>(
      context: context,
      isDismissible: widget.isDismissibleWhenGetDataError,
      dialog: widget.invalidVersionDialogContentBuilder
              ?.call(context, message) ??
          VersionResultErrorDialogContent(
            content: message,
            onPressed: () {
              if (!mounted) return;
              Navigator.of(context).pop<TResult>(widget.popVersionDialogResult);
            },
          ),
    );

    if (mounted) widget.onAfterPopDialog?.call(alertResult);
  }

  Future<void> _showOldVersionAlert(
      String message, VersionResponseModel data, bool requiredUpdate) async {
    if (!mounted) return;
    final service = widget.dialogService;
    if (service == null) return;
    final policy = widget.policy;
    final customActions = !requiredUpdate &&
        policy != null &&
        (policy.allowSkipVersion || policy.remindLaterDuration != null);
    final alertResult = await service.showVersionDialog<TResult>(
      context: context,
      versionModel: data,
      content: widget.outOfDateVersionDialogContentBuilder
          ?.call(context, message, data),
      isUpdateRequired: requiredUpdate,
      actions: customActions
          ? updateActions<TResult>(
              service: service,
              data: data,
              isUpdateRequired: requiredUpdate,
              isCancelActionVisible: widget.isCancelActionVisible,
              policy: policy,
              result: widget.popVersionDialogResult)
          : null,
      isCancelActionVisible: widget.isCancelActionVisible,
      popResult: widget.popVersionDialogResult,
    );

    if (mounted) widget.onAfterPopDialog?.call(alertResult);
  }

  void _setState(VersionComparatorState state) {
    setState(() {
      _state = state;
    });

    widget.onStateChanged?.call(state);
  }

  String _getOutOfDateMessage(
          VersionResponseModel versionModel, bool requiredUpdate) =>
      requiredUpdate
          ? kInfoMessage.requiredVersionDialogContent(
              versionModel.localVersion, versionModel.storeVersion)
          : kInfoMessage.versionDialogContent(
              versionModel.localVersion, versionModel.storeVersion);
}
