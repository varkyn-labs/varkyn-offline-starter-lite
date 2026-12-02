# Varkyn Offline-First Starter Lite

A small Flutter app that keeps its data on the device: a task list that works with no network,
built on a local [Drift](https://drift.simonbinder.eu/) (SQLite) database and
[Riverpod](https://riverpod.dev/). Free and open source (MIT). It is the offline-only part of the
**Varkyn Offline-First Starter**, which adds sync, sign-in and payments.

## What Lite does
- **Local database (Drift):** one `tasks` table. Rows get a UUID made on the device, so they can
  be created offline. Deleting a task is a soft delete (`deleted_at`). Dates are stored in UTC.
- **Riverpod structure:** `lib/features/<feature>/{data,domain,presentation}`. The UI talks to
  a `TaskRepository` interface through providers, never to the database directly. Tests swap the
  database for an in-memory one with one override.
- **Theme:** one file, `lib/app/app_theme.dart`, holds every color, radius, spacing step and
  font, with light and dark themes built from them.
- **One offline screen:** add, edit, tick off, and swipe to delete with Undo.
- **Tests** for all of the above: the repository, the screen, and the database schema.

## Lite and the full kit

| | Lite (this repo) | Full kit |
|---|:---:|:---:|
| Local Drift database, UUID rows, soft delete, UTC dates | ✓ | ✓ |
| Riverpod feature structure | ✓ | ✓ |
| Light and dark theme in one file | ✓ | ✓ |
| Offline task list screen | ✓ | ✓ |
| Tests for the included code | ✓ | ✓ |
| Sync with Supabase: a queue of local changes, retries, conflict handling, deletes that reach other devices | | ✓ |
| Sign-in with email and password, confirmed by a 6-digit code typed in the app; password reset by code | | ✓ |
| Account deletion, as Google Play requires | | ✓ |
| RevenueCat paywall with a one-time "Pro" unlock | | ✓ |
| CSV export (the paywall's example Pro feature) | | ✓ |
| The full test suite (sync scenarios, auth, paywall, migrations) and `ARCHITECTURE.md` | | ✓ |
| License | MIT | Commercial (Pro license) |

**Get the full kit:** [LINK: Gumroad]

Moving from Lite to the full kit keeps the data on the device: Lite's database is the full kit's
schema version 1 (`test/drift/app_database/schema_test.dart` checks it against that snapshot),
and the full kit's migrations start from it.

## Run it
Flutter 3.47.0 or newer.
```
flutter pub get
flutter run
```
No keys, accounts or servers are needed.

## Make it yours
- **Name and colors:** `lib/app/app_theme.dart` (`Brand`, `AppSpacing`, `AppRadius`).
- **App id:** replace `com.example.offline_starter_lite` in `android/app/build.gradle.kts`
  (`namespace` and `applicationId`) and in the iOS project. Stores refuse `com.example` ids.
- **A new feature:** copy `lib/features/tasks/` as a pattern: a table in `data/`, a plain Dart
  class and a repository interface in `domain/`, providers and screens in `presentation/`.

## Change a table
1. Change the table in `lib/features/<feature>/data/` (or add one to `@DriftDatabase` in
   `lib/core/db/app_database.dart`).
2. Raise `schemaVersion` in `app_database.dart`.
3. `dart run build_runner build --delete-conflicting-outputs`, then
   `dart run drift_dev make-migrations`: it saves the new schema in `drift_schemas/` and writes
   upgrade tests in `test/drift/`.
4. Write the upgrade step in `migration` in `app_database.dart`, then `flutter test`.

Never regenerate a schema snapshot that has shipped: every change gets a new version.

## Check it
```
flutter analyze
flutter test
```
CI runs the same on every pull request, checks that `pubspec.lock` and the generated code are up
to date, builds a debug APK, and fails if a secret file (`.env`, `dart_defines*.json`,
`key.properties`, `*.jks`, `*.keystore`) is tracked.

## Contributing
Pull requests are welcome. Every change adds an entry with a reason:
`python scripts/changelog.py --what "..." --why "..."` (one file in `changes/`, compiled into
`CHANGELOG.md` after merge).

## License
MIT, see `LICENSE`. The license covers this repository only; the full kit has its own license.
