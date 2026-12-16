import 'package:flutter/material.dart';

import '../utils/constants/constants.dart';
import 'column_by_space.dart';

/// Centered loading indicator for inline comparison views.
final class DefaultCheckVersionProgress extends StatelessWidget {
  /// Creates an inline indicator using the supplied size and spacing.
  const DefaultCheckVersionProgress({
    super.key,
    this.loadingWidget,
    required this.isLoadingTextVisible,
    required this.loadingWidgetSize,
    required this.spaceAroundChild,
    this.loadingText,
  });

  /// Overrides the progress indicator.
  final Widget? loadingWidget;

  /// Shows text below the progress indicator.
  final bool isLoadingTextVisible;

  /// Side length of the progress indicator.
  final double loadingWidgetSize;

  /// Spacing around loading content.
  final double spaceAroundChild;

  /// Overrides the default progress label.
  final String? loadingText;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ColumnBySpace(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        space: SizedBox(height: spaceAroundChild),
        children: [
          SizedBox(
            height: loadingWidgetSize,
            width: loadingWidgetSize,
            child: loadingWidget ?? const CircularProgressIndicator(),
          ),
          if (isLoadingTextVisible)
            Text(loadingText ?? kInfoMessage.checkVersionLoadingMessage)
        ],
      ),
    );
  }
}
