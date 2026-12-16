import 'package:flutter_test/flutter_test.dart';
import 'package:version_comparator/version_comparator.dart';

void main() {
  group('VersionResponseModel.isAppVersionOld', () {
    for (final (local, store, expected) in [
      ('1.0.0-rc.2', '1.0.0-rc.10', true),
      ('1.0.0-rc.10', '1.0.0-rc.2', false),
      ('1.0.0-beta', '1.0.0-beta.1', true),
      ('1.0.0-beta.1', '1.0.0-beta', false),
      ('1.0.0-1', '1.0.0-alpha', true),
      ('1.0.0-alpha', '1.0.0-1', false),
      ('1.0.0-rc', '1.0.0', true),
      ('1.0.0', '1.0.0-rc', false),
      ('1.0.0', '1.0.1-beta', true),
      ('1.0.0+1', '1.0.0+2', false),
      ('1.0.0', '1.0.0+2', false),
      ('1.0.0-beta+2', '1.0.0-beta+1', false),
      ('1.0.0+10', '1.0.1+1', true),
      ('1.0.10', '1.1.0', true),
      ('1.0.25', '1.1.0', true),
      ('1.10.0', '2.0.0', true),
      ('2.0.0', '1.99.0', false),
      ('1.1.0', '1.0.25', false),
      ('1', '1.0.0', false),
      ('1.2', '1.2.0', false),
      ('1.2', '1.2.1', true),
      ('1.3', '1.2.99', false),
      ('16.9.2.300', '16.9.3.0', true),
      ('16.9.2.300', '16.9.2.301', true),
      ('1.0.0.0', '1.0.0', false),
      (' 01.02.003 ', '1.2.3', false),
      ('1.99999999999999999999', '1.100000000000000000000', true),
    ]) {
      test('local "$local", store "$store" expects $expected', () {
        final response = VersionResponseModel(
          localVersion: local,
          storeVersion: store,
          updateLink: '',
        );
        expect(response.isAppVersionOld, expected);
      });
    }
  });

  test('Orders pre-releases and the stable release in both directions', () {
    const versions = [
      '1.0.0-alpha',
      '1.0.0-alpha.1',
      '1.0.0-alpha.beta',
      '1.0.0-beta',
      '1.0.0-beta.2',
      '1.0.0-beta.11',
      '1.0.0-rc.1',
      '1.0.0',
    ];
    final comparator = MockComparator();
    for (var i = 0; i < versions.length; i++) {
      for (var j = 0; j < versions.length; j++) {
        expect(
          comparator.isCurrentVersionOld(
            currentVersion: versions[i],
            storeVersion: versions[j],
          ),
          i < j,
          reason: 'local ${versions[i]}, store ${versions[j]}',
        );
      }
    }
  });

  test('Uses defaultValue only for missing numeric components', () {
    final comparator = MockComparator();
    expect(
      comparator.isCurrentVersionOld(
        currentVersion: '1.2',
        storeVersion: '1.2.1',
        defaultValue: 1,
      ),
      isFalse,
    );
  });

  group('Unrecognized versions do not trigger updates', () {
    for (final version in [
      '',
      '  ',
      '1..2',
      '.1',
      '1.',
      '1.0.0-',
      '1.0.0+',
      '1.0.0-a..b',
      '1.0.0+1+2',
      '1 2.0',
      'Varies with device',
      '2.0.33a',
    ]) {
      test('invalid version "$version"', () {
        final comparator = MockComparator();
        expect(
            comparator.isCurrentVersionOld(
                currentVersion: version, storeVersion: '2.0.0'),
            isFalse);
        expect(
            comparator.isCurrentVersionOld(
                currentVersion: '1.0.0', storeVersion: version),
            isFalse);
      });
    }
  });

  test(
    'old app version (1.0.0) and up to date store version (1.0.20) compare test',
    () {
      final mockCompareMixin = MockComparator();
      const currentVersion = '1.0.0';
      const storeVersion = '1.0.20';

      expect(
          mockCompareMixin.isCurrentVersionOld(
              currentVersion: currentVersion, storeVersion: storeVersion),
          true);
    },
  );

  test(
    'equals app version and store version (1.0.0) compare test',
    () {
      final mockCompareMixin = MockComparator();
      const currentVersion = '1.0.0';
      const storeVersion = '1.0.0';

      expect(
          mockCompareMixin.isCurrentVersionOld(
              currentVersion: currentVersion, storeVersion: storeVersion),
          false);
    },
  );

  test(
    'higher app version (1.0.20) and old store version (1.0.0) compare test',
    () {
      final mockCompareMixin = MockComparator();
      const currentVersion = '1.0.20';
      const storeVersion = '1.0.0';

      expect(
          mockCompareMixin.isCurrentVersionOld(
              currentVersion: currentVersion, storeVersion: storeVersion),
          false);
    },
  );

  test(
    'old app version (1.0.0-abc) and up to date store version (1.0.20-abc) compare test',
    () {
      final mockCompareMixin = MockComparator();
      const currentVersion = '1.0.0-abc';
      const storeVersion = '1.0.20-abc';

      expect(
          mockCompareMixin.isCurrentVersionOld(
              currentVersion: currentVersion, storeVersion: storeVersion),
          true);
    },
  );

  test(
    'equals app version and store version (1.0.0-abc) compare test',
    () {
      final mockCompareMixin = MockComparator();
      const currentVersion = '1.0.0-abc';
      const storeVersion = '1.0.0-abc';

      expect(
          mockCompareMixin.isCurrentVersionOld(
              currentVersion: currentVersion, storeVersion: storeVersion),
          false);
    },
  );

  test(
    'higher app version (1.0.20-abc) and old store version (1.0.0-abc) compare test',
    () {
      final mockCompareMixin = MockComparator();
      const currentVersion = '1.0.20-abc';
      const storeVersion = '1.0.0-abc';

      expect(
          mockCompareMixin.isCurrentVersionOld(
              currentVersion: currentVersion, storeVersion: storeVersion),
          false);
    },
  );
}

class MockComparator with VersionCompareMixin {}
