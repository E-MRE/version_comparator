part of 'version_compare_service.dart';

/// Shared conversion for stores that decode an entity before comparison.
abstract class StoreVersionCompareService extends VersionCompareByQueryService {
  const StoreVersionCompareService({super.customLocalVersion});

  /// Uses the same decoded entity for the version and update link.
  @protected
  Future<DataResult<VersionResponseModel>>
      getConvertedVersion<T extends EntityModel<T>>({
    required T Function(String body) fromResponse,
    required VersionConvertService converter,
    String Function(T entity)? updateLink,
    String? requestQuery,
    Map<String, String>? customHeader,
  }) async {
    final local = await _localVersion();
    if (local.isNotSuccess) {
      return DataResult.error(message: local.message);
    }

    late T entity;
    return _query(
      localVersion: local.data ?? kEmpty,
      requestQuery: requestQuery,
      customHeader: customHeader,
      convert: (body) {
        try {
          entity = fromResponse(body);
        } on FormatException {
          return DataResult.error(message: kErrorMessage.versionNotMatch);
        } on TypeError {
          // Generated JSON decoders cast nested values to the expected types.
          return DataResult.error(message: kErrorMessage.versionNotMatch);
        }
        return converter.convert(entity);
      },
      updateLink: updateLink == null ? null : (_) => updateLink(entity),
    );
  }
}
