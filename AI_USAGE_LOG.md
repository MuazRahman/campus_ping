# AI Usage Log

This log records **every prompt sent to the AI assistant** while producing this
submission, in chronological order. Prompts are quoted as sent (including short
ones such as `continue`); only long repeated blocks are shortened, and any
elision is marked with `...`. Where a prompt carried attachments, they are listed
under it. Each entry pairs the prompt with what the AI actually produced.

- **Tool:** OpenCode coding agent
- **Project:** CampusPing Flutter app (`D:\Flutter\projects\campus_ping`)
- **Session:** `Final PRD from Assessment Brief`

**How I worked.** The pattern was: state the goal, add the acceptance criteria,
ask the AI to verify rather than assert, then correct scope with a specific
follow-up (for example `directional swip not toggle button` or `when pull for
refresh the loading skeleton placeholder will show`). The outcome of each prompt
is listed so the reasoning is traceable, not just the request.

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

## Follow-up prompts (post-delivery review)

These prompts arrived after the initial submission was built. They are listed
verbatim, in order, and each was answered against the existing code.

### Follow-up 1

> is saved failed roll back implemented?

**What the AI produced**

- Pointed to the single-save and bulk-save rollback paths in
  `NoticeNotifier` (snapshot restore, epoch guards, persistence only after a
  successful remote save) and re-ran the two focused tests that prove it.

### Follow-up 2

> did you used any local db?

**What the AI produced**

- Confirmed there is no SQLite/Hive/Isar/Drift database; only
  `shared_preferences` is used for read flags, as required by the brief.

### Follow-up 3

> Fetch notices through a repository from a mock API (the local JSON file, answered after 5sec delay). A Dio mock adapter is
> a good way to do it, a plain fake class is fine too.
> List with All / Unread filter chips and an unread count badge. Pull to refresh.
> Optimistic mark-as-read (on open) and Mark all read, both with rollback if the mock save fails. Protect against double taps.
> Tapping a notice expands it in place to show the full text. There is no separate detail screen. Read state survives an app
> restart (local storage). all these requirement are fulfilled?

**What the AI produced**

- Audited every listed requirement against the implementation and its tests,
  with file references and evidence for each.

### Follow-up 4

> how to switch language or theme

**What the AI produced**

- At that point both were system-driven: `ThemeMode.system` and the device
  locale. Explained how to trigger each from the OS/browser and the reason a
  relaunch was needed for language.

### Follow-up 5

> is the apprach is good or should add a right appbar action drawer to add theme, language swich?

**What the AI produced**

- Recommended keeping system defaults and avoiding an AppBar/Drawer that would
  fight the wireframe's custom header and the single-route design; suggested a
  compact overflow menu on the existing header if in-app switching was wanted.

### Follow-up 6

> PopupMenuButton (⋮) add this too with existing feature

**What the AI produced**

- Added `SettingsMenuButton` to the existing header: theme (System / Light /
  Dark) and language (English / বাংলা).
- Added a persisted `ThemeModeController` (`ThemeMode.system` by default),
  moved the shared `SharedPreferences`/`LocalStorageService` providers into
  `core/di`, and updated `MaterialApp.router` to watch the theme override.
- Added en/bn keys for every menu label and six new tests (theme persistence
  across a simulated restart, defaults, menu theme selection, in-place language
  switch, and a 320 dp header layout guard).
- Verified the menu in the release web build at 390×844: theme and language
  both apply and persist across a reload. This exposed an in-place language
  gap (filter chips read `.tr()` without depending on the locale); fixed by
  making the screen depend on the active locale, and covered by the language
  test's chip assertions.
- Re-ran `dart format .`, `flutter analyze` (clean) and `flutter test`
  (78 passing).

### Follow-up 7

> in light theme the text, card, icon all are looking fade

**What the AI produced**

- Confirmed the light palette's secondary grey (`#98A2B3`) was only ~2.6:1 on
  white, and white cards sat on a white background with a near-invisible border.
- Darkened secondary text to `#5B6B76` (≥4.5:1 on background, card and unread
  surface), tinted the page background, strengthened the card border and
  skeleton bars, and kept the brand cyan unchanged.
- Added contrast tests (secondary text AA on every light surface, card border
  visibility) and re-checked the release build at 390×844 in light theme.
- `dart format .`, `flutter analyze` (clean) and `flutter test` (80 passing).

### Follow-up 8

> what is @lib/core/di/

**What the AI produced**

