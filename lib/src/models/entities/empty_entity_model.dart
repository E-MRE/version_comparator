import 'entity_model.dart';

/// Wraps a raw body for parsers that do not need a typed JSON model.
final class EmptyEntityModel extends EntityModel<EmptyEntityModel> {
  @override
  final String responseBody;

  /// Fields retained for serialization.
  final Map<String, dynamic> jsonData;

  /// Retains the original response and its decoded data.
  const EmptyEntityModel({required this.jsonData, required this.responseBody});

  /// Creates a placeholder with no response data.
  const EmptyEntityModel.empty()
      : jsonData = const {},
        responseBody = '';

  /// Stores the response verbatim under the data key.
  factory EmptyEntityModel.fromResponse(String body) {
    return EmptyEntityModel(jsonData: {'data': body}, responseBody: body);
  }

  @override
  EmptyEntityModel fromJson(Map<String, dynamic> json) {
    return EmptyEntityModel(jsonData: json, responseBody: responseBody);
  }

  @override
  Map<String, dynamic> toJson() => jsonData;
}
