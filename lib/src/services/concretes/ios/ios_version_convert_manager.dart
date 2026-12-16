import '../../../models/entities/ios_version_entity_model.dart';
import '../../../utils/constants/constants.dart';
import '../../../utils/results/data_result.dart';
import '../../abstracts/version_convert_service.dart';

/// Extracts the release version from a App Store response.
class IosVersionConvertManager
    extends VersionConvertService<IosVersionEntityModel> {
  /// Creates an App Store version converter.
  const IosVersionConvertManager();

  @override
  DataResult<String> convert(IosVersionEntityModel entity) {
    if (entity.resultCount == 0 || (entity.results?.isEmpty ?? true)) {
      return DataResult.error(message: kErrorMessage.appNotFound);
    }
    if (entity.storeVersion.isEmpty) {
      return DataResult.error(message: kErrorMessage.versionNotMatch);
    }

    return DataResult.success(data: entity.storeVersion);
  }
}
