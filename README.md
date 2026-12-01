# Reading Tracker — a Flutter REST client

Search Open Library, inspect a book and its edition, then track a reading goal, progress and review on your own shelf.

<img src="docs/list.png" alt="Open Library catalogue" width="260"> <img src="docs/offline.png" alt="Catalogue without a connection" width="260">

## Run it

```sh
flutter pub get
flutter run --dart-define=USE_FAKES=true
flutter run --dart-define-from-file=env/local.json
flutter run --dart-define-from-file=env/prod.json
```

Sign in with **reader@example.org** / **readbooks** (demo account). The fake build includes two books, search, and an editable in-memory shelf; it never contacts a server. To test a real shelf on the Android emulator, run `npm ci` and `npm start` in `backend/`, then use the `env/local.json` command. The server seeds `db.json` once and persists edits across restarts. A production install searches the live catalogue immediately after demo sign-in. Enter the hostname of your own HTTPS `json-server` workspace at sign-in to enable network shelf CRUD, or supply `--dart-define=SHELF_HOST=your-host` when building. A blank host is catalogue-only. The release does not send plain HTTP.

[Install the signed arm64 APK from Releases](https://github.com/jsdont/reading-tracker/releases).

## Architecture

- `features/catalogue`, `features/shelf`, `features/account`: models hold state; screens render it.
- `core/api`: injected HTTP client, 10-second timeout, checked status codes, typed errors.
- Real and deterministic repositories implement the same interfaces; `main.dart` chooses them.
- Preferences store appearance and the workspace address, secure storage holds the token, Documents holds books and photos.
- `flutter test`: 35 offline tests cover JSON, status mapping, race conditions, authentication, CRUD, validation and both Retry screens.

## Team

| Area | Owner | Reviewer |
|---|---|---|
| Catalogue, shelf and account | Daniyal | Pending partner |
| API, storage, tests and release | Daniyal | Pending partner |

[Team contract, backend URL and contribution status](TEAM.md).

## Decisions

1. Use Open Library's field selector to request edition details in the same search as the work. — Daniyal
2. Submit search on the keyboard action instead of issuing a request per character. — Daniyal
3. Ignore late results by request number so an older search cannot replace what the reader just asked for. — Daniyal
4. Cache results with their query; being offline is not a reason to display an unrelated search result. — Daniyal
5. Keep session headers off public catalogue requests. — Daniyal
6. Give the shelf its own CRUD service rather than pretending that writes to a read-only API persist. — Daniyal
7. Only publish the new shelf item after receiving its server-assigned ID. — Daniyal
8. Copy a picked profile image into Documents before relying on it after restart. — Daniyal
9. Ask for confirmation when discarding a changed form, while allowing Save to return the saved representation immediately. — Daniyal

## Release checks

```sh
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=releases/1.0.1+2/symbols --dart-define-from-file=env/prod.json
```

- [x] Final application and bundle ID — `kz.daniyal.readingtracker`.
- [x] Version bumped from `1.0.0+1` to `1.0.1+2` — `pubspec.yaml`, `CHANGELOG.md`.
- [x] Display name and original adaptive icon — platform manifests and `assets/icon.png`.
- [x] Android 12 splash — `android/app/src/main/res/values-v31/styles.xml`.
- [x] Analyzer, formatter and 35 offline tests — verified below.
- [x] Release logging disabled — `ApiClient._send`.
- [x] Signing material and private environment files excluded — `.gitignore`.
- [x] Camera and Internet declared; iOS usage strings — `AndroidManifest.xml` and `Info.plist`.
- [x] Release uses HTTPS with a ten-second timeout — `api_client.dart`.
- [x] Production build made with `env/prod.json`; APK metadata and signing certificate in [docs/signing.md](docs/signing.md).
- [x] Obfuscated arm64 APK and matching `symbols/` archived for `1.0.0+1` and `1.0.1+2`.
- [ ] APK installed from file on a **physical phone using mobile data**.
- [x] Android emulator: [online first launch](docs/list.png), [cached books after force-stop in airplane mode](docs/offline.png), system camera permission denied, Settings retained on rotation.
- [x] Installed About screen on the Android emulator shows `1.0.1 (2)` · `release` · `prod` · `openlibrary.org` — [capture](docs/about-emulator.png).

[Package verdicts](docs/packages.md) · [Annotated stack trace](docs/trace.md) · [Release history](CHANGELOG.md).

```text
$ flutter analyze
No issues found!
$ dart format .
Formatted 60 files (0 changed).
$ flutter test
00:01 +35: All tests passed!
$ tool/check_layers.sh
```
