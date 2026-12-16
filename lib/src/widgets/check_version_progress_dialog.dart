import 'package:flutter/material.dart';

import '../utils/constants/constants.dart';
import 'column_by_space.dart';

/// Loading overlay displayed above the child during an update check.
final class CheckVersionProgressDialog extends StatelessWidget {
  /// Creates an overlay with optional progress content and message.
  const CheckVersionProgressDialog({
    super.key,
    this.backgroundColor,
    this.customLoading,
    this.loadingText,
    this.isTextVisible = true,
    this.loadingWidgetSize = kLoadingWidgetSize,
    this.spaceAroundChildren = kMediumSpace,
  });

  /// Color covering the child during a lookup.
  final Color? backgroundColor;

  /// Replaces the default progress indicator.
  final Widget? customLoading;

  /// Overrides the default progress label.
  final String? loadingText;

  /// Shows the loading label.
  final bool isTextVisible;

  /// Side length of the progress indicator.
  final double loadingWidgetSize;

  /// Vertical spacing between progress elements.
  final double spaceAroundChildren;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: double.infinity,
      width: double.infinity,
      padding: EdgeInsets.zero,
      color: backgroundColor ??
          Colors.black.withAlpha((255 * kTransparentBlack).round()),
      child: AlertDialog(
        alignment: Alignment.center,
        content: ColumnBySpace(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          space: SizedBox(height: spaceAroundChildren),
          children: [
            SizedBox(
              height: loadingWidgetSize,
              width: loadingWidgetSize,
              child: customLoading ?? const CircularProgressIndicator(),
            ),
            if (isTextVisible)
              Text(loadingText ?? kInfoMessage.checkVersionLoadingMessage)
          ],
        ),
      ),
    );
  }
}
