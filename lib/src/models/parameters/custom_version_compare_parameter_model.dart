import '../../services/abstracts/version_convert_service.dart';
import '../entities/entity_model.dart';
import '../entities/store/base_store_model.dart';

/// Inputs for comparing a local release with a typed custom response.
final class CustomVersionCompareParameterModel<
    TData extends EntityModel<TData>> {
  /// Entity used for decoding the response.
  final TData parseModel;

  /// Installed version supplied by the caller.
  final String currentAppVersion;

  /// Extracts the remote version from the decoded entity.
  final VersionConvertService versionConvertService;

  /// Endpoint to query for release information.
  final BaseStoreModel store;

  /// Extracts the update URL when it differs from the endpoint.
  final String? Function(TData parseModel)? updateLinkGetter;

  /// Groups a store, parser and version converter for one comparison.
  const CustomVersionCompareParameterModel({
    required this.parseModel,
    required this.currentAppVersion,
    required this.versionConvertService,
    required this.store,
    this.updateLinkGetter,
  });
}
