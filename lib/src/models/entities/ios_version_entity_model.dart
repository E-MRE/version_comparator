import 'dart:convert';

import 'package:json_annotation/json_annotation.dart';

import '../../utils/constants/constants.dart';
import 'entity_model.dart';

part 'ios_version_entity_model.g.dart';

@JsonSerializable()
final class IosVersionEntityModel extends EntityModel<IosVersionEntityModel> {
  const IosVersionEntityModel(
      {this.resultCount, this.results, String? responseBody})
      : responseBody = responseBody ?? kEmpty;

  @override
  @JsonKey(includeFromJson: false)
  final String responseBody;

  final int? resultCount;
  final List<Map<String, dynamic>>? results;

  String get storeUrl => _value('trackViewUrl');

  String get storeVersion => _value('version');

  String _value(String key) {
    final value = results?.firstOrNull?[key];
    return value is String ? value.trim() : kEmpty;
  }

  factory IosVersionEntityModel.fromResponse(String body, {String? bundleId}) {
    final entity = _$IosVersionEntityModelFromJson(jsonDecode(body));
    final results = entity.results;
    final filterByBundle = bundleId != null &&
        results != null &&
        results.any((item) => item.containsKey('bundleId'));
    return IosVersionEntityModel(
      responseBody: body,
      resultCount: entity.resultCount,
      results: filterByBundle
          ? results.where((item) => item['bundleId'] == bundleId).toList()
          : results,
    );
  }

  @override
  IosVersionEntityModel fromJson(Map<String, dynamic> json) =>
      _$IosVersionEntityModelFromJson(json);

  @override
  Map<String, dynamic> toJson() => _$IosVersionEntityModelToJson(this);
}
