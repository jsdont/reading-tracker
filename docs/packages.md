# Package verdicts

Versions are from `pubspec.lock`; dates are the selected releases, and points are the pub.dev package scores checked on 2026-12-01. “Six” means Android, iOS, Linux, macOS, Windows and web; it describes package support, not the app's build targets.

- [http 1.6.0](https://pub.dev/packages/http/versions/1.6.0) — Dart (`dart.dev`), 2025-11-10, six, 160 points, depends on async, http_parser, meta and web; its injected client gives tests a real HTTP boundary without sockets.
- [provider 6.1.5+1](https://pub.dev/packages/provider/versions/6.1.5+1) — `dash-overflow.net`, 2025-08-19, six, 150 points, depends on Flutter, nested and collection; it scopes feature state to the current session.
- [shared_preferences 2.5.6](https://pub.dev/packages/shared_preferences/versions/2.5.6) — `flutter.dev`, 2026-10-05, six, 160 points, depends on Flutter and its platform implementations; it stores non-secret settings.
- [flutter_secure_storage 11.2.0](https://pub.dev/packages/flutter_secure_storage/versions/11.2.0) — `steenbakker.dev`, 2026-09-16, six, 160 points, depends on Flutter, meta and platform plugins; it keeps the demo bearer out of ordinary preferences.
- [path_provider 2.1.6](https://pub.dev/packages/path_provider/versions/2.1.6) — `flutter.dev`, 2026-06-15, Android/iOS/Linux/macOS/Windows, 160 points, depends on Flutter and platform plugins; it supplies Documents for books and photos.
- [image_picker 1.2.4](https://pub.dev/packages/image_picker/versions/1.2.4) — `flutter.dev`, 2026-10-06, six, 160 points, depends on Flutter and platform pickers; camera and gallery return a file that can be copied to permanent storage.
- [permission_handler 12.0.3](https://pub.dev/packages/permission_handler/versions/12.0.3) — `baseflow.com`, 2026-06-01, Android/iOS/Windows/web, 160 points, depends on meta, Flutter and permission plugins; distinct denial states support the settings dialog.
- [url_launcher 6.3.3](https://pub.dev/packages/url_launcher/versions/6.3.3) — `flutter.dev`, 2026-10-02, six, 160 points, depends on Flutter and platform launchers; a book can open its canonical HTTPS work page.
- [package_info_plus 10.2.2](https://pub.dev/packages/package_info_plus/versions/10.2.2) — `fluttercommunity.dev`, 2026-10-01, six, 150 points, depends on Flutter, its platform interface, ffi, http, path, web and native helpers; About reads the installed package.
- [flutter_lints 6.0.0](https://pub.dev/packages/flutter_lints/versions/6.0.0) — `flutter.dev`, 2025-05-27, six, 160 points, depends on lints; it supplies the common analysis baseline.
- [flutter_launcher_icons 0.14.4](https://pub.dev/packages/flutter_launcher_icons/versions/0.14.4) — `fluttercommunity.dev`, 2025-06-10, tagged for Android/iOS/Linux/macOS/Windows, 150 points, depends on image and CLI/YAML helpers; it generates the app's book icons.
- [flutter_native_splash 2.4.8](https://pub.dev/packages/flutter_native_splash/versions/2.4.8) — `jonhanson.net`, 2026-05-29, Android/iOS/web, 150 points, depends on Flutter, image, XML, HTML and CLI/YAML helpers; it generates the native launch screen including Android 12.
- **flutter / flutter_test** — Flutter SDK 3.47.2 (`flutter.dev`, framework revision dated 2026-08-26); these SDK packages have no separate pub score, provide platform widgets and the host test runner, and pin framework/test dependencies with the SDK.
