import '../../models/entities/entity_model.dart';
import '../../utils/results/data_result.dart';

/// Extracts a store version from a decoded entity.
abstract class VersionConvertService<TData extends EntityModel<TData>> {
  /// Creates a version converter.
  const VersionConvertService();

  /// Returns a version string or a conversion error for missing or invalid data.
  DataResult<String> convert(TData entity);
}
