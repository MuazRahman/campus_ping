# CampusPing

A single-screen student notice board built with Flutter for the **Notice 101**
assessment. Students see school announcements, can tell unread notices apart at
a glance, expand a notice in place, and mark notices read optimistically with
automatic rollback when a save fails.

> AI assistance is documented prompt-by-prompt in [AI_USAGE_LOG.md](AI_USAGE_LOG.md).

---

## 1. Feature overview

### Core (all mandatory requirements)

| Requirement | Implementation |
|---|---|
| 12 notices, English + Bangla | `assets/data/notices.json` (5 brief seeds + 7 fictional) |
| All / Unread filters, live unread count | `NoticeFilterChips`, `NoticeState.unreadCount` |
| Expand in place, no detail route | `NoticeCard` + `AnimatedSize`; only one card open at a time |
| Optimistic mark-as-read on open | `NoticeNotifier.toggleExpanded` → `_setRead` |
| Mark all read (optimistic) | `NoticeNotifier.markAllAsRead`, disabled while in flight |
| Single + bulk rollback | Snapshot restore on failure |
| Retry from snackbar | `FailureKind`-aware `NoticeNotifier.retry` |
| Duplicate-operation protection | Per-notice `pendingSaveIds` + epoch guards |
| Persisted read state | `SharedPreferences`, merged as authoritative on load/refresh |
| Pull-to-refresh | `RefreshIndicator` on the list and both empty states; the skeleton replaces the list while the request runs |
| Skeleton loading (5 s) | `NoticeSkeleton`, 5 placeholder cards on initial load, refresh and retry |
| General empty state | "No notices yet" |
| Unread empty state | "You're all caught up", filter stays selected |
| Error state + Retry | `NoticeErrorState` — shown for mock load failures and for an offline device (airplane mode) |
| Light + dark, system default | `AppTheme.light` / `.dark`; system by default, persisted override from the header menu |
| Deterministic debug failures | `MockApiControls` (fail-once, no randomness) |
| No hardcoded user-facing text | 100 % `easy_localization` keys (enforced by a test) |

### Bonus (implemented)

- **Category filter chips** (All / Unread / Classes / Exams / General) — FR-20.
- **Directional swipe** — FR-21, optional in the brief. Swipe right to mark a
  notice read, swipe left to mark it unread. The action is optimistic with the
  same rollback/Retry guarantees as a tap, and a successful swipe shows an
  **Undo** snackbar that restores the previous state.
- **Attachment chip** with tooltip for notices carrying a URL — FR-22.
- **Debug bottom sheet** for exercising every failure state without code changes.
- **Settings menu (⋮)** in the header for switching theme (System / Light / Dark)
  and language (English / বাংলা) without leaving the screen. The theme choice is
  persisted; language uses Easy Localization's own persistence.
- **Accessibility**: screen-reader labels include the notice title, expansion
  state and read/unread status; unread is also conveyed by a `NEW` badge and
  font weight, never by colour alone.

---

## 2. Technology stack

| Area | Choice |
|---|---|
| UI | Flutter 3.47 / Dart 3.13, Material 3 |
| State | `flutter_riverpod` + `riverpod_annotation` code generation |
| Navigation | `go_router` (single `/notices` route) |
| Networking | `dio` with a custom `HttpClientAdapter` mock |
| Connectivity | `connectivity_plus` — an offline device surfaces the load error / save rollback |
| Models / state | `freezed` + `json_serializable` (generated only by build_runner) |
| Localization | `easy_localization` (English + Bangla) |
| Persistence | `shared_preferences` |
| Dates | `intl` |

No Bloc, GetX, Provider or other state-management package is used.

---

## 3. Getting started

### Prerequisites

- Flutter 3.47+ (Dart 3.13+)
- A device/emulator, or `-d windows` / `-d chrome`

### Run

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

The app targets `/notices` and loads its mock data after a deliberate
**5-second** delay so the skeleton state can be inspected.

### Faster mock responses while developing

Both delays are compile-time values (`--dart-define`):

```bash
# 500 ms load delay, 300 ms save delay
flutter run --dart-define=MOCK_DELAY_MS=500 --dart-define=MOCK_SAVE_DELAY_MS=300
```

| Define | Default | Purpose |
|---|---|---|
| `MOCK_DELAY_MS` | `5000` | `GET /notices` delay (skeleton visibility) |
| `MOCK_SAVE_DELAY_MS` | `600` | Single/bulk save delay (optimistic update + rollback window) |

