import 'package:flutter/material.dart';

import '../../version_comparator.dart';
import '../utils/constants/constants.dart';

/// Creates buttons that pop the dialog route, even under a nested navigator.
List<Widget> updateActions<T>({
  required VersionDialogService service,
  required VersionResponseModel data,
  required bool isUpdateRequired,
  required bool isCancelActionVisible,
  VersionPolicy? policy,
  T? result,
  VoidCallback? afterPop,
}) {
  Widget action(String label, [Future<void> Function()? run]) {
    return Builder(builder: (context) {
      return TextButton(
        onPressed: () async {
          if (run != null) await run();
          if (!context.mounted ||
              isUpdateRequired ||
              ModalRoute.of(context)?.isCurrent != true) {
            return;
          }
          Navigator.of(context).pop<T>(result);
          afterPop?.call();
        },
        child: Text(label),
      );
    });
  }

  return [
    if (!isUpdateRequired) ...[
      if (policy != null && policy.allowSkipVersion)
        action(policy.skipLabel, () => policy.skip(data)),
      if (policy != null && policy.remindLaterDuration != null)
        action(policy.remindLaterLabel, () => policy.remindLater(data))
      else if (isCancelActionVisible)
        action(kInfoMessage.versionDialogCancelAction),
    ],
    action(kInfoMessage.versionDialogUpdateAction, () async {
      await service.launchStoreLink(data.updateLink);
    }),
  ];
}
