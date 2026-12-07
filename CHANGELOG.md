# Changelog

<!-- Generated from changes/ (one file per change, newest first). Don't edit by hand: add an
entry with `python scripts/changelog.py --what ... --why ...`. -->

### 2026-12-07 09:11 PKT
- **What changed:** Reviewer agent (.github/workflows/agent-reviewer.yml) now runs on every pull request to main from this repo, not only agent/ branches, and on reopen; agent/ PRs to other bases are still reviewed; fork PRs still skip (no secrets to check out the engine)
- **Why:** Owner request 2026-12-07 after engine PR varkyn-labs/varkyn#176 found the engine's reviewer skipped every non-agent PR; this repo had the same 'agent/ only' trigger, so PRs #1, #2, #3, #4 and the open #5 were never reviewed
- **Files:** `.github/workflows/agent-reviewer.yml`
- **Triggered by:** owner request 2026-12-07; varkyn-labs/varkyn#176
- **Model used:** claude-code

### 2026-12-03 15:37 PKT
- **What changed:** Reviewer agent (.github/workflows/agent-reviewer.yml) now runs check l too (--checks a,b,c,d,f,g,h,l): a work item's agent PR must carry its stage's handoff, and a Builder PR (agent/build-*, agent/builder-*) whose body names a work item must add a change entry in changes/
- **Why:** Owner request 2026-12-03, after engine PR varkyn-labs/varkyn#142 (operating architecture v3, Phase B) added check l: without it, a build PR here for a work item was never checked for a change entry
- **Files:** `.github/workflows/agent-reviewer.yml`
- **Triggered by:** owner request 2026-12-03; varkyn-labs/varkyn#142
- **Model used:** claude-code

### 2026-12-03 11:06 PKT
- **What changed:** Added .github/workflows/work-item-merged.yml (canonical copy: varkyn-labs/varkyn products/workflows/): when a PR saying 'Work item: varkyn-labs/varkyn#N' is merged here, the Varkyn Bot comments a merge notice on engine issue #N (token: engine repo only, issues write); the engine's stage router confirms the merge through the API before moving the item from review to release
- **Why:** Owner request 2026-12-03 (operating architecture v3, Phase B, engine PR #142): a work item's build PR merges in this repo, which the engine can't see; without the notice the item stops at review
- **Files:** `.github/workflows/work-item-merged.yml`
- **Triggered by:** owner request 2026-12-03; varkyn-labs/varkyn#142
- **Model used:** claude-code

### 2026-12-02 15:44 PKT
- **What changed:** Lite v1.0.0: a standalone offline-only Flutter app built from the Varkyn Offline-First Starter at v1.0.0, with only the local Drift database (the kit's schema version 1, tasks table), the Riverpod feature structure, the theme file and one offline task screen; tests for those (repository, screen, schema against the kit's v1 snapshot); MIT license; README with a Lite vs full kit table; CI (analyze, test, codegen and lockfile checks, debug APK, tracked secrets), changelog check and compile, agent reviewer, Dependabot, CODEOWNERS
- **Why:** Owner decision 2026-12-02: Lite is offline-only and public under MIT; the sync engine, auth, account deletion, RevenueCat, CSV export, the kit's test suite and ARCHITECTURE.md stay in the private kit
- **Files:** `lib/`, `test/`, `drift_schemas/`, `android/`, `ios/`, `pubspec.yaml`, `pubspec.lock`, `build.yaml`, `analysis_options.yaml`, `README.md`, `LICENSE`, `.github/`, `scripts/`, `.gitignore`
- **Triggered by:** owner decision 2026-12-02
- **Model used:** claude-code
