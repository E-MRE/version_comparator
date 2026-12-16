# Custom Endpoints, Networking & Standalone Comparison

Use `customCompare` on Web, macOS, Windows, Linux, or when mobile apps check a private release API instead of public app stores.

## Custom endpoint with headers and policy

```dart
import 'dart:convert';
import 'package:version_comparator/version_comparator.dart';

Future<DataResult<VersionResponseModel>> checkCustomApi({
  required VersionPolicy policy,
  bool manual = false,
}) {
  return VersionComparator.instance.customCompare(
    localVersion: '2.0.0',
    policy: policy,
    forceRefresh: manual,
    store: const CustomStoreModel(
      appId: 'reader',
      storeUrl: 'https://example.org/releases',
      versionQuery: 'channel=stable',
    ),
    customHeader: {'Authorization': 'Bearer <token>'},
    onConvertVersion: (body) => jsonDecode(body)['version'] as String?,
    customUpdateLink: (body) => jsonDecode(body)['url'] as String?,
  );
}
```

- When `customUpdateLink` is omitted or returns `null`, `updateLink` defaults to the request URL.
- Passing `customHeader` automatically bypasses `VersionPolicy` caching so authenticated responses are never shared or cached.
- On the web, configure your server to allow your origin and CORS preflight (`OPTIONS`) requests if custom headers are sent.
- Validate untrusted JSON inside `onConvertVersion` and return `null` when a version cannot be extracted.

## Connecting `customCompare` to a Flutter view

```dart
CustomVersionComparatorView.alertDialog(
  policy: policy,
  onVersionCompareCallback: () => checkCustomApi(policy: policy),
  child: home,
);
```

## Custom HTTP client (`RemoteDataService`)

Pass `dataService` to `versionCompare`, `customCompare`, or `AppVersionComparatorView` to plug in your own transport (for example Dio, retry middleware, or custom default headers):

- **Extend `HttpRemoteDataManager`** to keep built-in `http.Client` GET/POST/timeout/cleanup behavior and override `baseHeader` or `getUri`.
- **Extend `RemoteDataService`** to replace the transport completely (`getData` / `sendData`).
- **Extend `AndroidVersionConvertManager`, `IosVersionConvertManager`, or `CustomVersionCompareManager`** if you want to layer fallback parsing on top of the default store converters.

For a full typed `EntityModel` + `VersionConvertService` + `BaseStoreModel` example, see [example/lib/models/my_store_model.dart](../example/lib/models/my_store_model.dart), [example/lib/models/my_version_response_model.dart](../example/lib/models/my_version_response_model.dart), and [example/lib/services/my_version_convert_manager.dart](../example/lib/services/my_version_convert_manager.dart).

## Standalone version comparison (`VersionCompareMixin`)

If you already have two version strings and only want the package's ordering rules, mix in `VersionCompareMixin`:

```dart
final class ReleaseChecker with VersionCompareMixin {
  bool needsUpdate(String installed, String latest) {
    return isCurrentVersionOld(
      currentVersion: installed,
      storeVersion: latest,
    );
  }
}
```

- Numeric components compare left to right with arbitrary precision (`1.0.10 < 1.1.0`, `2.0.0 > 1.99.0`).
- Missing trailing numeric components default to `defaultValue` (default `0`), so `1.2` equals `1.2.0`.
- Prereleases follow SemVer precedence (`1.0.0-rc.2 < 1.0.0-rc.10 < 1.0.0`).
- `+build` metadata is ignored. Unrecognized or empty strings return `false`.
