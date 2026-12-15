import 'package:example/models/my_store_model.dart';
import 'package:example/models/my_version_response_model.dart';
import 'package:example/services/my_version_convert_manager.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Uses the supplied bundle id for the Turkish App Store', () {
    final store = MyStoreModel(appId: 'com.example.app');
    expect(store.versionQuery, 'bundleId=com.example.app&country=tr');
  });

  test('Reads the version from an App Store lookup response', () {
    const link = 'https://apps.apple.com/tr/app/focus/id1531322770';
    final response = MyVersionResponseModel.fromResponse(
      '{"results":[{"version":"3.0.14","trackViewUrl":"$link"}]}',
    );
    expect(MyVersionConvertManager().convert(response).data, '3.0.14');
    expect(response.updateLink, link);
  });

  test('Returns an error for malformed store data', () {
    final response = MyVersionResponseModel.fromResponse('<html>');
    expect(MyVersionConvertManager().convert(response).isSuccess, isFalse);
  });

  test('Returns an error when the store has no matching app', () {
    final response = MyVersionResponseModel.fromResponse('{"results":[]}');
    expect(MyVersionConvertManager().convert(response).isSuccess, isFalse);
  });
}
