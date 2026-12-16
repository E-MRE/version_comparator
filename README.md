<p align="center">
  <img src="assets/version_comparator.png" alt="Version Comparator" width="112">
</p>

# Version Comparator

Compare the installed version of a Flutter app with **Google Play**, the **App Store**, **AppGallery**, or your own **custom release endpoint**. Show a Material dialog, render a full update page, or evaluate versions headlessly in Dart.

[![pub package](https://img.shields.io/pub/v/version_comparator.svg)](https://pub.dev/packages/version_comparator)
[![Flutter](https://img.shields.io/badge/Flutter-3.22%2B-02569B)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-3.4.1%2B-0175C2)](https://dart.dev/)
[![License](https://img.shields.io/pub/license/version_comparator.svg)](LICENSE)

<p align="center">
  <img src="assets/example.png" alt="Example comparing versions 1.0.0 and 1.0.1" width="260">
  <img src="assets/dialog.png" alt="Optional update with skip, reminder and update actions" width="260">
</p>

## Quick start

```sh
flutter pub add version_comparator
```

Wrap a page **below** your app's `Navigator`. The view checks once when mounted.

```dart
import 'package:flutter/material.dart';
import 'package:version_comparator/version_comparator.dart';

Widget checkAtStartup(Widget home) {
  return AppVersionComparatorView.alertDialog(
    huaweiId: 'C123456789',
    child: home,
  );
}
```

Omit `huaweiId` if you do not distribute on AppGallery. See the [example app](example/README.md) for an offline demo and live Apple lookup.

## Ways to use it

| Mode | Best for | Behavior |
| --- | --- | --- |
| `AppVersionComparatorView.alertDialog` | Most mobile apps | Overlay progress indicator + Material update/error dialogs |
| `AppVersionComparatorView.widget` | Full-screen update gates | Replaces `child` using `outOfDateVersionPageBuilder` & `errorPageBuilder` |
| `AppVersionComparatorView(...)` | Mixed page/dialog flows | Configurable `loadingType`; uses page builders first, falls back to dialogs |
| `CustomVersionComparatorView` (`.alertDialog` / `.widget` / default) | Custom APIs & Web/Desktop | Same UI modes driven by your own `onVersionCompareCallback` |
| `VersionComparator.instance` | Full control / BLoC / Riverpod | Headless `versionCompare` & `customCompare` returning `DataResult<VersionResponseModel>` |

Full-page example using `.widget`:

```dart
AppVersionComparatorView.widget(
  huaweiId: 'C123456789',
  outOfDateVersionPageBuilder: (context, message, data) => Scaffold(
    body: Center(
      child: FilledButton(
        onPressed: () =>
            VersionComparator.instance.launchStoreLink(data.updateLink),
        child: Text('Update to ${data.storeVersion}'),
      ),
    ),
  ),
  errorPageBuilder: (context, message) =>
      Scaffold(body: Center(child: Text(message))),
  child: home,
);
```

See [UI Customization](doc/ui-customization.md) and the [API Parameter Reference](doc/api-parameters.md) for all view options.

## Platform support

| Platform | Automatic lookup | Storefront selection |
| --- | --- | --- |
| Android | Google Play via installed package name or `androidId` | `countryCode: 'TR'` sends `gl=TR` |
| Huawei Android | AppGallery via required `huaweiId` | Default region |
| iOS | App Store via bundle ID or `iosId` | `countryCode: 'TR'` sends `country=tr` |
| Web (JS & Wasm), macOS, Windows, Linux | Use [`customCompare`](#custom-endpoints--networking) | Configured in your query |

- App Store lookups append an hourly `_cb` query parameter to bypass stale store caches without affecting the local `VersionPolicy` cache key.
- Google Play lookups parse store HTML, so storefront layout changes can affect extraction.
- On Android, declare Internet permission and HTTPS `<queries>` for `url_launcher` (see the [example manifest](example/android/app/src/main/AndroidManifest.xml)).

## Update policy & caching

```dart
final policy = VersionPolicy(
  scope: 'com.example.reader.prod.tr',
  minimumSupportedVersion: '1.4.0',
  cacheDuration: const Duration(hours: 6),
  remindLaterDuration: const Duration(days: 1),
  allowSkipVersion: true,
);

Widget reader(Widget home) => AppVersionComparatorView.alertDialog(
  countryCode: 'TR',
  huaweiId: 'C123456789',
  policy: policy,
  child: home,
);
```

| Installed | Minimum | Store | Result |
| --- | --- | --- | --- |
| `1.3.0` | `1.4.0` | `1.5.0` | Required update (overrides skips/reminders; blocks barrier & system back) |
| `1.4.0` | `1.4.0` | `1.5.0` | Optional update (respects remind-later & skip choices) |
| `1.5.0` | `1.4.0` | `1.5.0` | No prompt |
| `1.2.0` | `1.4.0` | `1.3.0` | Optional until the store offers at least the minimum |

- **Independent options:** Enable only what you need. Pass `manual: true` on a view (or `forceRefresh: true` in code) to bypass cache and saved suppression; reset with `policy.clearChoice()` or `policy.clearCache()`.
- **Persistence & testability:** Persists via `SharedPreferencesAsync` (`PreferencesVersionStorage`). Pass `MemoryVersionStorage()` for session/test storage, implement `VersionStorage` for a custom backend, and optionally configure `remindLaterLabel`, `skipLabel`, `onStorageError`, and `clock`.

Full details in [Update Policy & Caching](doc/policy-and-caching.md).

## Headless usage

```dart
final result = await VersionComparator.instance.versionCompare(
  policy: policy,
  countryCode: 'TR',
  huaweiId: 'C123456789',
  customLocalVersion: null, // optional override for one check
  forceRefresh: true,
);

final data = result.data;
if (result.isSuccess && data != null) {
  final decision = await policy.evaluate(data, manual: true);
  if (decision == UpdateDecision.required ||
      decision == UpdateDecision.optional) {
    debugPrint('${data.storeVersion} -> ${data.updateLink}');
  }
}
```

## Custom endpoints & networking

```dart
final result = await VersionComparator.instance.customCompare(
  localVersion: '2.0.0',
  policy: policy,
  store: const CustomStoreModel(
    appId: 'reader',
    storeUrl: 'https://example.org/releases',
    versionQuery: 'channel=stable',
  ),
  customHeader: {'Authorization': 'Bearer <token>'},
  onConvertVersion: (body) => jsonDecode(body)['version'] as String?,
  customUpdateLink: (body) => jsonDecode(body)['url'] as String?,
);
```

- **Custom transport:** Pass `dataService` with a `RemoteDataService` implementation (or a subclass of `HttpRemoteDataManager`) to plug in Dio, custom timeouts, or default headers.
- **Auth headers & Web CORS:** Requests with `customHeader` automatically bypass caching. On web, allow your origin and CORS preflight requests on the server.

Full details in [Custom Endpoints & Networking](doc/custom-endpoints-and-networking.md).

## States, UI & localization

Observe all check transitions via `onStateChanged`:

| State | Payload | Meaning |
| --- | --- | --- |
| `VersionComparatorInitialState` | — | View mounted, lookup not started |
| `VersionComparatorLoadingState` | — | Lookup or policy check in progress |
| `VersionComparatorSuccessState` | `data` | App is up to date |
| `VersionComparatorErrorState` | `message`, `isOldVersionError`, `data` | Lookup error or update found |
| `VersionComparatorSuppressedState` | `data`, `decision` | Optional update hidden (`skipped` / `deferred`) |

- **Dialogs & loaders:** Customize only the dialog body with `outOfDateVersionDialogContentBuilder` / `invalidVersionDialogContentBuilder`, tweak loaders (`loadingType`, `loadingWidget`, `loadingText`, `isChildExpandedInStack`), replace the dialog layer via `versionDialogService` / `getInstanceByDialogService`, or trigger an immediate dialog with `showSimpleVersionDialog`.
- **Messages:** Extend `ComparatorInfoMessage` / `ComparatorErrorMessage` (optionally with `VersionPolicyInfoMessage` / `VersionPolicyErrorMessage`) and register with `setInfoMessages` / `setErrorMessages`.

Full details in [UI Customization, States & Localization](doc/ui-customization.md).

## Version ordering

Numeric components compare left to right with arbitrary precision (`1.0.10 < 1.1.0`, `1.2 == 1.2.0`). Prereleases sort before stable releases (`1.0.0-rc.2 < 1.0.0-rc.10 < 1.0.0`). `+build` metadata is ignored, and unrecognized inputs (such as `2.0.33a` or empty strings) return `false`. Mix in `VersionCompareMixin` if you only need standalone version comparison.

## Documentation

- [UI Customization, States & Localization](doc/ui-customization.md)
- [Update Policy, Caching & Persistence](doc/policy-and-caching.md)
- [Custom Endpoints, Networking & Standalone Comparison](doc/custom-endpoints-and-networking.md)
- [Public API Parameter Reference](doc/api-parameters.md)
- [Example App](example/README.md) · [Changelog](CHANGELOG.md)
