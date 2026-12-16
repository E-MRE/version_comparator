import 'service_parameter_model.dart';

final class GetDataServiceParameterModel extends ServiceParameterModel {
  final String? query;

  const GetDataServiceParameterModel({
    required super.url,
    this.query,
    super.timeout,
    super.header,
  });

  @override
  String getUrl() {
    return query?.isEmpty ?? true ? url : '$url?$query';
  }
}
