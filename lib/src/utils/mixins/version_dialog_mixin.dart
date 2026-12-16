import 'package:flutter/material.dart';

import '../../models/version_response_model.dart';
import '../../services/abstracts/version_dialog_service.dart';

/// Convenience methods for displaying a comparison result.
mixin VersionDialogMixin {
  /// Service that owns dialog presentation.
  VersionDialogService get dialogService;

  /// Shows a prompt immediately without consulting saved reminder choices.
  Future<T?> showSimpleVersionDialog<T>(
    BuildContext context,
    VersionResponseModel versionModel, {
    T? result,
    bool isUpdateRequired = false,
  }) async {
    return await dialogService.showVersionDialog<T>(
      context: context,
      popResult: result,
      versionModel: versionModel,
      isUpdateRequired: isUpdateRequired,
    );
  }
}
