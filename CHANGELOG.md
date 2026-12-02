# Changelog

<!-- Generated from changes/ (one file per change, newest first). Don't edit by hand: add an
entry with `python scripts/changelog.py --what ... --why ...`. -->

### 2026-12-02 15:44 PKT
- **What changed:** Lite v1.0.0: a standalone offline-only Flutter app built from the Varkyn Offline-First Starter at v1.0.0, with only the local Drift database (the kit's schema version 1, tasks table), the Riverpod feature structure, the theme file and one offline task screen; tests for those (repository, screen, schema against the kit's v1 snapshot); MIT license; README with a Lite vs full kit table; CI (analyze, test, codegen and lockfile checks, debug APK, tracked secrets), changelog check and compile, agent reviewer, Dependabot, CODEOWNERS
- **Why:** Owner decision 2026-12-02: Lite is offline-only and public under MIT; the sync engine, auth, account deletion, RevenueCat, CSV export, the kit's test suite and ARCHITECTURE.md stay in the private kit
- **Files:** `lib/`, `test/`, `drift_schemas/`, `android/`, `ios/`, `pubspec.yaml`, `pubspec.lock`, `build.yaml`, `analysis_options.yaml`, `README.md`, `LICENSE`, `.github/`, `scripts/`, `.gitignore`
- **Triggered by:** owner decision 2026-12-02
- **Model used:** claude-code
