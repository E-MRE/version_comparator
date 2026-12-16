/// Patterns shared by version parsing and store requests.
final class RegExpHelper {
  /// Creates a [RegExpHelper].
  const RegExpHelper();

  /// Two ASCII letters used as a storefront country code.
  static final countryCode = RegExp(r'^[a-zA-Z]{2}$');

  static const _identifier = r'[a-zA-Z0-9-]+(?:\.[a-zA-Z0-9-]+)*';
  static const _playVersion = r'\[\[\["(\d+(?:\.\d+)*[a-zA-Z]*'
      '(?:-$_identifier)?(?:\\+$_identifier)?'
      r')"\]\],';

  /// Numeric components with optional prerelease and build identifiers.
  static final versionPatternRegExp = RegExp(
    r'^(\d+(?:\.\d+)*)'
    r'(?:-([0-9A-Za-z-]+(?:\.[0-9A-Za-z-]+)*))?'
    r'(?:\+[0-9A-Za-z-]+(?:\.[0-9A-Za-z-]+)*)?$',
  );

  /// Matches a numeric prerelease identifier.
  static final numericIdentifierRegExp = RegExp(r'^\d+$');

  static final _keyedVersion = RegExp(r'"141"\s*:\s*' + _playVersion);

  /// Matches supported Play version arrays.
  static final androidVersionRegExp =
      RegExp(r'(?:,|"141"\s*:)\s*' + _playVersion);

  /// Prefer the explicit Play version field over unrelated numeric arrays.
  static String? androidVersion(String body) {
    final match =
        _keyedVersion.firstMatch(body) ?? androidVersionRegExp.firstMatch(body);
    return match?[1];
  }

  /// Matches a legacy Play HTML version element.
  static final androidVersionWithAlphabetRegExp =
      RegExp(r'<div class="reAt0">[0-9.a-zA-Z]+<\/div>');

  /// Matches one digit or a dot.
  static final onlyNumericVersionRegExp = RegExp(r'[0-9.]');

  /// Checks whether all characters are digits or dots, including an empty input.
  static bool isVersionOnlyNumeric(String version) {
    return onlyNumericVersionRegExp.allMatches(version).length ==
        version.length;
  }
}
