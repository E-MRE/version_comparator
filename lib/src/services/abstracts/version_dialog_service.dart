import 'package:flutter/material.dart';

import '../../../version_comparator.dart';
import '../../utils/mixins/launch_url_mixin.dart';

/// Presents update prompts and opens store links. Implement this to replace the UI.
abstract class VersionDialogService with LaunchUrlMixin {
  /// Creates a version dialog service.
  const VersionDialogService();

  /// Shows an update prompt and returns its route result.
  /// Use the supplied actions when present. Required updates must block dismissal.
  Future<T?> showVersionDialog<T>({
    required BuildContext context,
    required VersionResponseModel versionModel,
    T? popResult,
    bool isUpdateRequired = false,
    bool isCancelActionVisible = true,
    VoidCallback? onAfterPopDialog,
    Widget? title,
    Widget? content,
    List<Widget>? actions,
  });

  /// Presents custom content with the standard update actions.
  Future<T?> showCustomContentVersionDialog<T>({
    required BuildContext context,
    required VersionResponseModel versionModel,
    required Widget content,
    T? popResult,
    bool isUpdateRequired = false,
    bool isCancelActionVisible = true,
    VoidCallback? onAfterPopDialog,
  });

  /// Displays a complete dialog widget with configurable barrier dismissal.
  Future<T?> showCustomVersionDialog<T>({
    required BuildContext context,
    required Widget dialog,
    bool isDismissible = true,
  });
}
