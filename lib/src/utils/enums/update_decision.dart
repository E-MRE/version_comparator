/// Presentation decision for a successful comparison.
enum UpdateDecision {
  /// No recognizable newer release is available.
  current,

  /// A newer release is available and can be dismissed.
  optional,

  /// A newer release must be installed.
  required,

  /// The user skipped this release.
  skipped,

  /// The reminder deadline for this release has not elapsed.
  deferred,
}
