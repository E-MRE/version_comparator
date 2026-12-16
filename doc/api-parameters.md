# Public API Parameter Reference

One-line reference for the main public entry points.

## `AppVersionComparatorView` & `CustomVersionComparatorView`

Available constructors: default, `.alertDialog`, and `.widget`.

| Parameter | Description |
| --- | --- |
| `child` | App widget shown when no replacement page is active. |
| `onVersionCompareCallback` | (`CustomVersionComparatorView`) Async function returning `DataResult<VersionResponseModel>`. |
| `androidId` / `iosId` / `huaweiId` | (`AppVersionComparatorView`) Optional Play/App Store IDs (defaults to installed package/bundle ID) and required AppGallery ID for Huawei devices. |
| `countryCode` | (`AppVersionComparatorView`) Two-letter storefront code for Play (`gl`) and App Store (`country`). |
| `customLocalVersion` | (`AppVersionComparatorView`) Overrides the installed version for this check. |
| `dataService` | (`AppVersionComparatorView`) Custom `RemoteDataService` transport. |
| `policy` | Optional `VersionPolicy` for minimum version, caching, reminders, and skips. |
| `manual` | When `true`, bypasses cache and saved suppression for a user-triggered check. |
| `versionDialogService` | Custom `VersionDialogService` for this view (defaults to `VersionComparator.instance.dialogService`). |
| `outOfDateVersionPageBuilder` | Builds a full page when an update is available (takes precedence over dialogs). |
| `errorPageBuilder` | Builds a full page when a lookup fails (takes precedence over dialogs). |
| `outOfDateVersionDialogContentBuilder` | Replaces only the update dialog body while keeping default actions. |
| `invalidVersionDialogContentBuilder` | Replaces the lookup-error dialog content. |
| `loadingType` | `CheckVersionLoadingType.widget` (inline) or `CheckVersionLoadingType.alertDialog` (overlay). |
| `loadingWidget` | Custom widget replacing the default `CircularProgressIndicator`. |
| `loadingText` | Custom text shown below the loading indicator. |
| `isLoadingTextVisible` | Shows or hides the loading text (default `true`). |
| `loadingWidgetSize` | Side length of the loading indicator (default `40`). |
| `spaceAroundChild` | Vertical spacing inside the default loading layout (default `16`). |
| `isChildExpandedInStack` | Wraps `child` with `Positioned.fill` in the overlay loading `Stack`. |
| `isUpdateRequired` | Forces every recognized update to block barrier taps and system back. |
| `isCancelActionVisible` | Shows Cancel on optional prompts without a reminder action (default `true`). |
| `isDismissibleWhenGetDataError` | Allows barrier taps to dismiss the error dialog (default `false`). |
| `popVersionDialogResult` | Value returned when default dialog actions pop the route. |
| `onAfterPopDialog` | Receives `popVersionDialogResult` after a dialog closes. |
| `onStateChanged` | Observes `VersionComparatorState` transitions (`Initial`, `Loading`, `Success`, `Error`, `Suppressed`). |
| `onCompareSuccess` | Called with `VersionResponseModel` when the app is up to date. |
| `onCompareError` | Called with the error message when a lookup fails. |
| `onOutOfDateVersionError` | Called with `(message, data)` when an update is presented. |

## `VersionComparator.instance`

### `versionCompare(...)`

| Parameter | Description |
| --- | --- |
| `androidId` / `iosId` / `huaweiId` | Optional Play/App Store IDs and Huawei AppGallery ID. |
| `countryCode` | Two-letter storefront code (`TR`, `US`, etc.) for Play and App Store. |
| `customLocalVersion` | Overrides the installed version for this call only. |
| `dataService` | Custom `RemoteDataService` transport (defaults to `HttpRemoteDataManager`). |
| `policy` | Optional `VersionPolicy` used for caching (`cacheDuration`). |
| `forceRefresh` | Bypasses cached data and updates the cache on success. |

### `customCompare(...)`

| Parameter | Description |
| --- | --- |
| `localVersion` | Current app version string to compare against the remote response. |
| `store` | `BaseStoreModel` (e.g. `CustomStoreModel`) defining URL, `appId`, and query. |
| `onConvertVersion` | Callback extracting the store version string from the response body (return `null` if missing). |
| `customUpdateLink` | Optional callback extracting the update URL (defaults to the request URL). |
| `customHeader` | Optional HTTP headers (bypasses `VersionPolicy` caching when non-null). |
| `dataService` | Custom `RemoteDataService` transport. |
| `policy` | Optional `VersionPolicy` for response caching. |
| `forceRefresh` | Bypasses cached data and refreshes the cache on success. |

### Other helper methods on `VersionComparator`

| Method | Description |
| --- | --- |
| `versionCompareWithHuawei(...)` | Compatibility wrapper around `versionCompare` with required `huaweiId`. |
| `getInstanceByDialogService(...)` | Configures the shared `VersionDialogService` on the singleton. |
| `setInfoMessages(...)` / `setErrorMessages(...)` | Sets shared localized `ComparatorInfoMessage` / `ComparatorErrorMessage` instances. |
| `showSimpleVersionDialog(context, data, ...)` | Immediately displays an update dialog without checking saved choices. |
| `launchStoreLink(url)` | Opens an update link using `url_launcher` and returns a `Result`. |

## `VersionPolicy`

| Parameter | Description |
| --- | --- |
| `scope` | Required non-empty key isolating cached data and choices per app/channel/account. |
| `minimumSupportedVersion` | Oldest allowed version; forces an update when installed < minimum <= store. |
| `cacheDuration` | Positive `Duration` to cache valid remote lookups (`null` disables caching). |
| `remindLaterDuration` | Positive `Duration` to hide postponed optional updates (`null` disables reminders). |
| `allowSkipVersion` | Enables "Skip this version" on optional updates (default `false`). |
| `remindLaterLabel` / `skipLabel` | Per-policy action button labels overriding shared `VersionPolicyInfoMessage`. |
| `storage` | Persistence backend implementing `VersionStorage` (defaults to `PreferencesVersionStorage`). |
| `onStorageError` | Callback for read/write storage errors without failing version checks. |
| `clock` | Optional `DateTime Function()` for deterministic expiration tests (defaults to `DateTime.now`). |
