import '../../../models/entities/empty_entity_model.dart';
import '../../../models/entities/store/android_store_model.dart';
import '../../../models/entities/store/base_store_model.dart';
import '../../../models/version_response_model.dart';
import '../../../utils/results/data_result.dart';
import '../../abstracts/remote_data_service.dart';
import '../../abstracts/version_compare_service.dart';
import '../../abstracts/version_convert_service.dart';
import '../http_remote_data_manager.dart';
import 'android_version_convert_manager.dart';

final class AndroidVersionCompareManager extends StoreVersionCompareService {
  AndroidVersionCompareManager({
    super.customLocalVersion,
    required this.dataService,
    required this.versionConvertService,
    String? countryCode,
    required String bundleId,
  }) : store = AndroidStoreModel(bundleId, countryCode: countryCode);

  AndroidVersionCompareManager.httpService({
    VersionConvertService? versionConvertService,
    String? countryCode,
    required String bundleId,
  })  : store = AndroidStoreModel(bundleId, countryCode: countryCode),
        dataService = const HttpRemoteDataManager(),
        versionConvertService =
            versionConvertService ?? const AndroidVersionConvertManager();

  @override
  final BaseStoreModel store;

  @override
  final RemoteDataService dataService;

  final VersionConvertService versionConvertService;

  @override
  Future<DataResult<VersionResponseModel>> getVersion(
      {Map<String, String>? customHeader}) async {
    return getConvertedVersion<EmptyEntityModel>(
      fromResponse: EmptyEntityModel.fromResponse,
      converter: versionConvertService,
      customHeader: customHeader,
    );
  }
}
