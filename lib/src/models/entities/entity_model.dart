/// A store response that can be decoded and serialized.
abstract class EntityModel<TModel> {
  /// Creates an entity model.
  const EntityModel();

  /// Original response text.
  String get responseBody;

  /// Creates a typed entity from decoded fields.
  TModel fromJson(Map<String, dynamic> json);

  /// Encodes the fields of this entity.
  Map<String, dynamic> toJson();
}
