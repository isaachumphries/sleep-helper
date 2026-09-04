# sleep_helper

A new Flutter project.

## Running

Supported targets: **Android** and **macOS** (desktop).

```sh
flutter run -d macos      # or pick "macOS (desktop)" in Android Studio's device dropdown
flutter run -d <android>
```

macOS needs two things beyond the Flutter SDK, because the app has plugins with
native macOS code (notifications, timezone, preferences):

1. **Full Xcode**, not just the Command Line Tools. Install from the App Store, then:
   ```sh
   sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer
   sudo xcodebuild -runFirstLaunch
   ```
2. **CocoaPods**:
   ```sh
   brew install cocoapods
   ```

`flutter doctor` should show a green check for Xcode before the macOS build will work.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