### Quality gates

```bash
dart format .
flutter analyze                       # expects: No issues found!
flutter test                           # 98 unit / widget / integration / localization tests
```

---

## 4. Project structure

```
lib/
├── main.dart                        # SharedPreferences override + ProviderScope
├── app/
│   ├── app.dart                     # MaterialApp.router, themes, localization
│   ├── router/app_router.dart       # go_router configuration (/notices only)
│   ├── settings/                    # persisted ThemeMode controller
│   ├── localization/                # Easy Localization config + extensions
│   ├── widgets/                     # settings overflow menu (theme + language)
│   └── theme/                       # AppColors, AppSpacing, AppTypography, AppTheme
├── core/
│   ├── constants/                   # route, asset paths, SharedPreferences keys, delays
│   ├── di/                          # SharedPreferences + LocalStorageService providers
│   ├── errors/                      # Failure / AppException
│   ├── network/                     # Dio factory, MockApiHandler, MockApiAdapter
│   ├── storage/                     # LocalStorageService (read flags only)
│   ├── utils/                       # DateTimeFormatter (relative labels)
│   └── widgets/                     # AppSnackbar, AppLoadingIndicator
└── features/notices/
    ├── data/
    │   ├── datasources/             # mock API, remote (Dio), local (asset + prefs)
    │   ├── models/                  # NoticeModel (Freezed + JSON)
    │   └── repositories/            # NoticeRepositoryImpl
    ├── domain/
    │   ├── entities/                # Notice (immutable)
    │   ├── repositories/            # NoticeRepository (interface)
    │   └── usecases/                # NoticeUseCases
    ├── presentation/
    │   ├── providers/               # NoticeNotifier (Riverpod codegen)
    │   ├── states/                  # NoticeState (Freezed), filters, status
    │   ├── screens/                 # NoticesScreen
    │   └── widgets/                 # header, chips, list, card, states, debug panel
    └── di/providers.dart            # composition root (data wired behind interfaces)
```

**Dependency direction:** `presentation → domain ← data`. Presentation imports
domain entities, state, use cases and DI providers — never a datasource, model
or repository implementation. `di/providers.dart` is the only place that knows
the concrete data classes.

---

## 5. State management

- A generated `noticeProvider` exposes `NoticeNotifier`, a
  `Notifier<NoticeState>` (not `AsyncNotifier`). The explicit `NoticeStatus`
  enum (`initial/loading/loaded/error`) plus Freezed fields such as
  `pendingSaveIds` and `bulkSaveInProgress` make each UI state unambiguous.
- `NoticeState` is immutable (Freezed) and derives everything the UI needs:
  `unreadCount`, `visibleNotices`, `canMarkAllRead`, `isGeneralEmpty`,
  `isUnreadEmpty`.
- Widgets call controller methods only (`load`, `refresh`, `selectFilter`,
  `toggleExpanded`, `setReadFromSwipe`, `undoSwipe`, `markAllAsRead`, `retry`);
  business rules never live in the widget tree.

### Optimistic updates and rollback

1. Tapping an unread card expands it, flips `isRead` in state immediately and
   adds the id to `pendingSaveIds`.
2. The save runs through the repository. On success the flag is persisted.
3. On failure the card is rolled back to unread and a `save` failure is exposed;
   the screen shows the dark-navy snackbar with an amber **RETRY** action.
4. Repeated taps reuse the pending marker, so one notice can never fire two
   saves. Each save carries an epoch; a stale failure cannot roll back a newer
   bulk success, and a bulk snapshot rollback is only applied by the latest bulk
   operation.
5. Swipes use the same path with an explicit target state:
   `setReadFromSwipe(id, isRead)` ignores no-ops and in-flight saves, applies the
   flip optimistically, and on success returns `true` so the screen can show the
   **Undo** snackbar. Undo only reverts if the notice still shows the state that
   swipe produced, so a later change is never clobbered. A failed swipe rolls
   back and exposes a `save` failure whose `targetRead` lets Retry re-apply the
   exact direction.

### Pull-to-refresh

`RefreshIndicator` triggers `refresh()`, which sets `NoticeStatus.loading` and
`isRefreshing`. The body swaps the list for the same 5-card skeleton used on
initial load, matching the brief's required states ("refresh in progress").
Previous notices stay in state, so a failed refresh falls back to the existing
list plus a RETRY snackbar instead of an error screen. Local read flags are
merged as authoritative, and the selected filter plus expanded card survive the
round trip.

