# Repository Guidelines

## Project Structure & Module Organization
This repository is a Flutter app. The current game entry point and state logic live in `lib/main.dart`. Keep new Dart code under `lib/`, and split larger features into focused files as the app grows, for example `lib/widgets/` or `lib/services/`. Put image assets in `assets/` and register new files in `pubspec.yaml`. Tests belong in `test/` and should mirror the source layout when practical. Platform-specific runners are in `android/`, `ios/`, `web/`, `windows/`, `linux/`, and `macos/`.

## Build, Test, and Development Commands
- `flutter pub get`: install or refresh dependencies.
- `flutter run`: launch the app on the selected emulator or device.
- `flutter analyze`: run Dart and Flutter lint checks from `analysis_options.yaml`.
- `flutter test`: run widget and unit tests in `test/`.
- `flutter build apk` or `flutter build windows`: create production builds for a target platform.

Run commands from the repository root.

## Coding Style & Naming Conventions
Use standard Dart formatting with 2-space indentation. Run `dart format lib test` before submitting changes. Follow Flutter naming conventions: `PascalCase` for widgets and classes, `camelCase` for methods and fields, and `snake_case.dart` for file names. Keep widget trees readable by extracting repeated UI into small widgets instead of growing `main.dart` indefinitely. This project uses `flutter_lints`; fix analyzer warnings instead of suppressing them unless there is a documented reason.

## Testing Guidelines
Use `flutter_test` for widget tests. Name test files with the `_test.dart` suffix, for example `test/home_screen_test.dart`. Add or update tests whenever gameplay logic, persistence, or UI behavior changes. Prefer behavior-based assertions over smoke tests only, especially for stat decay, reset flow, and `SharedPreferences` persistence.

## Commit & Pull Request Guidelines
Recent history favors short, imperative subjects with Conventional Commit prefixes such as `feat:` and `fix:`. Continue that pattern, for example `feat: add sleep recovery cap`. Keep commits focused. Pull requests should describe user-visible changes, list validation steps such as `flutter analyze` and `flutter test`, and include screenshots or recordings for UI changes.

## Local Files & Configuration
The primary reference documents for this project are `詳細設計書_精簡版.md` and `Flutter版 初代たまごっち 移植開発仕様書.pdf`.
Root-level design documents such as `Flutter版 初代たまごっち 移植開発仕様書.pdf`, `詳細設計書.md`, and `詳細設計書_精簡版.md` are intentionally ignored. Do not add local planning or specification files back into version control.