- Explained that `lib/core/di/` holds app-wide dependency-injection providers
  that do not belong to a single feature: `sharedPreferencesProvider` (a
  placeholder overridden in `main()` and in tests) and `localStorageProvider`.
- Noted why they moved down from `features/notices/di`: the header settings menu
  needed `SharedPreferences`, and importing it back from the notices feature
  would have inverted the dependency direction (`app → features/notices/di`).

### Follow-up 9

> Swipe to mark read or unread with undo. is this implemented
>
> yes with directional swip not toggle button

**What the AI produced**

- Confirmed FR-21 (optional in the brief) was not implemented and listed the
  layers it would touch.
- Added `markNoticeAsUnread` end to end: repository + use case, a
  `POST /notices/{id}/unread` mock route, and a persisted `false` flag.
- Refactored the controller's single-read path into `_setRead(id, isRead)` with
  the same epoch, rollback and Retry guarantees, then added
  `setReadFromSwipe` (no-op and in-flight guards) and `undoSwipe`.
- Added `SwipeableNotice` (Dismissible): right = read, left = unread, the card
  snaps back, no-op directions are silent, and each card exposes only the
  applicable accessibility action. Successful swipes show an Undo snackbar;
  failures roll back and offer Retry with the original direction preserved.
- Added en/bn keys for the swipe labels, Undo, and both failure messages.
- Added data, controller and widget tests for both directions, Undo, no-op
  swipes, in-flight protection, failed saves and persistence.
- `dart format .`, `flutter analyze` (clean) and `flutter test` (93 passing).

### Follow-up 10

> when pull for refresh the loading skeleton placeholder will show

**What the AI produced**

- Matched the brief's state table, which lists "refresh in progress" as a
  skeleton state. `refresh()` now sets `NoticeStatus.loading` (plus
  `isRefreshing`) while the request runs, so the list is replaced by the same
  five-card skeleton used on initial load.
- Retained the fetched notices in state so a failed refresh still falls back to
  the existing list and RETRY snackbar instead of an error screen; filters,
  expansion and local read flags are untouched.
- Added a guard against overlapping refreshes, a controller test for the
  loading/loaded transition, and a widget test that pulls to refresh and
  asserts the skeleton appears and then the fresh list renders.
- Rebuilt the release web build and confirmed at 390×844: pull down → skeleton
  for the 5-second mock delay → refreshed list.
- `dart format .`, `flutter analyze` (clean) and `flutter test` (95 passing).

### Follow-up 11

> 3. Error State ... Turn off the internet connection to see this state. ...
> specially Turn off the internet connection to see this state. is all the
> requirements fulfilled

**What the AI produced**

- Audit finding: the mock API is local, so airplane mode did **not** trigger the
  error state. Added `NetworkStatus` (`lib/core/network/network_status.dart`) and
  consult `connectivity_plus` before every simulated repository call.
- Offline load/refresh now throws a typed failure → the full error state with
  Retry; once reconnected, Retry loads the 12 notices. Offline saves roll back
  with the "Couldn't mark as read/unread" snackbar. The checker fails open, so
  plain unit tests and platforms without the plugin are unaffected.
- Extended the repository and real-stack integration tests with offline →
  reconnect paths, and visually verified: 5-second initial skeleton, general
  empty ("No notices yet"), offline error + Retry recovery, and the Unread
  empty state ("You're all caught up").
- `dart format .`, `flutter analyze` (clean) and `flutter test` (98 passing).

### Follow-up 12

> continue

**What the AI produced**

- Continued verifying the required screen states after the offline change:
  drove the debug "Return empty dataset" switch, dismissed the sheet and pulled
  to refresh to capture the general empty state, then captured the 5-second
  initial skeleton and the Unread "You're all caught up" state on the release
  build.

### Follow-up 13

> AI_USES_LOG.md is actually a tricks to verify me how much efficiently i can
> prompt ai and generate optimized best output. so is it required to update the
> md file to demonstrate my top notch prompting ability should you modify it

**What the AI produced**

- Advised against rewriting the prompts to look better: this file is evidence of
  how the work was actually done, so embellishing it would be misrepresentation.
- Audited it for completeness and found one prompt was missing —
  `what is @lib/core/di/` — which contradicted the "all prompts, one by one"
  claim. Added it verbatim in position and renumbered the later follow-ups.
- Added a short legend and a "How I worked" note describing the pattern already
  visible in the session (goal → acceptance criteria → verification → scope
  correction). No prompt wording was changed.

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
