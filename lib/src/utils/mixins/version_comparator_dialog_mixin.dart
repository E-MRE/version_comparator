part of '../../widgets/custom_version_comparator_view.dart';

mixin _VersionComparatorDialogMixin<TResult>
    on State<CustomVersionComparatorView<TResult>> {
  Future<void> _showInvalidVersionAlert(String message) async {
    if (!mounted) return;
    final VersionDialogService? service = widget.dialogService;
    if (service == null) return;
    final TResult? alertResult = await service.showCustomVersionDialog<TResult>(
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
    final VersionDialogService? service = widget.dialogService;
    if (service == null) return;
    final TResult? alertResult = await service.showVersionDialog<TResult>(
      context: context,
      versionModel: data,
      content: widget.outOfDateVersionDialogContentBuilder
          ?.call(context, message, data),
      isUpdateRequired: requiredUpdate,
      actions: service.policyActions<TResult>(
          data: data,
          isUpdateRequired: requiredUpdate,
          isCancelActionVisible: widget.isCancelActionVisible,
          policy: widget.policy,
          result: widget.popVersionDialogResult),
      isCancelActionVisible: widget.isCancelActionVisible,
      popResult: widget.popVersionDialogResult,
    );
    if (mounted) widget.onAfterPopDialog?.call(alertResult);
  }
}
