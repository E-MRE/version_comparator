import '../../utils/constants/constants.dart';

/// Shared URL, headers and timeout for remote requests.
abstract class ServiceParameterModel {
  /// Base request URL.
  final String url;

  /// Request deadline in milliseconds.
  final int timeout;

  /// Optional headers for the request.
  final Map<String, String>? header;

  /// Builds the complete URL including any query parameters.
  String getUrl();

  /// Timeout expressed as a duration for the HTTP client.
  Duration get timeoutDuration => Duration(milliseconds: timeout.toInt());

  /// Configures a request with a millisecond timeout and optional headers.
  const ServiceParameterModel({
    required this.url,
    this.timeout = kDefaultTimeout,
    this.header,
  });
}
