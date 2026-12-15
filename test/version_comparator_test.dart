import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:version_comparator/version_comparator.dart';

void main() {
  const bundle = 'com.example.app';
  const link = 'https://example.org/update';
  for (final (store, query) in [
    (AndroidStoreModel(bundle), 'id=$bundle'),
    (IosStoreModel(bundle), 'bundleId=$bundle'),
    (HuaweiStoreModel('C123'), 'method=internal.getTabDetail&uri=app%7CC123'),
  ]) {
    test('customCompare uses the supplied callbacks for ${store.runtimeType}',
        () async {
      final headers =
          store is HuaweiStoreModel ? {'Interface-Code': 'sample_123'} : null;
      final result = await http.runWithClient(
        () => VersionComparator.instance.customCompare(
          localVersion: '1.2.3',
          store: store,
          customHeader: headers,
          customUpdateLink: (body) => jsonDecode(body)['link'],
          onConvertVersion: (body) => jsonDecode(body)['version'],
        ),
        () => MockClient((request) async {
          expect(request.url.query, query);
          if (headers != null) {
            expect(request.headers['interface-code'], 'sample_123');
          }
          return http.Response('{"version":"1.2.3","link":"$link"}', 200);
        }),
      );
      expect(result.isSuccess, isTrue, reason: result.message);
      expect(result.data?.storeVersion, '1.2.3');
      expect(result.data?.updateLink, link);
      expect(result.data?.isAppVersionOld, isFalse);
    });
  }
}
