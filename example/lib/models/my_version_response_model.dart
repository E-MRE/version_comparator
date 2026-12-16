import 'dart:convert';

import 'package:version_comparator/version_comparator.dart';

final class MyVersionResponseModel extends EntityModel<MyVersionResponseModel> {
  @override
  final String responseBody;

  final Map<String, dynamic> jsonData;

  const MyVersionResponseModel({
    required this.jsonData,
    required this.responseBody,
  });

  const MyVersionResponseModel.empty() : jsonData = const {}, responseBody = '';

  factory MyVersionResponseModel.fromResponse(String body) {
    try {
      final json = jsonDecode(body);
      if (json is Map<String, dynamic>) {
        return MyVersionResponseModel(jsonData: json, responseBody: body);
      }
    } on FormatException {
      return MyVersionResponseModel.empty();
    }
    return MyVersionResponseModel.empty();
  }

  String? get storeVersion => _getStoreValue('version');
  String? get updateLink => _getStoreValue('trackViewUrl');

  String? _getStoreValue(String key) {
    final results = jsonData['results'];
    if (results is! List || results.isEmpty) return null;

    final app = results.first;
    if (app is! Map<String, dynamic>) return null;

    final value = app[key];
    return value is String ? value : null;
  }

  @override
  MyVersionResponseModel fromJson(Map<String, dynamic> json) {
    return MyVersionResponseModel(jsonData: json, responseBody: responseBody);
  }

  @override
  Map<String, dynamic> toJson() => jsonData;
}
