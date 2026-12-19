# place_picker_google example

A screen with a button that opens `PlacePicker`.

## Running it

1. Create `example/.env` (it is gitignored) with your Google Maps keys:

   ```
   GOOGLE_MAPS_API_KEY_ANDROID=your-android-key
   GOOGLE_MAPS_API_KEY_IOS=your-ios-key
   ```

   Add `GOOGLE_MAPS_API_KEY_WEB=your-web-key` to run on the web.

2. Run with the keys passed to Dart:

   ```
   flutter run --dart-define-from-file=.env
   ```

   In Android Studio or IntelliJ, open the repository root and pick the shared **example** run
   configuration (from `.run/example.run.xml`), which already passes it. In VS Code, add it to
   `toolArgs` in `.vscode/launch.json`.

The same file feeds the native side too: the Android build reads it in `android/app/build.gradle.kts`,
and iOS includes it from `ios/Flutter/Debug.xcconfig` and `Release.xcconfig` for `Info.plist`.
