# ScreenGen

A macOS desktop app, built with Flutter, for making App Store screenshots. Drop in a raw
screenshot, add a background gradient, device frame and caption text, then export a PNG at the
exact size App Store Connect asks for.

## Once Installed 

```bash
flutter run -d macos

## Features

- Export presets for current App Store sizes:
  - iPhone 6.5", 6.7" and 6.9"
  - iPad 12.9" and 13"
  - Portrait and landscape for each
- Gradient backgrounds, device frames, and caption text using Google Fonts
- Drag the text and screenshot around the canvas; they snap to center guides
- Save and reuse templates (stored in
  `~/Library/Containers/com.screengen.screengen/Data/Library/Application Support/com.screengen.screengen/saved_templates.json`)

## Requirements

- macOS 12.0 or later
- [Flutter](https://docs.flutter.dev/get-started/install/macos) (Dart SDK ^3.12.1)
- Xcode with command-line tools
- CocoaPods (`brew install cocoapods`)

Check your setup with:

```bash
flutter doctor
```

## Running the app

From the project root:

```bash
flutter pub get
```

```bash
flutter run -d macos
```

The first build runs `pod install` and takes a minute or two. Later runs are faster. While the app
is running, press `r` in the terminal to hot reload, `R` to hot restart, and `q` to quit.

## Building a release

```bash
flutter build macos --release
```

The app bundle is written to `build/macos/Build/Products/Release/screengen.app`.

## Tests

```bash
flutter test
```

## Project layout

```
lib/
  main.dart                 App entry point and theme
  models/                   Screenshot config, target sizes, saved templates
  services/                 PNG export, template persistence
  ui/screens/               Editor screen
  ui/widgets/               Canvas preview and control panels
  utils/                    Color helpers
macos/                      macOS runner (Xcode project, Podfile)
```

## Troubleshooting

- **"MACOSX_DEPLOYMENT_TARGET is set to 10.15, but the range of supported deployment target
  versions is 12.0…"**: the project now targets macOS 12.0 in `macos/Podfile` and
  `macos/Runner.xcodeproj`. If you still see this after pulling, run `cd macos && pod install`,
  then build again.
- **Pod or build cache problems**: run `flutter clean && flutter pub get`, then build again.
