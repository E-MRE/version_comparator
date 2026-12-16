import '../constants/constants.dart';
import 'regexp_helper.dart';

/// Validates one optional storefront code and formats it for each store.
final class StoreCountry {
  /// Uses the default storefront when [countryCode] is null.
  StoreCountry(String? countryCode) : _code = countryCode?.trim() {
    if (_code != null && !RegExpHelper.countryCode.hasMatch(_code)) {
      throw ArgumentError.value(
          countryCode, 'countryCode', kPolicyErrorMessage.invalidStoreCountry);
    }
  }

  final String? _code;

  /// Google Play accepts an uppercase region.
  String get playQuery => _code == null ? kEmpty : '&gl=${_code.toUpperCase()}';

  /// Apple lookup uses a lowercase country code.
  String get appleQuery =>
      _code == null ? kEmpty : '&country=${_code.toLowerCase()}';
}
