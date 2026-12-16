# Update Policy, Caching & Persistence

`VersionPolicy` controls minimum supported versions, cached store responses, reminders, and skipped releases independently of how you fetch versions.

## Configuring a policy

```dart
import 'package:version_comparator/version_comparator.dart';

final policy = VersionPolicy(
  scope: 'com.example.reader.prod.tr',
  minimumSupportedVersion: '1.4.0',
  cacheDuration: const Duration(hours: 6),
  remindLaterDuration: const Duration(days: 1),
  allowSkipVersion: true,
  remindLaterLabel: 'Later',
  skipLabel: 'Skip',
  onStorageError: (error) => debugPrint('Policy storage error: $error'),
);
```

All options are independent. Without a policy, every check hits the store and no user choices are saved.

## Minimum supported version rules

| Installed | Minimum | Store | Decision (`UpdateDecision`) |
| --- | --- | --- | --- |
| `1.3.0` | `1.4.0` | `1.5.0` | `required` — overrides saved skips and reminders |
| `1.4.0` | `1.4.0` | `1.5.0` | `optional` — respects saved choices |
| `1.5.0` | `1.4.0` | `1.5.0` | `current` — no prompt |
| `1.2.0` | `1.4.0` | `1.3.0` | `optional` — required prompt waits until store offers >= minimum |

- `minimumSupportedVersion` comes from your own config (for example Remote Config).
- Passing `isUpdateRequired: true` on a view forces **every** recognized update regardless of `minimumSupportedVersion`.

## Caching behavior

- **Scope isolation:** Use a distinct `scope` for each app, environment, account, and storefront. Each scope stores one cached release and one user choice.
- **Cache key:** A cache hit requires matching source platform, `appId`, `storeUrl`, and `versionQuery`. On iOS, the hourly `_cb` query parameter is appended only to the network request so the local cache key stays stable across hour boundaries.
- **Cache invalidation:** An expired record, a cached store version below `minimumSupportedVersion`, or `forceRefresh: true` (`manual: true` on a view) triggers a fresh lookup.
- **Safety:** Failed lookups never overwrite the last valid cached release. Requests with `customHeader` bypass caching automatically. Only cache public update links; never put credentials in URLs or scopes.

## Remind later, skip, manual checks & reset

- **Remind me later:** Replaces Cancel on optional prompts and hides that store version until the next check after `remindLaterDuration`. It does not schedule local notifications.
- **Skip this version:** Hides only that exact store release. When a newer release appears, the prompt shows again.
- **Manual checks:** Set `manual: true` on a newly mounted `AppVersionComparatorView` (or pass `forceRefresh: true` and `policy.evaluate(data, manual: true)` in code) to bypass cache and saved suppression without clearing saved choices.
- **Reset:** Call `await policy.clearChoice()` or `await policy.clearCache()` independently.

## Storage backends & testing

- **Default:** `PreferencesVersionStorage` (persists across launches via `SharedPreferencesAsync`).
- **In-memory / session-only:** Share a single `MemoryVersionStorage()` instance across widgets and calls.
- **Custom backend:** Implement `VersionStorage` (`read`, `write`, `remove`).
- **Error handling:** Read/write errors are forwarded to `onStorageError` and never block version checks. Explicit `clearChoice()` / `clearCache()` propagate errors.
- **Deterministic tests:** Inject a custom `clock: () => fakeNow` and `storage: MemoryVersionStorage()` into `VersionPolicy`.
