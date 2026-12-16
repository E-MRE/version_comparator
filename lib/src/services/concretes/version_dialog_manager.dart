import 'package:flutter/material.dart';

import '../../models/version_response_model.dart';
import '../../utils/constants/constants.dart';
import '../../utils/extensions/update_actions_extension.dart';
import '../abstracts/version_dialog_service.dart';

/// Material update dialogs with configurable content and dismissal.
class VersionDialogManager extends VersionDialogService {
  /// Creates a Material version dialog manager.
  const VersionDialogManager();

  @override
  Future<T?> showCustomVersionDialog<T>({
    required BuildContext context,
    required Widget dialog,
    bool isDismissible = true,
  }) async {
    return await showDialog<T>(
        context: context,
        barrierDismissible: isDismissible,
        builder: (_) => dialog);
  }

  @override
  Future<T?> showCustomContentVersionDialog<T>({
    required BuildContext context,
    required VersionResponseModel versionModel,
    required Widget content,
    T? popResult,
    bool isUpdateRequired = false,
    bool isCancelActionVisible = true,
    VoidCallback? onAfterPopDialog,
  }) async {
    return await showVersionDialog<T>(
      context: context,
      content: content,
      popResult: popResult,
      versionModel: versionModel,
      title: const SizedBox.shrink(),
      isUpdateRequired: isUpdateRequired,
      onAfterPopDialog: onAfterPopDialog,
      isCancelActionVisible: isCancelActionVisible,
    );
  }

  @override
  Future<T?> showVersionDialog<T>({
    required BuildContext context,
    required VersionResponseModel versionModel,
    bool isUpdateRequired = false,
    bool isCancelActionVisible = true,
    VoidCallback? onAfterPopDialog,
    T? popResult,
    Widget? title,
    Widget? content,
    List<Widget>? actions,
  }) async {
    return await showDialog<T>(
      context: context,
      barrierDismissible: !isUpdateRequired,
      builder: (_) {
        final AlertDialog dialog = AlertDialog(
          title: title ?? _buildTitle(isUpdateRequired),
          content: content ?? _buildContent(isUpdateRequired, versionModel),
          actions: actions ??
              updateActions<T>(
                data: versionModel,
                isUpdateRequired: isUpdateRequired,
                isCancelActionVisible: isCancelActionVisible,
                afterPop: onAfterPopDialog,
                result: popResult,
              ),
        );
        return isUpdateRequired
            ? PopScope(canPop: false, child: dialog)
            : dialog;
      },
    );
  }

  Widget _buildTitle(bool isUpdateRequired) {
    return Text(isUpdateRequired
        ? kInfoMessage.requiredVersionDialogTitle
        : kInfoMessage.versionDialogTitle);
  }

  Widget _buildContent(
      bool isUpdateRequired, VersionResponseModel versionModel) {
    return Text(
      isUpdateRequired
          ? kInfoMessage.requiredVersionDialogContent(
              versionModel.localVersion, versionModel.storeVersion)
          : kInfoMessage.versionDialogContent(
              versionModel.localVersion, versionModel.storeVersion),
    );
  }
}
