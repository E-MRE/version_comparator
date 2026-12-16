import '../constants/constants.dart';

/// An operation outcome with a message.
class Result {
  /// Operation result.
  final bool isSuccess;

  /// Whether the operation failed.
  bool get isNotSuccess => !isSuccess;

  /// Message describing the outcome.
  final String message;

  /// Creates a result with an explicit success flag.
  const Result({required this.isSuccess, required this.message});

  /// Creates a successful result with an optional message.
  const Result.success({this.message = kEmpty}) : isSuccess = true;

  /// Creates a failure result with a message.
  const Result.error({required this.message}) : isSuccess = false;

  /// Creates a failure result with an optional message.
  const Result.errorByEmptyMessage({this.message = kEmpty}) : isSuccess = false;
}
