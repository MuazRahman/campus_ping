# AI Usage Log

This log records **every prompt sent to the AI assistant** while producing this
submission, verbatim and in chronological order. No prompts are summarised or
invented; where a prompt carried attachments, they are listed below it.

- **Tool:** OpenCode coding agent
- **Project:** CampusPing Flutter app (`D:\Flutter\projects\campus_ping`)
- **Session:** `Final PRD from Assessment Brief`

---

## Prompt 1

> read the @agent/prd.md and @agent/Assessment Brief.pdf and generate a final
> super complete prd md file in @agent\/ directory

**Attachments**

- `agent/prd.md` — earlier PRD v2.0 (provided by the submitter)
- `agent/Assessment Brief.pdf` — Notice 101 assessment brief, including both
  wireframes (provided by the submitter)

**What the AI produced**

- Extracted the PDF text and both wireframe images.
- Reconciled the brief with PRD v2.0 and wrote `agent/prd-final.md` (v3.0),
  including a binding decisions log (D1–D12) covering the delay value, the
  missing mock-adapter package, the 12-record dataset, relative timestamps,
  category chips, snackbar tokens, skeleton count and the "no detail route"
  rule.

---

## Prompt 2

> what are the colors

**What the AI produced**

- Reported the palette implied by the brief/wireframes: primary cyan `#0891B2`,
  unread surface `#E6F6FA`, primary text `#0F2530`, secondary text `#98A2B3`,
  error `#E5484D`, snackbar background `#0F2530` and amber action `#F5A623`.
- These became `AppColors.light` / `AppColors.dark` in
  `lib/app/theme/app_colors.dart`.

---

## Prompt 3

> start building

**What the AI produced (phases 1–3)**

- Created the feature-first folder structure and installed/cleaned the
  mandatory dependencies (`flutter_riverpod`, `riverpod_annotation`,
  `go_router`, `dio`, `freezed`, `easy_localization`, `shared_preferences`,
  `intl`).
- Wrote the 12-record `assets/data/notices.json` and complete `en.json` /
  `bn.json` translations.
- Implemented the centralized theme system (`AppColors`, `AppSpacing`,
  `AppTypography`, `AppTheme`), localization wrapper, `Failure`/`AppException`,
  `LocalStorageService`, `DateTimeFormatter` and the Dio client.
- Implemented the data layer: `NoticeMockApi`, `MockApiAdapter`,
  `NoticeRemoteDataSource`, `NoticeLocalDataSource`, `NoticeModel` and
  `NoticeRepositoryImpl`.
- Implemented the domain layer: `Notice`, `NoticeRepository`, `NoticeUseCases`.
- Generated Freezed/JSON/Riverpod code with build_runner.

---

## Prompt 4

> continue

**What the AI produced (phases 4–8)**

- Implemented `NoticeState` (Freezed), `NoticeNotifier` and the DI providers.
- Built the single `NoticesScreen` plus reusable widgets: header, filter chips,
  notice list/card, expanded content, attachment chip, skeleton, both empty
  states, error state, snackbar helper and the debug bottom sheet.
- Wired `go_router`, `MaterialApp.router`, `ThemeMode.system`, Easy
  Localization, and the `SharedPreferences` override in `main()`.
- Added optimistic single/bulk updates with rollback, duplicate-request
  protection, epoch-based stale-failure guards, retry routing and persistence.
- Wrote and ran the test suite (unit, controller, repository, mock API,
  widget, localization-key and theme tests), fixed all analyzer findings.
- Formatted the code, ran `flutter analyze` (clean), built the web release, and
  wrote this log plus the README.

---

## After Prompt 4 (no new user prompt)

The session ended, and finalisation continued without another user message.
For completeness, the work done in that tail of the session was:

- Replaced the `core → feature` import in the mock adapter with a
  feature-agnostic `MockApiHandler` contract.
- Made the empty states pull-to-refresh capable.
- Ran the release web build at a true 390×844 viewport in headless Chrome to
  verify loading, light, dark, expanded and Bangla states; fixed a filter-pill
  layout bug found there (pills were stretching to full width).
- Final `dart format .`, `flutter analyze`, `flutter test`, and the Git history
  (meaningful commits per layer plus tests/docs/finalisation).

---

## Notes on AI involvement

- The AI wrote the code, tests and documentation; it did **not** fabricate
  screenshots or a recording. Those two submission assets are listed as
  pending in the README and must be captured on a real phone by the submitter.
- Every architectural decision taken without further prompting is documented
  in `README.md` (§8) and in `agent/prd-final.md` (§22).
- The AI was explicitly instructed (by the PRD it generated from the brief) not
  to claim functionality as complete without verification; all claims in this
  repository are backed by `flutter analyze`, `flutter test` or a successful
  `flutter build web`.
