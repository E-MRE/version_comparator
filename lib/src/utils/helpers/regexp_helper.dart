class RegExpHelper {
  static const _identifier = r'[a-zA-Z0-9-]+(?:\.[a-zA-Z0-9-]+)*';
  static const _playVersion = r'\[\[\["(\d+(?:\.\d+)*[a-zA-Z]*'
      '(?:-$_identifier)?(?:\\+$_identifier)?'
      r')"\]\],';

  static final versionPatternRegExp = RegExp(
    r'^(\d+(?:\.\d+)*)'
    r'(?:-([0-9A-Za-z-]+(?:\.[0-9A-Za-z-]+)*))?'
    r'(?:\+[0-9A-Za-z-]+(?:\.[0-9A-Za-z-]+)*)?$',
  );
  static final numericIdentifierRegExp = RegExp(r'^\d+$');

  static final _keyedVersion = RegExp(r'"141"\s*:\s*' + _playVersion);
  static final androidVersionRegExp =
      RegExp(r'(?:,|"141"\s*:)\s*' + _playVersion);

  /// Prefer the explicit Play version field over unrelated numeric arrays.
  static String? androidVersion(String body) {
    final match =
        _keyedVersion.firstMatch(body) ?? androidVersionRegExp.firstMatch(body);
    return match?[1];
  }

  static final androidVersionWithAlphabetRegExp =
      RegExp(r'<div class="reAt0">[0-9.a-zA-Z]+<\/div>');
  static final onlyNumericVersionRegExp = RegExp(r'[0-9.]');

  static bool isVersionOnlyNumeric(String version) {
    return onlyNumericVersionRegExp.allMatches(version).length ==
        version.length;
  }
}
