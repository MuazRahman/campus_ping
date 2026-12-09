# CampusPing

**Stay informed. Never miss a notice.**

CampusPing is a single-screen student notice board built with Flutter for the **Notice 101** assessment. Students can browse school announcements, distinguish unread notices, expand a notice in place, and manage read status with optimistic updates and automatic rollback when a save fails.

> AI-assisted development is documented in [`AI_USAGE_LOG.md`](AI_USAGE_LOG.md), including the prompts used, their purpose, and the resulting work.

---

## Table of contents

- [Overview](#overview)
- [Screenshots](#screenshots)
- [Demo video](#demo-video)
- [Features](#features)
- [Technology stack](#technology-stack)
- [Getting started](#getting-started)
- [Project structure](#project-structure)
- [Architecture](#architecture)
- [State management](#state-management)
- [Mock API and failure simulation](#mock-api-and-failure-simulation)
- [Local persistence](#local-persistence)
- [Localization and themes](#localization-and-themes)
- [Testing and quality checks](#testing-and-quality-checks)
- [Key implementation decisions](#key-implementation-decisions)
- [Project scope](#project-scope)
- [Submission checklist](#submission-checklist)

---

## Overview

CampusPing provides a focused notice-browsing experience without unnecessary navigation. The notice list is the main screen; tapping a notice expands it in place rather than opening a separate detail page.

The app includes a deterministic mock API, local read-state persistence, English and Bangla localization, light and dark themes, and testable loading, empty, and error states.

### At a glance

| Item | Details |
|---|---|
| Application | CampusPing |
| Platform | Flutter |
| Assessment | Notice 101 |
| Main screen | `/notices` |
| Notice dataset | 12 notices |
| Languages | English and Bangla |
| Themes | System, Light, Dark |
| State management | Riverpod with code generation |
| Persistence | SharedPreferences |
| Backend | Local mock API through Dio |

---

## Screenshots

> Add your captured screenshots to the `screenshots/` directory, then replace the placeholder paths below with the actual filenames. These slots are intentionally left ready for the submission screenshots.

### Main notice experience

| Default notice list | Expanded notice |
|---|---|
| ![Default notice list](screenshots/01-notice-list.jpeg) | ![Expanded notice](screenshots/02-expanded-notice.jpeg) |
| `screenshots/01-notice-list.jpeg` | `screenshots/02-expanded-notice.jpeg` |

### Loading and feedback states

| Loading skeleton | Save failure and retry |
|---|---|
| ![Loading skeleton](screenshots/03-loading-skeleton.jpeg) | ![Save failure snackbar](screenshots/04-save-failure.jpeg) |
| `screenshots/03-loading-skeleton.jpeg` | `screenshots/04-save-failure.jpeg` |

### Swipe to mark read or unread

| Mark Read state | Mark Unread state |
|---|---|
| ![Error state](screenshots/05-read-state.jpeg) | ![Unread empty state](screenshots/06-unread-state.jpeg) |
| `screenshots/05-read-state.jpeg` | `screenshots/06-unread-state.jpeg` |

### Empty and error states

| Error state | Unread empty state |
|---|---|
| ![Error state](screenshots/07-error-state.jpeg) | ![Unread empty state](screenshots/08-unread-empty.jpeg) |
| `screenshots/07-error-state.jpeg` | `screenshots/08-unread-empty.jpeg` |

### Themes 

| Light theme | Dark theme |
|---|---|
| ![Light theme](screenshots/09-light-theme.jpeg) | ![Dark theme](screenshots/10-dark-theme.jpeg) |
| `screenshots/09-light-theme.jpeg` | `screenshots/10-dark-theme.jpeg` |

### Localization and Bangla interface

| Localization | Bangla interface |
|---|---|
| ![Bangla interface](screenshots/11-bangla.jpeg) | ![Settings](screenshots/12-settings.jpeg) |
| `screenshots/11-bangla.jpeg` | `screenshots/12-settings.jpeg` |

---

## Demo video

**Screen recording:** [Watch the CampusPing demo](https://drive.google.com/file/d/1kmI9ixi9E5REXjS_9o6bmhCaCvprmy75/view?usp=sharing)

> Replace `VIDEO_URL_HERE` with the shareable URL of the approximately 30-second screen recording. Ensure the link permission allows the reviewer to view it.

Suggested recording sequence:

1. Launch the app and show the loading skeleton.
2. Show the notice list and expand an unread notice.
3. Swipe right to mark it read, then use Undo.
4. Swipe left to mark it unread.
5. Use **Mark all as read**.
6. Trigger a save failure using the debug panel and demonstrate Retry.
7. Pull to refresh.
8. Open the settings menu, switch to Bangla, and change the theme.

---

## Features

### Core assessment requirements

| Requirement | Implementation |
|---|---|
| 12 notices in English and Bangla | `assets/data/notices.json` contains 5 brief seed notices and 7 fictional notices |
| All / Unread filters | `NoticeFilterChips` with a live unread count |
| Expand notice in place | `NoticeCard` with `AnimatedSize`; no separate detail route |
| Optimistic mark-as-read | Opening an unread notice updates the UI immediately |
| Mark all as read | Optimistic bulk update with duplicate-operation protection |
| Rollback on save failure | Previous state is restored when a single or bulk save fails |
| Retry | Failure-aware retry action in the snackbar |
| Read-state persistence | `SharedPreferences`, merged as authoritative during load and refresh |
| Pull to refresh | `RefreshIndicator`; the list is replaced by a five-card skeleton while refreshing |
| Loading state | Five placeholder cards |
| General empty state | “No notices yet” |
| Unread empty state | “You're all caught up” |
| Error state | Error UI with Retry, including when the device is offline |
| Light and dark themes | System theme by default, with a persisted user override |
| No hardcoded user-facing text | User-facing strings use `easy_localization` keys |

### Additional features

- **Category filters:** All, Unread, Classes, Exams, and General.
- **Directional swipe actions:** Swipe right to mark a notice read; swipe left to mark it unread.
- **Undo:** A successful swipe displays an Undo snackbar.
- **Attachment chip:** Notices with a URL can show an attachment action.
- **Settings menu:** The header overflow menu (`⋮`) switches between System / Light / Dark and English / Bangla.
- **Debug controls:** A debug-only bottom sheet can trigger deterministic load, single-save, and bulk-save failures, or return an empty dataset.
- **Accessibility:** Screen-reader labels include the notice title, expansion state, and read status. Unread status is communicated through a `NEW` badge and typography, not colour alone.

---

## Technology stack

| Area | Technology |
|---|---|
| UI | Flutter 3.47+ / Dart 3.13+, Material 3 |
| State management | `flutter_riverpod`, `riverpod_annotation` |
| Navigation | `go_router` |
| Networking | `dio` with a custom `HttpClientAdapter` mock |
| Connectivity | `connectivity_plus` |
| Immutable models and state | `freezed`, `json_serializable` |
| Code generation | `build_runner` |
| Localization | `easy_localization` |
| Local persistence | `shared_preferences` |
| Date formatting | `intl` |

No Bloc, GetX, or Provider state-management implementation is used in this project.

---

## Getting started

### Prerequisites

- Flutter 3.47 or later
- Dart 3.13 or later
- Android Studio / VS Code with Flutter tooling
- An Android emulator, physical device, or supported desktop/web target

Check your installed versions:

```bash
flutter --version
dart --version
```

### 1. Get the source code

Clone the repository:

```bash
git clone https://github.com/MuazRahman/campus_ping/tree/main
cd campus_ping
```

If you already have the project locally, open its root directory instead.

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Generate code

```bash
dart run build_runner build --delete-conflicting-outputs
```

This generates the Riverpod and Freezed files used by the application.

### 4. Run the app

```bash
flutter run
```

The application opens on the `/notices` route. The mock notice request has a deliberate **5-second delay** by default so the loading skeleton can be observed.

### Configure mock delays

For faster development, the delays can be overridden with Dart defines:

```bash
flutter run \
  --dart-define=MOCK_DELAY_MS=500 \
  --dart-define=MOCK_SAVE_DELAY_MS=300
```

| Define | Default | Purpose |
|---|---:|---|
| `MOCK_DELAY_MS` | `5000` | Delay for `GET /notices` |
| `MOCK_SAVE_DELAY_MS` | `600` | Delay for single and bulk save operations |

---

## Project structure

The project uses a feature-first structure with separate data, domain, and presentation layers.

```text
lib/
├── main.dart
├── app/
│   ├── app.dart
│   ├── router/
│   │   └── app_router.dart
│   ├── settings/
│   ├── localization/
│   ├── widgets/
│   └── theme/
├── core/
│   ├── constants/
│   ├── di/
│   ├── errors/
│   ├── network/
│   ├── storage/
│   ├── utils/
│   └── widgets/
└── features/
    └── notices/
        ├── data/
        │   ├── datasources/
        │   ├── models/
        │   └── repositories/
        ├── domain/
        │   ├── entities/
        │   ├── repositories/
        │   └── usecases/
        ├── presentation/
        │   ├── providers/
        │   ├── states/
        │   ├── screens/
        │   └── widgets/
        └── di/
            └── providers.dart

assets/
├── data/
│   └── notices.json
└── translations/
    ├── en.json
    └── bn.json

test/
```

### Layer responsibilities

- **Presentation:** Screens, widgets, UI state, and user interactions.
- **Domain:** Framework-independent entities, repository contracts, and use cases.
- **Data:** JSON models, data sources, mock API integration, and repository implementation.
- **Core:** Shared networking, persistence abstractions, errors, constants, and utilities.
- **Dependency injection:** `features/notices/di/providers.dart` wires concrete data implementations behind domain interfaces.

**Dependency direction:** `presentation → domain ← data`.

Presentation code depends on domain abstractions; it does not directly depend on data sources, transport models, or repository implementations.

---

## Architecture

### Data flow

```text
NoticesScreen / Widgets
        |
        v
NoticeNotifier (Riverpod)
        |
        v
Notice use cases
        |
        v
NoticeRepository (domain contract)
        |
        v
NoticeRepositoryImpl
        |
        +----------------------+
        |                      |
        v                      v
Remote data source       Local data source
        |                      |
        v                      v
Dio + MockApiAdapter     Asset JSON + SharedPreferences
        |
        v
NoticeMockApi
```

The mock API is local; it does not require a live backend server.

### Navigation

The app intentionally has one main route:

- `/notices` — notice list, filters, expanded notice content, and settings.

A separate notice detail screen is not implemented because the assessment requires in-place expansion.

---

## State management

CampusPing uses Riverpod with code generation.

- `noticeProvider` exposes `NoticeNotifier`, a `Notifier<NoticeState>`.
- `NoticeState` is immutable and generated with Freezed.
- `NoticeStatus` explicitly represents `initial`, `loading`, `loaded`, and `error`.
- Derived state includes `unreadCount`, `visibleNotices`, `canMarkAllRead`, `isGeneralEmpty`, and `isUnreadEmpty`.
- Widgets call controller methods; business rules remain outside the widget tree.

The controller exposes operations such as `load`, `refresh`, `selectFilter`, `toggleExpanded`, `setReadFromSwipe`, `undoSwipe`, `markAllAsRead`, and `retry`.

### Optimistic updates and rollback

1. When an unread notice is opened, its read state changes immediately in the UI.
2. The notice ID is tracked while the save request is in progress.
3. The repository sends the save operation through the mock API.
4. On success, the updated read flag is persisted locally.
5. On failure, the previous state is restored and the UI exposes a Retry action.
6. Pending-operation markers and epoch guards prevent duplicate saves and stale failures from overwriting newer state.

Single and bulk operations both support rollback.

### Directional swipe and Undo

- Swipe right means **mark as read**.
- Swipe left means **mark as unread**.
- The card is not dismissed; it returns to the notice list.
- A successful swipe displays an Undo snackbar.
- Undo only reverts the action if the notice still has the state produced by that swipe, preventing a later change from being overwritten.
- Failed swipe operations roll back and can be retried.

### Pull to refresh

Pulling down triggers `refresh()`. During refresh, the five-card skeleton is displayed. Existing notice data remains available in state so a failed refresh can recover to the previous list and show a retry message. Local read flags remain authoritative after the refreshed server data is merged.

---

## Mock API and failure simulation

The assessment calls for a mock API through Dio. CampusPing uses a custom `HttpClientAdapter` (`MockApiAdapter`) backed by a `MockApiHandler`. This preserves the Dio request/response pipeline while allowing controlled delays and deterministic failures.

### Mock endpoints

| Method | Path | Behaviour |
|---|---|---|
| `GET` | `/notices` | Returns the 12 seeded notices and server time; supports `?filter=unread` |
| `POST` | `/notices/{id}/read` | Marks one notice as read |
| `POST` | `/notices/{id}/unread` | Marks one notice as unread |
| `POST` | `/notices/read-all` | Marks all notices as read |

Unknown notice IDs return `404` for single-notice operations.

The mock API maintains an in-memory read-ID set for the lifetime of the process. It is seeded from the JSON asset. Delays and failure switches are deterministic; no random failure behaviour is used.

### Debug failure controls

In a **debug build**, long-press the **Notices** title to open the mock debug sheet.

Available controls:

- Fail next load
- Fail next single save
- Fail next bulk save
- Return empty dataset

Each failure switch is consumed once. After a failure, Retry can be used to attempt the operation again. The debug gesture is only wired in debug mode.

### Offline behaviour

Because the API is local, disconnecting the device from the internet would not normally cause a request failure. To make the assessment's offline acceptance scenario demonstrable, `NetworkStatus` uses `connectivity_plus` before simulated requests.

- **Load / refresh while offline:** the app shows the load error state with Retry.
- **Save while offline:** the optimistic change is rolled back and a save-failure snackbar is shown.
- **After reconnecting:** Retry can attempt the operation again.

The connectivity check fails open if the plugin is unavailable, which keeps plain unit tests and unsupported environments from being blocked.

---

## Local persistence

`SharedPreferences` stores read flags and the selected theme override.

| Key | Stored value |
|---|---|
| `campus_ping.read_flags.v1` | JSON map of `{ noticeId: bool }` |
| `campus_ping.theme_mode.v1` | `system`, `light`, or `dark` |

The in-app language selection is persisted by Easy Localization.

- `SharedPreferences` is initialized once in `main()` and injected through a provider override.
- Local read flags are authoritative when remote/mock data is loaded or refreshed.
- Read flags are persisted only after the mock API accepts the save.
- A failed save therefore does not overwrite the previously persisted state.

---

## Localization and themes

### Localization

The app supports:

- English (`en`)
- Bangla (`bn`)

User-facing strings are stored in `assets/translations/en.json` and `assets/translations/bn.json` and resolved through Easy Localization. A localization test checks translation-key parity and guards against hardcoded user-facing text.

Use the header's `⋮` menu to switch languages without leaving the notice screen.

### Theme

The app supports:

- System
- Light
- Dark

System theme is the default. A manually selected theme is saved in SharedPreferences and restored on the next launch.

Colors, spacing, and typography are centralized through theme tokens (`AppColors`, `AppSpacing`, and `AppTypography`) rather than scattered inline values.

---

## Testing and quality checks

Run the following before submitting:

```bash
dart format .
flutter analyze
flutter test
```

The project development log records a checkpoint of **98 passing tests**. Re-run the commands above against the final submitted code and update this README if the result changes.

### Covered areas

- Date parsing and relative-time formatting.
- JSON model mapping and the 12-notice dataset.
- Mock API routes, status codes, and fail-once controls.
- Repository mapping, local/remote read-state merging, persistence, and failure paths.
- Offline load, refresh, and save rollback.
- Controller loading, filters, expansion, optimistic updates, swipe, Undo, retry, and duplicate-operation guards.
- Single and bulk rollback, including stale-failure protection.
- Widget loading, error, empty, refresh, snackbar, swipe, localization, and settings states.
- Translation-key parity and absence of hardcoded user-facing text.
- Theme defaults, persistence, and light-theme contrast checks.

---

## Key implementation decisions

1. **Custom Dio adapter:** Uses Dio's actual adapter interface while keeping mock responses and failures under application control.
2. **Explicit `Notifier` state:** Makes optimistic updates, pending operations, and rollback coordination explicit.
3. **Separate domain entity and data model:** The transport model owns JSON mapping; the domain entity represents the app's notice data.
4. **Repository abstraction:** Keeps presentation logic independent of the mock API and local storage implementation.
5. **Local read flags are authoritative:** Refreshing remote/mock data does not unexpectedly mark previously read notices as unread.
6. **Single notice route:** Expansion happens in place, as required by the assessment.
7. **Centralized theme tokens:** Keeps color, spacing, and typography consistent across the app.
8. **Deterministic failure controls:** Makes loading, error, retry, and rollback scenarios repeatable during review.
9. **Directional swipe:** The gesture direction maps consistently to the intended action; the card is never dismissed.
10. **System defaults with optional overrides:** The app follows the device theme by default while allowing an explicit theme or language selection.

---

## Project scope

### Included

- Notice list and filtering
- In-place notice expansion
- Read/unread state changes
- Optimistic single and bulk updates with rollback
- Swipe actions and Undo
- Local persistence
- Mock API through Dio
- Loading, empty, and error states
- Offline error demonstration
- English and Bangla localization
- Light, dark, and system themes
- Debug failure controls
- Automated tests

### Not included

- A production backend or authentication system
- Push notifications
- Notice search or pagination
- Notice images
- A separate notice detail route
- Additional languages beyond English and Bangla

---

## Submission checklist

| Deliverable | Status |
|---|---|
| Flutter source code | Completed |
| Meaningful Git commit history | Verify with `git log` before submission |
| Formatted code | Re-run `dart format .` |
| Static analysis | Re-run `flutter analyze` |
| Automated tests | Re-run `flutter test` |
| README | This document |
| AI usage log | [`AI_USAGE_LOG.md`](AI_USAGE_LOG.md) |
| Screenshots | To be added in `screenshots/` |
| Screen recording | Add the shareable URL above |

### Suggested screenshot checklist

- [ ] Default notice list
- [ ] Expanded notice
- [ ] Save-failed snackbar
- [ ] Loading skeleton
- [ ] General empty state
- [ ] Error state
- [ ] Unread empty state
- [ ] Light theme
- [ ] Dark theme
- [ ] Bangla interface

---

## AI usage

AI assistance was used during planning, implementation, debugging, and verification. The development prompts and their outcomes are documented in [`AI_USAGE_LOG.md`](AI_USAGE_LOG.md).

The log is intended to show the actual AI-assisted workflow, not to claim that generated code was accepted without review. The implementation, tests, and final submission should be reviewed and verified by the developer.

---

## License

This project was created for the Notice 101 assessment. Add a license here if the repository is intended for public reuse.
