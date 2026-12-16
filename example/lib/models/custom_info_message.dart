import 'package:version_comparator/version_comparator.dart';

class CustomInfoMessage extends ComparatorInfoMessage {
  @override
  String get versionDialogTitle => 'New version available';

  @override
  String versionDialogContent(String oldVersion, String latestVersion) {
    return 'Update from $oldVersion to $latestVersion?';
  }

  @override
  String get versionDialogUpdateAction => 'Update';
}
