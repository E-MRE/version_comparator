<p align="center">
  <img src="assets/version_comparator.png" alt="Version Comparator" width="112">
</p>

# Version Comparator

Compare the installed version of a Flutter app with Google Play, the App Store, AppGallery or your own release endpoint. Read the result in Dart, show a Material dialog or build an update page.

[![pub package](https://img.shields.io/pub/v/version_comparator.svg)](https://pub.dev/packages/version_comparator)
[![Flutter](https://img.shields.io/badge/Flutter-3.22%2B-02569B)](https://flutter.dev/)
[![License](https://img.shields.io/pub/license/version_comparator.svg)](LICENSE)

<p align="center">
  <img src="assets/example.png" alt="Example comparing versions 1.0.0 and 1.0.1" width="260">
  <img src="assets/dialog.png" alt="Optional update with skip, reminder and update actions" width="260">
</p>

## Quick start

```sh
flutter pub add version_comparator
```

Wrap a page **below** your app's navigator. The view checks once when mounted.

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

Replace the example AppGallery ID with your own. Omit it if you do not target Huawei devices. The [example app](example/README.md) includes an offline preview.

## Platform support

| Platform | Automatic lookup | Storefront selection |
| --- | --- | --- |
| Android | Google Play using the installed package name or `androidId` | `countryCode: 'TR'` sends `gl=TR` |
| Huawei Android | AppGallery using the required `huaweiId` | Default region |
| iOS | App Store using the bundle ID or `iosId` | `countryCode: 'TR'` sends `country=tr` |
| Web, macOS, Windows, Linux | Use [a custom endpoint](#custom-endpoints) | Set the query yourself |

Custom lookups work on mobile too. Automatic lookups return an error on unsupported platforms. `versionCompareWithHuawei` requires a Huawei ID and still selects the store based on the device.

Use a two-letter country code. Omit it to keep the store default. Storefront results can vary with rollout, region and availability. Play lookups parse HTML, so a store page change can break extraction.

On Android, include the Internet permission and make HTTPS handlers visible to the URL launcher. See the [example manifest](example/android/app/src/main/AndroidManifest.xml). Check store links on your target devices before shipping.

## Update policy

These options are available on the development branch. Check the [changelog](CHANGELOG.md) before using them with a published release.

```dart
import 'package:flutter/material.dart';
import 'package:version_comparator/version_comparator.dart';

final policy = VersionPolicy(
  scope: 'com.example.reader.production.tr',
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

All options are independent. Without a policy the package checks the store on each call and saves no choices.

| Installed | Minimum | Store | What happens |
| --- | --- | --- | --- |
| 1.3.0 | 1.4.0 | 1.5.0 | Required update, even after a previous skip |
| 1.4.0 | 1.4.0 | 1.5.0 | Optional update, subject to saved choices |
| 1.5.0 | 1.4.0 | 1.5.0 | No prompt |
| 1.2.0 | 1.4.0 | 1.3.0 | Optional while the store cannot provide the minimum |

A minimum is supplied by your app, for example from remote configuration. The store only supplies its available version. Set `isUpdateRequired: true` on a view to require **every** recognized update. Required dialogs block barrier taps and system back. They stay open after launching the store. A required dialog depends on a successful lookup. Handle lookup errors explicitly if your app needs a stricter access policy.

- **Remind me later** replaces Cancel and hides that release until the next check after the deadline. It schedules no notification.
- **Skip this version** hides only that release. A newer release can prompt as soon as the next lookup discovers it.
- **Manual checks** use `manual: true` on a newly mounted automatic view to bypass the cache and saved choices. A custom callback must also request fresh data.
- **Reset** with `await policy.clearChoice()` or `await policy.clearCache()`. These operations are independent.

### Persistence and caching

Use a stable, distinct `scope` for each app, account, market and release channel. Each scope holds one choice and one cached release. The cache checks the source, app ID, endpoint and query. A cache hit reuses the remote version and update URL and compares them with the current local version. An expired record, a cached version below the configured minimum or `forceRefresh: true` triggers another lookup. A failed check never replaces the last successful record.

Preferences persist through `SharedPreferencesAsync`. Only cache public update URLs. Do not put credentials in a URL or scope. Custom requests with headers bypass caching. For session-only storage, pass a shared `MemoryVersionStorage()` instance. Implement `VersionStorage` to provide your own backend. Read and write failures call `onStorageError` when supplied and leave checks usable. Explicit clear operations propagate storage errors.

## Compare without a widget

```dart
import 'package:flutter/foundation.dart';
import 'package:version_comparator/version_comparator.dart';

Future<void> check(VersionPolicy policy) async {
  final result = await VersionComparator.instance.versionCompare(
    policy: policy,
    countryCode: 'TR',
    huaweiId: 'C123456789',
    forceRefresh: true,
  );
  final data = result.data;
  if (result.isNotSuccess || data == null) {
    debugPrint(result.message);
    return;
  }
  final decision = await policy.evaluate(data, manual: true);
  if (decision == UpdateDecision.required ||
      decision == UpdateDecision.optional) {
    debugPrint('${data.storeVersion} at ${data.updateLink}');
  }
}
```

Use `customLocalVersion` to override the installed version for one check. A raw lookup never shows a dialog. Use `data.isAppVersionOld` for a simple comparison, or `policy.evaluate(data)` for the presentation decision. Custom buttons can call `policy.skip(data)` or `policy.remindLater(data)` when enabled. The shared comparator exposes the most recently selected service. Use the returned result for each concurrent request.

## Custom endpoints

For a response such as `{"version":"2.1.0","url":"https://example.org/download"}`, provide two parsers. The update URL defaults to the request URL. On the web, configure the server to allow your origin and any required CORS preflight requests.

```dart
import 'dart:convert';
import 'package:version_comparator/version_comparator.dart';

Future<DataResult<VersionResponseModel>> fetchRelease(
  VersionPolicy policy, {
  bool manual = false,
}) {
  return VersionComparator.instance.customCompare(
    localVersion: '2.0.0',
    policy: policy,
    forceRefresh: manual,
    store: CustomStoreModel(
      appId: 'reader',
      storeUrl: 'https://example.org/releases',
      versionQuery: 'channel=stable',
    ),
    onConvertVersion: (body) => jsonDecode(body)['version'] as String?,
    customUpdateLink: (body) => jsonDecode(body)['url'] as String?,
  );
}
```

Validate untrusted JSON in your parsers and return null for a missing version. Exceptions from custom callbacks propagate. For a complete parsing example see [MyVersionResponseModel](example/lib/models/my_version_response_model.dart).

## Customize the UI

- Use `CustomVersionComparatorView.alertDialog` with `onVersionCompareCallback: () => fetchRelease(policy)` and the same `policy` for presentation.
- Use `.widget` with `errorPageBuilder` and `outOfDateVersionPageBuilder` for full pages. A supplied page takes precedence over a dialog.
- Observe `onStateChanged` for `VersionComparatorSuppressedState` when a saved choice hides an optional update.
- Supply `versionDialogService` for custom presentation, or call `VersionComparator.instance.showSimpleVersionDialog(context, data)` to show an immediate prompt without consulting saved choices.
- Override [ComparatorInfoMessage](example/lib/models/custom_info_message.dart) and [ComparatorErrorMessage](example/lib/models/custom_error_message.dart) through `setInfoMessages` and `setErrorMessages`. These settings are shared.
- For shared update action labels, extend `ComparatorInfoMessage` with `VersionPolicyInfoMessage` and override `versionDialogSkipAction` and `versionDialogRemindLaterAction`. Explicit `skipLabel` and `remindLaterLabel` values on a policy take precedence.
- For policy and storefront validation errors, extend `ComparatorErrorMessage` with `VersionPolicyErrorMessage`. Register the messages with the same `setErrorMessages` method.

## Version ordering

Numeric components are compared left to right. Missing components default to zero, so `1.0` equals `1.0.0`. Prereleases sort before the corresponding stable release. Build metadata does not affect ordering, skips or reminders. Unrecognized input such as `2.0.33a` does not trigger an update. A false comparison alone does not prove that both inputs were valid.
