import 'package:version_comparator/version_comparator.dart';

import '../models/my_version_response_model.dart';

class MyVersionConvertManager
    extends VersionConvertService<MyVersionResponseModel> {
  @override
  DataResult<String> convert(MyVersionResponseModel entity) {
    final version = entity.storeVersion;
    return version == null || version.isEmpty
        ? DataResult.error(message: 'Version not matched')
        : DataResult.success(data: version);
  }
}
