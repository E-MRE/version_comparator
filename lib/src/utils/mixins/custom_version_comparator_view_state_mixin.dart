part of '../../widgets/custom_version_comparator_view.dart';

mixin _CustomVersionComparatorViewStateMixin<TResult>
    on
        State<CustomVersionComparatorView<TResult>>,
        VersionResultValidatorMixin,
        _VersionComparatorDialogMixin<TResult> {
  VersionComparatorState _state = const VersionComparatorInitialState();

  @override
  void initState() {
    super.initState();
    Future.microtask(_startVersionComparator);
  }

  Future<void> _startVersionComparator() async {
    if (!mounted) return;
    _setState(const VersionComparatorLoadingState());
    final DataResult<VersionResponseModel> result =
        await widget.onVersionCompareCallback();
    if (!mounted) return;

    final Result validation = isVersionResultValid(result);
    final VersionResponseModel? data = result.data;
    if (validation.isNotSuccess || data == null) {
      await _handleError(validation.message);
      return;
    }

    final UpdateDecision decision = await widget.policy?.evaluate(data,
            manual: widget.manual, isUpdateRequired: widget.isUpdateRequired) ??
        _defaultDecision(data);
    if (mounted) await _handleDecision(data, decision);
  }

  UpdateDecision _defaultDecision(VersionResponseModel data) {
    if (!data.isAppVersionOld) return UpdateDecision.current;
    return widget.isUpdateRequired
        ? UpdateDecision.required
        : UpdateDecision.optional;
  }

  Future<void> _handleError(String message) async {
    _setState(VersionComparatorErrorState(
        message: message, isOldVersionError: false));
    if (widget.errorPageBuilder == null) {
      await _showInvalidVersionAlert(message);
    }
    if (mounted) widget.onCompareError?.call(message);
  }

  Future<void> _handleDecision(
      VersionResponseModel data, UpdateDecision decision) async {
    switch (decision) {
      case UpdateDecision.current:
        widget.onCompareSuccess?.call(data);
        _setState(VersionComparatorSuccessState(data));
      case UpdateDecision.skipped:
      case UpdateDecision.deferred:
        _setState(VersionComparatorSuppressedState(data, decision));
      case UpdateDecision.optional:
      case UpdateDecision.required:
        await _handleUpdate(data, decision == UpdateDecision.required);
    }
  }

  Future<void> _handleUpdate(
      VersionResponseModel data, bool requiredUpdate) async {
    final String message = requiredUpdate
        ? kInfoMessage.requiredVersionDialogContent(
            data.localVersion, data.storeVersion)
        : kInfoMessage.versionDialogContent(
            data.localVersion, data.storeVersion);
    _setState(VersionComparatorErrorState(
      message: message,
      data: data,
      isOldVersionError: true,
    ));
    widget.onOutOfDateVersionError?.call(message, data);
    if (widget.outOfDateVersionPageBuilder == null) {
      await _showOldVersionAlert(message, data, requiredUpdate);
    }
  }

  void _setState(VersionComparatorState state) {
    setState(() {
      _state = state;
    });
    widget.onStateChanged?.call(state);
  }
}
