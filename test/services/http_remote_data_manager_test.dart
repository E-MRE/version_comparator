import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:version_comparator/src/models/parameters/get_data_service_parameter_model.dart';
import 'package:version_comparator/src/models/parameters/send_data_service_parameter_model.dart';
import 'package:version_comparator/version_comparator.dart';

class _Client extends MockClient {
  _Client(super.handler);
  int closes = 0;

  @override
  void close() {
    closes++;
    super.close();
  }
}

void main() {
  const url = 'https://example.org/version';

  test('POST sends the entity as JSON and closes the client', () async {
    late http.Request request;
    final client = _Client((value) async {
      request = value;
      return http.Response('', 200);
    });
    final result = await http.runWithClient(
      () => HttpRemoteDataManager().sendData(SendDataServiceParameterModel(
        url: url,
        body: EmptyEntityModel.fromResponse('sürüm'),
      )),
      () => client,
    );
    expect(result.isSuccess, isTrue);
    expect(request.method, 'POST');
    expect(request.headers['content-type'], contains('application/json'));
    expect(jsonDecode(utf8.decode(request.bodyBytes)), {'data': 'sürüm'});
    expect(client.closes, 1);
  });

  test('A manager can be reused and closes each GET client', () async {
    final clients = <_Client>[];
    await http.runWithClient(() async {
      final manager = HttpRemoteDataManager();
      for (final status in [200, 404]) {
        final result = await manager.getData(GetDataServiceParameterModel(
          url: url,
          query: 'status=$status',
        ));
        expect(result.isSuccess, status == 200);
        if (status == 200) expect(result.data, 'ok');
      }
    }, () {
      final client = _Client((request) async => http.Response(
          'ok', int.parse(request.url.queryParameters['status']!)));
      clients.add(client);
      return client;
    });
    expect(clients.map((c) => c.closes), [1, 1]);
  });

  for (final method in ['GET', 'POST']) {
    test('$method timeout returns an error and closes the client', () async {
      final client = _Client((_) => Completer<http.Response>().future);
      final result = await http.runWithClient(() async {
        final manager = HttpRemoteDataManager();
        if (method == 'GET') {
          return manager
              .getData(GetDataServiceParameterModel(url: url, timeout: 5));
        }
        return manager.sendData(SendDataServiceParameterModel(
          url: url,
          timeout: 5,
          body: EmptyEntityModel.empty(),
        ));
      }, () => client);
      expect(result.isNotSuccess, isTrue);
      expect(result.message, contains('TimeoutException'));
      expect(client.closes, 1);
    });
  }
}
