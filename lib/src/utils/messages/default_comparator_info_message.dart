import 'comparator_info_message.dart';

final class DefaultComparatorInfoMessage extends ComparatorInfoMessage
    with VersionPolicyInfoMessage {
  static const DefaultComparatorInfoMessage instance =
      DefaultComparatorInfoMessage._init();

  const DefaultComparatorInfoMessage._init();
}
