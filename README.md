# Temple Visitor App — परमहंस प्रेमा भक्ति धाम

Cross-platform **Flutter** app (Android, iOS, Web) for visitor search, visit logging, registration, and daily reporting. Data is stored locally with **SQLite** via `sqflite` / `sqflite_common_ffi_web` on web.

## Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable), `flutter doctor` clean.

### Windows: `flutter` is not recognized

Your SDK is at:

`C:\Users\r5kumars\Downloads\flutter_windows_3.41.6-stable\flutter`

Add the **`bin`** folder to your **user** `PATH` (not the SDK root):

`C:\Users\r5kumars\Downloads\flutter_windows_3.41.6-stable\flutter\bin`

Steps: **Settings → System → About → Advanced system settings → Environment Variables →** under *User variables* select **Path → Edit → New** → paste the `bin` path above → OK out of all dialogs. **Close and reopen** PowerShell or Cursor.

**Current session only** (PowerShell):

```powershell
$env:Path += ";C:\Users\r5kumars\Downloads\flutter_windows_3.41.6-stable\flutter\bin"
flutter --version
```

This repo’s [`.vscode/settings.json`](.vscode/settings.json) sets `dart.flutterSdkPath` so Cursor/VS Code can use Flutter even before `PATH` is fixed.

## First-time setup

From this directory (after `flutter` is on `PATH`, or use the full path to `flutter.bat`):

```bash
flutter pub get
```

**Native project files:** If `android/`, `ios/`, or platform-specific pieces are missing, generate them (safe to re-run):

```bash
flutter create . --project-name temple_visitor_app --org com.premabhakti.temple --platforms=android,ios,web
```

This also refreshes `web/index.html` / bootstrap files to match your Flutter SDK version—merge back any custom `web/` edits if needed.

**Web + SQLite:** After `pub get`, install the wasm/js helpers used by `sqflite_common_ffi_web`:

```bash
dart run sqflite_common_ffi_web:setup
```

### Hero image

Copy your temple photo to:

`images/temple_hero.png` (project root `images/` folder — **not** `assets/images/`, so Flutter Web loads `assets/images/temple_hero.png` correctly)

If the file is missing, the home screen shows a themed placeholder.

### Localization

Strings are in `lib/l10n/app_en.arb` and `lib/l10n/app_hi.arb`. Generated code is produced on build (`flutter gen-l10n` runs automatically with `flutter pub get` / `flutter run`).

## Run

From the project folder (with `flutter` on your `PATH`):

```bash
flutter pub get
flutter run -d chrome
```

Other targets:

```bash
flutter run -d android
flutter run -d ios
```

**Chrome tips**

- First build can take 1–2 minutes; wait until you see `Flutter run key commands` and Chrome opens.
- If **`Failed to bind web development server` / port in use**, another `flutter run` may still be open—close it or pick another port:  
  `flutter run -d chrome --web-port=8092`
- Localizations live under `lib/l10n/`; imports use `package:temple_visitor_app/l10n/app_localizations.dart` (see `l10n.yaml`).

## Features

- **Home:** Temple name + hero, shortcuts to search and daily report.
- **Search:** Debounced search by name, place, or mobile; open visitor or **Add new visitor** (prefills name from query).
- **Visitor detail:** Full details, **Log visit** (counts), **Quick +1 visit** (records one adult male for reporting).
- **Register:** New visitor + first visit counts in one flow.
- **Report:** Pick a date; total headcount, visit entry count, and per-visit breakdown.
- **Language:** English, हिंदी, or system default (persisted).

## Data

The SQLite database file is created automatically. On mobile it lives under the app documents path from `sqflite`; on web it uses the browser-backed implementation from `sqflite_common_ffi_web` (data stays in that browser).

**Note:** The original plan suggested **Drift**; this implementation uses **sqflite** + the same relational schema so you get SQL and reporting without codegen. You can migrate to Drift later if you prefer generated queries.

## Tests

```bash
flutter test
```

- **`test/widget_test.dart`** — smoke test: `TempleApp` builds, initial route is `HomeScreen` (Google Fonts network fetch is disabled in tests).
- **`test/visitor_repository_test.dart`** — SQLite logic on the VM using **`sqflite_common_ffi`** (search, insert, daily report). On desktop `flutter test`, the FFI database factory is initialized automatically; mobile integration tests use the device’s normal `sqflite` setup.
