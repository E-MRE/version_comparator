## 2.0.0 (2026-12-16)

* **Breaking:** Require Flutter 3.22 and Dart 3.4.1 or newer (the example uses Flutter 3.41 and Dart 3.11).
* **Breaking:** Compare numeric components and prereleases in order. Build metadata is ignored and unrecognized or empty inputs return `false` instead of triggering an update.
* **Breaking:** Mark exported leaf models, store models, state classes, widgets, `VersionComparator`, `RegExpHelper`, `VersionPolicy`, and `PreferencesVersionStorage` as `final class`.
* Add Wasm-compatible conditional exports for platform detection and package metadata lookups.
* Select a Google Play or App Store country (`countryCode`) and rotate App Store lookup requests hourly without invalidating the local cache key.
* Add `VersionPolicy` with `minimumSupportedVersion`, `cacheDuration`, `remindLaterDuration`, `allowSkipVersion`, `SharedPreferencesAsync` persistence, `MemoryVersionStorage`, and custom `VersionStorage`.
* Fix store parsing, HTTP client cleanup, local version overrides, concurrent lookups, and required dialog dismissal (`PopScope`).
* Export `CustomStoreModel`, add `const` constructors across eligible models and stateless services, and document custom lookups for web and desktop.
* Refresh the example app, brand logo, README, and `doc/` reference guides.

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
