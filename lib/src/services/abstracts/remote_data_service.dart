import '../../models/entities/entity_model.dart';
import '../../models/parameters/get_data_service_parameter_model.dart';
import '../../models/parameters/send_data_service_parameter_model.dart';
import '../../utils/results/data_result.dart';
import '../../utils/results/result.dart';

/// Transport contract for store lookups and JSON submissions.
abstract class RemoteDataService {
  /// Creates a remote data service.
  const RemoteDataService();

  /// Default headers for requests without explicit headers.
  Map<String, String> get baseHeader => {'content-type': 'application/json'};

  /// Fetches the response body using the supplied query and timeout.
  Future<DataResult<String>> getData(
      GetDataServiceParameterModel parameterModel);

  /// Posts a serialized entity and reports the request outcome.
  Future<Result> sendData<TData extends EntityModel<TData>>(
      SendDataServiceParameterModel<TData> parameterModel);
}
