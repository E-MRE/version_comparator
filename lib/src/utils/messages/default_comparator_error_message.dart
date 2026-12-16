import 'comparator_error_message.dart';

final class DefaultComparatorErrorMessage extends ComparatorErrorMessage
    with VersionPolicyErrorMessage {
  static const DefaultComparatorErrorMessage instance =
      DefaultComparatorErrorMessage._init();

  const DefaultComparatorErrorMessage._init();
}
