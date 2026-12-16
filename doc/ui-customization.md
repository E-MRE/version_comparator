# UI Customization, States & Localization

`version_comparator` supports three view styles, custom dialog content, custom dialog services, state observers, and shared or per-policy localization.

## View modes

Both `AppVersionComparatorView` (automatic store check) and `CustomVersionComparatorView` (callback-driven check) provide three constructors:

| Constructor | Loader style | Outdated / error presentation |
| --- | --- | --- |
| `.alertDialog` | Overlay progress dialog above `child` | Material `AlertDialog` |
| `.widget` | Inline progress widget replacing `child` | Full-page replacement via `outOfDateVersionPageBuilder` & `errorPageBuilder` |
| Default (`AppVersionComparatorView(...)`) | Configurable via `loadingType` (default: inline widget) | Page builders when supplied, otherwise dialogs |

### Full-page example (`.widget`)

```dart
import 'package:flutter/material.dart';
import 'package:version_comparator/version_comparator.dart';

Widget fullPageCheck(Widget home) {
  return AppVersionComparatorView.widget(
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
    errorPageBuilder: (context, message) => Scaffold(
      body: Center(child: Text(message)),
    ),
    child: home,
  );
}
```

### Custom dialog body (keeping default actions)

Use `outOfDateVersionDialogContentBuilder` or `invalidVersionDialogContentBuilder` to replace only the dialog body while keeping the built-in Update / Cancel / Remind / Skip actions and required-update back-button protection:

```dart
AppVersionComparatorView.alertDialog(
  outOfDateVersionDialogContentBuilder: (context, message, data) {
    return Text('New release ${data.storeVersion} is ready.');
  },
  invalidVersionDialogContentBuilder: (context, message) {
    return Text('Could not check updates: $message');
  },
  child: home,
);
```

## Loading & dialog behavior

- `loadingType`: `CheckVersionLoadingType.widget` (inline) or `CheckVersionLoadingType.alertDialog` (overlay stack).
- `loadingWidget`, `loadingText`, `isLoadingTextVisible`, `loadingWidgetSize`, `spaceAroundChild`: customize the progress UI.
- `isChildExpandedInStack`: wraps `child` with `Positioned.fill` inside the overlay `Stack`.
- `isUpdateRequired`: forces every recognized update to block barrier taps and system back (`PopScope`).
- `isCancelActionVisible`: shows or hides Cancel on optional prompts without a reminder action.
- `isDismissibleWhenGetDataError`: allows barrier taps to dismiss the error dialog.
- `popVersionDialogResult` & `onAfterPopDialog`: inspect the route result after a dialog closes.

## Observing states

Listen to `onStateChanged` to react to every transition:

| State | Fields | Meaning |
| --- | --- | --- |
| `VersionComparatorInitialState` | — | View mounted, check not started yet |
| `VersionComparatorLoadingState` | — | Lookup or saved policy check in progress |
| `VersionComparatorSuccessState` | `data` | App is up to date |
| `VersionComparatorErrorState` | `message`, `isOldVersionError`, `data` | Lookup failed (`isOldVersionError: false`) or update found (`isOldVersionError: true`) |
| `VersionComparatorSuppressedState` | `data`, `decision` | Optional update hidden by `UpdateDecision.skipped` or `UpdateDecision.deferred` |

## Custom dialog service & imperative dialogs

- Replace the dialog implementation globally with `VersionComparator.getInstanceByDialogService(dialogService: myDialogService)`, or per view with `versionDialogService`.
- Extend `VersionDialogManager` to override only one method (for example `launchStoreLink` or `showVersionDialog`), or implement `VersionDialogService` from scratch.
- Show an immediate prompt outside a view with `VersionComparator.instance.showSimpleVersionDialog(context, data)`. `VersionDialogService` also exposes `showVersionDialog`, `showCustomContentVersionDialog`, and `showCustomVersionDialog`.

## Localizing messages

Override only the strings you want to change and register them once (for example in `initState` or `main`):

```dart
final class MyInfoMessages extends ComparatorInfoMessage
    with VersionPolicyInfoMessage {
  const MyInfoMessages();

  @override
  String get versionDialogTitle => 'Güncelleme Mevcut';

  @override
  String get versionDialogUpdateAction => 'Şimdi Güncelle';

  @override
  String get versionDialogRemindLaterAction => 'Daha Sonra Hatırlat';

  @override
  String get versionDialogSkipAction => 'Bu Sürümü Atla';
}

final class MyErrorMessages extends ComparatorErrorMessage
    with VersionPolicyErrorMessage {
  const MyErrorMessages();

  @override
  String get appNotFound => 'Uygulama mağazada bulunamadı.';
}

void configureMessages() {
  VersionComparator.instance.setInfoMessages(const MyInfoMessages());
  VersionComparator.instance.setErrorMessages(const MyErrorMessages());
}
```

- `VersionPolicyInfoMessage` and `VersionPolicyErrorMessage` are optional mixins for policy action labels and validation errors.
- Per-policy `remindLaterLabel` and `skipLabel` override shared `VersionPolicyInfoMessage` labels.
- See [example/lib/models/custom_info_message.dart](../example/lib/models/custom_info_message.dart) and [example/lib/models/custom_error_message.dart](../example/lib/models/custom_error_message.dart).
