import '../constants/constants.dart';
import 'result.dart';

/// An operation result with an optional typed payload and status code.
final class DataResult<TData> extends Result {
  /// Operation data.
  final TData? data;

  /// Operation code.
  final int code;

  /// Creates a result with an explicit success flag.
  const DataResult(
      {required super.isSuccess,
      required super.message,
      this.data,
      this.code = kZero});

  /// Creates a success result with a payload.
  const DataResult.success(
      {super.message, required this.data, this.code = kZero})
      : super.success();

  /// Creates a failure result with a message.
  const DataResult.error({required super.message, this.data, this.code = kZero})
      : super.error();

  /// Creates a failure result with an optional message.
  const DataResult.errorByEmptyMessage(
      {super.message, this.data, this.code = kZero})
      : super.errorByEmptyMessage();
}
