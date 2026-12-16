## Unreleased

* Select a Google Play or App Store country and configure minimum supported versions.
* Cache successful store checks, postpone optional prompts or skip a release with VersionPolicy.
* Persist choices with shared_preferences or supply a custom VersionStorage.
* Compare numeric components and prereleases in order. Build metadata is ignored and invalid inputs no longer trigger an update.
* Fix store parsing, HTTP client cleanup, local version overrides, concurrent lookups and dialog dismissal.
* Export CustomStoreModel and document custom lookups for web and desktop.
* Require Flutter 3.22 and Dart 3.4.1 or newer. The example uses Flutter 3.41 and Dart 3.11.
* Refresh the example, logo and API documentation.

## 1.0.23 (2025-02-04)

* Reorganized platform decision logic 
* Added web support
* Updated constants and error messages

## 1.0.22 (2025-02-04)

* Depended packages upgraded.

## 1.0.21 (2024-06-07)

* Flutter version upgraded to last version.
* Depended packages version upgraded.

## 1.0.2 (2023-07-10)

* [Interface Code] error fixed for Huawei version compare.
* Wrong version comparator url fixed for Huawei.

## 1.0.1 (2023-06-11)

* Flutter version upgraded to 3.10
* Package versions upgraded to latest.

## 1.0.0 (2023-02-28)

* Readme file upgraded.
* Optional app id added.
* Some functions names are changed.
* Added a lot of example to the main.dart

## 0.0.1 (2023-02-24)

* Initial open source release.
* Platform specific (Android, iOS, Huawei) version comparator feature added.
* Custom version comparator feature added.
* PlatformSpecificVersionComparatorView widget added.
* CustomVersionComparatorView widget added.
