import '../../../models/entities/ios_version_entity_model.dart';
import '../../../models/entities/store/base_store_model.dart';
import '../../../models/entities/store/ios_store_model.dart';
import '../../../models/version_response_model.dart';
import '../../../utils/results/data_result.dart';
import '../../abstracts/remote_data_service.dart';
import '../../abstracts/version_compare_service.dart';
import '../../abstracts/version_convert_service.dart';
import '../http_remote_data_manager.dart';
import 'ios_version_convert_manager.dart';

final class IosVersionCompareManager extends StoreVersionCompareService {
  IosVersionCompareManager(
      {super.customLocalVersion,
      required this.dataService,
      String? countryCode,
      required String bundleId})
      : versionConvertService = const IosVersionConvertManager(),
        store = IosStoreModel(bundleId, countryCode: countryCode);

  IosVersionCompareManager.httpService(
      {VersionConvertService? versionConvertService,
      String? countryCode,
      required String bundleId})
      : store = IosStoreModel(bundleId, countryCode: countryCode),
        dataService = const HttpRemoteDataManager(),
        versionConvertService =
            versionConvertService ?? const IosVersionConvertManager();

  @override
  final BaseStoreModel store;

  @override
  final RemoteDataService dataService;

  final VersionConvertService versionConvertService;

  // Rotate Apple's lookup URL hourly without changing the local cache key.
  String get _lookupQuery {
    final DateTime now = DateTime.now().toUtc();
    final String hour = '${now.year}'
        '${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}'
        '${now.hour.toString().padLeft(2, '0')}';
    return '${store.versionQuery}&_cb=$hour';
  }

  @override
  Future<DataResult<VersionResponseModel>> getVersion(
      {Map<String, String>? customHeader}) async {
    return getConvertedVersion<IosVersionEntityModel>(
      requestQuery: _lookupQuery,
      fromResponse: (body) =>
          IosVersionEntityModel.fromResponse(body, bundleId: store.appId),
      converter: versionConvertService,
      updateLink: (entity) => entity.storeUrl,
      customHeader: customHeader,
    );
  }
}
