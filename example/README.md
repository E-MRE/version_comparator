# Version Comparator example

Run the example with Flutter 3.41 or newer and Dart 3.11 or newer.

```sh
cd example
flutter pub get
flutter run
```

- **Check with saved choices** compares two local versions. Choose a reminder or skip, then check again to see the saved decision. The preview works offline.
- **Show Alert Dialog** opens the standard prompt immediately. The Update button opens the public Focus listing.
- **Compare App Version** queries the Turkish App Store for Focus using a custom endpoint and a sample installed version. Successful lookups are cached for six hours. This check requires network access and may be restricted by browser CORS.
- **Reset choices and cache** clears the two demo records.

See [main.dart](lib/main.dart) for policy setup and [the widget tests](test/widget_test.dart) for an in-memory example.
