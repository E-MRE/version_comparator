import '../../../models/entities/empty_entity_model.dart';
import '../../../utils/constants/constants.dart';
import '../../../utils/helpers/regexp_helper.dart';
import '../../../utils/results/data_result.dart';
import '../../abstracts/version_convert_service.dart';

/// Extracts the release version from a Google Play response.
class AndroidVersionConvertManager
    extends VersionConvertService<EmptyEntityModel> {
  /// Creates a Google Play version converter.
  const AndroidVersionConvertManager();

  @override
  DataResult<String> convert(EmptyEntityModel entity) {
    final version = RegExpHelper.androidVersion(entity.responseBody);
    return version == null
        ? DataResult.error(message: kErrorMessage.versionNotMatch)
        : DataResult.success(data: version);
  }
}
