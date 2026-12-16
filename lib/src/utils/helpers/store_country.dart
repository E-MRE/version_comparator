import 'regexp_helper.dart';

/// Builds a validated country parameter for the selected storefront.
String countryParameter(String? countryCode, {required String key}) {
  if (countryCode == null) return '';
  final code = countryCode.trim();
  if (!RegExpHelper.countryCode.hasMatch(code)) {
    throw ArgumentError.value(
        countryCode, 'countryCode', 'Expected two letters');
  }
  return '&$key=${key == 'gl' ? code.toUpperCase() : code.toLowerCase()}';
}
