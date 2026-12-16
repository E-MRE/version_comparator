import '../constants/constants.dart';
import 'regexp_helper.dart';

/// Compares release precedence without treating invalid versions as equal.
final class VersionOrder {
  /// Uses [defaultValue] for missing numeric components.
  const VersionOrder({this.defaultValue = kZero});

  /// Value used when one release has fewer components than the other.
  final int defaultValue;

  /// Whether [version] is recognized by the comparison algorithm.
  bool isValid(String version) =>
      RegExpHelper.versionPatternRegExp.hasMatch(version.trim());

  /// Returns a negative value for older releases, zero for equivalent ones,
  /// a positive value for newer ones, and null for unrecognized input.
  int? compare(String left, String right) {
    final RegExpMatch? first =
        RegExpHelper.versionPatternRegExp.firstMatch(left.trim());
    final RegExpMatch? second =
        RegExpHelper.versionPatternRegExp.firstMatch(right.trim());
    if (first == null || second == null) return null;

    final int order = _compareComponents(first[1]!, second[1]!);
    return order != 0 ? order : _comparePrereleases(first[2], second[2]);
  }

  int _compareComponents(String left, String right) {
    final List<String> first = left.split(kVersionSplitter);
    final List<String> second = right.split(kVersionSplitter);
    final BigInt fallback = BigInt.from(defaultValue);
    for (int i = 0; i < first.length || i < second.length; i++) {
      final BigInt a = i < first.length ? BigInt.parse(first[i]) : fallback;
      final BigInt b = i < second.length ? BigInt.parse(second[i]) : fallback;
      if (a != b) return a.compareTo(b);
    }
    return 0;
  }

  int _comparePrereleases(String? left, String? right) {
    if (left == right) return 0;
    if (left == null) return 1;
    if (right == null) return -1;

    final List<String> first = left.split(kVersionSplitter);
    final List<String> second = right.split(kVersionSplitter);
    for (int i = 0; i < first.length && i < second.length; i++) {
      final int order = _compareIdentifier(first[i], second[i]);
      if (order != 0) return order;
    }
    return first.length.compareTo(second.length);
  }

  int _compareIdentifier(String left, String right) {
    if (left == right) return 0;
    final bool leftNumeric =
        RegExpHelper.numericIdentifierRegExp.hasMatch(left);
    final bool rightNumeric =
        RegExpHelper.numericIdentifierRegExp.hasMatch(right);
    if (leftNumeric != rightNumeric) return leftNumeric ? -1 : 1;
    return leftNumeric
        ? BigInt.parse(left).compareTo(BigInt.parse(right))
        : left.compareTo(right);
  }
}
