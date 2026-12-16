import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../models/entities/entity_model.dart';
import '../../models/parameters/get_data_service_parameter_model.dart';
import '../../models/parameters/send_data_service_parameter_model.dart';
import '../../models/parameters/service_parameter_model.dart';
import '../../utils/constants/constants.dart';
import '../../utils/results/data_result.dart';
import '../../utils/results/result.dart';
import '../abstracts/remote_data_service.dart';

/// HTTP transport that closes the client after every request.
class HttpRemoteDataManager extends RemoteDataService {
  /// Creates an HTTP transport manager.
  const HttpRemoteDataManager();

  /// Parses the complete request URL.
  Uri getUri(ServiceParameterModel parameterModel) =>
      Uri.parse(parameterModel.getUrl());

  @override
  Future<DataResult<String>> getData(
      GetDataServiceParameterModel parameterModel) async {
    final client = http.Client();
    try {
      final response = await client
          .get(getUri(parameterModel),
              headers: parameterModel.header ?? baseHeader)
          .timeout(parameterModel.timeoutDuration);

      return response.statusCode == kHttpStatusOK
          ? DataResult.success(data: response.body)
          : DataResult.error(message: kInfoMessage.getDataError);
    } catch (exception) {
      return DataResult.error(message: exception.toString());
    } finally {
      client.close();
    }
  }

  @override
  Future<Result> sendData<TData extends EntityModel<TData>>(
      SendDataServiceParameterModel<TData> parameterModel) async {
    final client = http.Client();
    try {
      final response = await client
          .post(getUri(parameterModel),
              headers: {...baseHeader, ...?parameterModel.header},
              body: jsonEncode(parameterModel.body.toJson()))
          .timeout(parameterModel.timeoutDuration);

      return response.statusCode == kHttpStatusOK
          ? Result.success(message: kInfoMessage.sendDataSuccess)
          : DataResult.error(message: kInfoMessage.sendDataError);
    } catch (exception) {
      return DataResult.error(message: exception.toString());
    } finally {
      client.close();
    }
  }
}
