import 'package:flutter_test/flutter_test.dart';
import 'package:version_comparator/src/utils/constants/constants.dart';
import 'package:version_comparator/version_comparator.dart';

class _Info extends ComparatorInfoMessage with VersionPolicyInfoMessage {
  @override
  String get versionDialogRemindLaterAction => 'Daha sonra';

  @override
  String get versionDialogSkipAction => 'Bu sürümü atla';
}

class _Errors extends ComparatorErrorMessage with VersionPolicyErrorMessage {
  @override
  String get invalidPolicyDuration => 'Süre geçersiz';

  @override
  String get invalidStoreCountry => 'Ülke kodu geçersiz';

  @override
  String get remindersDisabled => 'Erteleme kapalı';

  @override
  String get skippingDisabled => 'Atlama kapalı';
}

void main() {
  setUp(() {
    final ComparatorInfoMessage? info = AppConstants.comparatorInfoMessage;
    final ComparatorErrorMessage? errors = AppConstants.comparatorErrorMessage;
    addTearDown(() {
      AppConstants.comparatorInfoMessage = info;
      AppConstants.comparatorErrorMessage = errors;
    });
    VersionComparator.instance
      ..setInfoMessages(_Info())
      ..setErrorMessages(_Errors());
  });

  test('Policy defaults follow shared messages and support local overrides',
      () {
    final VersionPolicy policy = VersionPolicy(scope: 'demo');
    expect(policy.remindLaterLabel, 'Daha sonra');
    expect(policy.skipLabel, 'Bu sürümü atla');
    final VersionPolicy custom = VersionPolicy(
        scope: 'demo', skipLabel: 'Skip', remindLaterLabel: 'Later');
    expect(custom.skipLabel, 'Skip');
    expect(custom.remindLaterLabel, 'Later');
  });

  test('Invalid configuration uses shared error messages', () {
    expect(
        () => AndroidStoreModel('demo', countryCode: 'bad'),
        throwsA(isA<ArgumentError>()
            .having((e) => e.message, 'message', 'Ülke kodu geçersiz')));
    expect(
        () => VersionPolicy(scope: 'demo', cacheDuration: Duration.zero),
        throwsA(isA<ArgumentError>()
            .having((e) => e.message, 'message', 'Süre geçersiz')));
  });

  test('Disabled actions use shared error messages', () {
    final VersionPolicy policy = VersionPolicy(scope: 'demo');
    final VersionResponseModel data = VersionResponseModel(
        localVersion: '1',
        storeVersion: '2',
        updateLink: 'https://example.org');
    expect(
        () => policy.skip(data),
        throwsA(isA<StateError>()
            .having((e) => e.message, 'message', 'Atlama kapalı')));
    expect(
        () => policy.remindLater(data),
        throwsA(isA<StateError>()
            .having((e) => e.message, 'message', 'Erteleme kapalı')));
  });
}