---

## 6. Mock API

The assessment asks for a mock adapter on top of Dio. `dio_http_mock_adapter`
does not exist on pub.dev (the real package is `http_mock_adapter`), so the app
uses a **custom Dio `HttpClientAdapter`** (`MockApiAdapter`) backed by a
`MockApiHandler`. This keeps the genuine Dio pipeline (status codes, headers,
`DioException` handling) while giving full control over delays and failures.

Endpoints served by `NoticeMockApi`:

| Method | Path | Behaviour |
|---|---|---|
| `GET` | `/notices` | Returns the 12 seeded notices + `server_time`; supports `?filter=unread` |
| `POST` | `/notices/{id}/read` | Marks one notice read; `404` for unknown ids |
| `POST` | `/notices/{id}/unread` | Marks one notice unread; `404` for unknown ids |
| `POST` | `/notices/read-all` | Marks all notices read; returns `{ "updated": n }` |

The fake API keeps an in-memory `_readIds` set for the process lifetime,
seeded from `is_read` in the JSON asset. Delays and failures are deterministic —
there is no randomness anywhere.

### Debug failure switches

In a **debug build**, long-press the **"Notices"** title to open the mock debug
sheet:

- Fail next load
- Fail next single save
- Fail next bulk save
- Return empty dataset

Every switch is **fail-once** and resets itself after firing, so a Retry can
succeed without changing anything else. The sheet is unreachable in release
builds because the gesture callback is only wired under `kDebugMode`.

### Offline behaviour

The data is served by a local mock, so simply unplugging the network would not
normally change anything. To honour the brief's acceptance test ("turn off the
internet to see the error state"), `NetworkStatus` (`connectivity_plus`) is
checked before every simulated request:

- **Load / refresh offline** → `FailureKind.load` → full error state with
  **Retry**. Reconnect and tap **Retry** → the list loads.
- **Save offline** → rollback plus the "Couldn't mark as read/unread" snackbar
  with **Retry**.

`ConnectivityNetworkStatus` reads the real device state and fails **open**: if
the plugin is unavailable (plain unit tests), the mock API answers normally.

---

## 7. Local persistence

Read flags are stored under the key `campus_ping.read_flags.v1` as a JSON map
`{ noticeId: bool }`. The explicit theme override is stored under
`campus_ping.theme_mode.v1` (`system` / `light` / `dark`); the in-app language
choice is persisted by Easy Localization.

- `SharedPreferences` is created once in `main()` and injected via a provider
  override.
- Locally stored flags are **authoritative** when server data is merged, so a
  refresh or app restart cannot resurrect a notice the student already read.
- Flags are written only **after** the mock server accepts the change. A failed
  save therefore leaves the previously persisted state untouched, matching the
  rollback shown in the UI.

---

## 8. Key implementation decisions

1. **Custom Dio adapter over a fake class.** The brief permits a plain fake;
   the PRD asks for a mock adapter. A custom `HttpClientAdapter` satisfies both
   and avoids a dependency on a package that does not exist.
2. **Explicit controller instead of `AsyncNotifier`.** Optimistic writes,
   per-item pending sets and epoch-based stale-failure guards need more control
   than `AsyncValue` provides.
3. **Domain entity separate from the transport model.** `NoticeModel` owns
   snake_case JSON; `Notice` is the stable domain shape. Read state is injected
   during mapping so the repository can apply local flags.
4. **Local flags are authoritative; remote failures never mutate storage.**
   The repository is the only place where merging and persistence happen.
5. **`published_at` stays a time-of-day string.** The brief's schema is kept
   verbatim; relative labels (`2 h ago`, `Yesterday`, `Mon`) are derived in the
   presentation layer by `DateTimeFormatter`/`RelativeTimeL10n`.
6. **One configurable delay.** 5 s by default for the loading demonstration,
   overridable at compile time for comfortable development.
7. **Wrap, don't scroll, the filter chips.** Matches the supplied wireframe
   (two rows on narrow phones).
8. **No detail route at all.** The router contains exactly one route; expansion
   is local widget state driven by `expandedNoticeId`.
9. **Theme tokens instead of inline values.** `AppColors` is a `ThemeExtension`;
   widgets read `context.colors`, spacing comes from `AppSpacing`, and text
   styles from `AppTypography`. No widget hardcodes brand colours.
10. **Deterministic failures only.** The debug switches mutate explicit
    booleans consumed once by the mock API.
11. **Settings live in an overflow menu, not an AppBar or Drawer.** The
    wireframe's custom header is preserved, the app keeps its single route, and
    the system theme/locale remain the default until the student explicitly
    chooses otherwise.
12. **Directional swipe instead of a toggle.** Right always means read and left
    always means unread, matching the physical gesture to the intent. The
    direction mapping never changes mid-animation, no-op directions snap back
    silently, and every card keeps the same gesture map while a save is in
    flight. The card is never dismissed; it always returns to the list.
13. **Directional swipe lives beside tap, not instead of it.** Tapping still
    expands and marks read, so the mandatory flow is untouched; swipe is an
    additive, optional path routed through the same controller guarantees.
14. **Light palette tuned for readable contrast.** The brief's starting
    secondary grey (`#98A2B3`) is only ~2.6:1 on white, which made read titles,
    metadata and icons look washed out. It is darkened to `#5B6B76` (≥4.5:1 on
    every light surface), the page background is lightly tinted so white cards
    stand out, and the card border is strengthened. The brand cyan is unchanged.
15. **Connectivity is checked, then the mock answers.** Because the mock is
    local, `connectivity_plus` is consulted first so airplane mode still produces
    the required error state and rollback. It fails open, so tests and platforms
    without the plugin are never blocked.

---

## 9. What was intentionally cut

- ~~**Swipe to mark read/unread with undo (FR-21)**~~ — implemented after the
  first delivery; see the directional swipe note in §1 and §8.
- **Separate notice detail screen** — explicitly forbidden by the brief.
- **Notice images, search, pagination, push notifications** — out of scope.
- **Localization beyond English/Bangla** — not required.
- **Backend integration** — the brief requires a mock API.

## 10. What I would do with more time

- Per-filter empty states ("No exam notices") instead of the generic state.
- Golden tests for light/dark and en/bn at phone size, wired into CI.
- Integration tests that cold-start the app to prove persistence end-to-end.
- Animate the unread count and card expansion with shared-axis transitions.
- Adaptive layout (tablet two-pane) and a real backend behind the same
  repository interface.

---

## 11. Submission assets

| Asset | Status |
|---|---|
| Source code | ✅ |
| ≥3 meaningful Git commits | ✅ (see `git log`) |
| Clean `flutter analyze` + formatted code | ✅ |
| README | ✅ |
| `AI_USAGE_LOG.md` | ✅ |
| Screenshots (all required states, one phone) | ⏳ to be captured by the submitter |
| ~30 s screen recording | ⏳ to be recorded by the submitter |

Required screenshots: default list, expanded card, save-failed snackbar,
loading skeleton, general empty, error, unread empty, light theme, dark theme,
English, Bangla. Suggested flow for the recording: cold start → skeleton →
list → expand an unread notice → swipe right to mark read and Undo → swipe left
to mark unread → mark all read → trigger a save failure with the debug sheet →
Retry → pull-to-refresh → open the ⋮ menu → switch to Bangla → switch theme
(Light/Dark).

---

## 12. Test coverage

`flutter test` runs 98 tests:

- **Core**: time parsing, relative labels, invalid input.
- **Integration**: the real provider graph (bundled asset → mock API → Dio
  adapter → repository → `SharedPreferences`) loads 12 notices, persists read
  flags and keeps them after a simulated restart (fresh container), and turns an
  offline device into a typed failure that recovers once reconnected.
- **Data**: JSON model mapping, mock API routes/status codes/fail-once
  switches, repository merging, persistence, failure paths, offline load/refresh
  and offline save rollback, 12-record dataset.
- **Controller**: load, filters, expansion, optimistic read, directional swipe,
  undo, no-op/in-flight swipe guards, single/bulk rollback, retry, duplicate-tap
  protection, stale-failure guard, empty states.
- **Widgets**: header, chips, cards, expansion, snackbar + Retry, swipe right /
  left with Undo, failed swipe rollback, all five UI states, pull-to-refresh
  (including the skeleton shown while refreshing), Bangla rendering, category
  filtering, and the settings menu (language switches in place, theme override
  updates state).
- **Localization**: en/bn key parity, every `.tr()` key exists, no hardcoded
  user-facing `Text('…')` literals.
- **Theme**: palettes, WCAG AA contrast for light secondary text on every
  surface, card/background separation, contrast separation of unread surfaces,
  type scale, snackbar colours, default `ThemeMode.system`, and a persisted
  override that survives a simulated restart.
