# Product Requirements Document (PRD)
# CampusPing — Student Notice Board Application

**Project Name:** CampusPing  
**Assessment Reference:** Notice 101  
**Version:** 2.0  
**Platform:** Android (Flutter)  
**Framework:** Flutter / Dart 3  
**Architecture:** Feature-First, Layered Architecture  
**State Management:** Riverpod with Code Generation  
**Target Users:** Students

---

# 1. Project Overview

## 1.1 Product Description

CampusPing is a lightweight student notice board application that allows students to view school announcements, identify unread notices, and read complete announcements without navigating to another screen.

The application provides a single-screen experience featuring expandable notice cards, read/unread management, filtering, pull-to-refresh, and persistent read status.

The primary objective is to build a polished, responsive, and reliable notice board while demonstrating professional Flutter development practices, including:

- Riverpod state management.
- Repository pattern.
- Feature-first architecture.
- Optimistic UI updates.
- Error handling and rollback.
- Local data persistence.
- Localization.
- Centralized theme management.

## 1.2 Problem Statement

Students frequently miss important announcements because they cannot easily distinguish new notices from previously read notices.

Traditional notice boards may also require unnecessary navigation to view complete announcement details.

CampusPing solves these problems through:

1. Clearly distinguishable unread notices.
2. Expandable notice cards.
3. Instant read-status updates.
4. Dynamic unread-count tracking.
5. Unread filtering.
6. Automatic rollback when saving fails.
7. Persistent read status across application restarts.

## 1.3 Product Goals

- Provide a simple, single-screen notice board.
- Make unread notices immediately recognizable without depending on color alone.
- Display complete notice details through expandable cards.
- Implement optimistic read-status updates.
- Handle failed operations with proper rollback.
- Preserve read status after application restarts.
- Support Bangla and English.
- Support light and dark themes.
- Maintain clean, maintainable, and scalable code architecture.

## 1.4 Project Scope

### Core Features

- Notice listing.
- All and Unread filters.
- Dynamic unread count.
- Expandable notice cards.
- Optimistic mark-as-read.
- Mark all as read.
- Rollback and retry.
- Pull-to-refresh.
- Skeleton loading.
- Empty state.
- Error state.
- Local persistence.
- English and Bangla localization.
- Light and dark themes.
- Debug failure simulation.

### Optional Features

Implement only after all core requirements are completed:

- Category filters.
- Swipe to mark read/unread with undo.
- Attachment chips for notices containing links.

### Out of Scope

- Authentication.
- User registration.
- Real backend integration.
- Push notifications.
- Notice creation or administration.
- Real-time synchronization.
- External API keys.

---

# 2. Mandatory Technology Stack

The following technologies are mandatory. Do not replace them with alternative libraries.

| Technology | Package | Purpose |
|---|---|---|
| Flutter | Flutter SDK | Application framework |
| Dart | Dart 3 | Programming language |
| Riverpod | flutter_riverpod | State management |
| Riverpod Annotation | riverpod_annotation | Provider annotations |
| Riverpod Generator | riverpod_generator | Provider code generation |
| GoRouter | go_router | Navigation and routing |
| Dio | dio | HTTP client |
| Dio Mock Adapter | dio_http_mock_adapter | Mock HTTP responses |
| Freezed | freezed | Immutable models and states |
| Freezed Annotation | freezed_annotation | Freezed annotations |
| JSON Serializable | json_serializable | JSON serialization |
| Build Runner | build_runner | Code generation |
| Easy Localization | easy_localization | Bangla and English localization |
| Shared Preferences | shared_preferences | Local persistence |

## 2.1 Riverpod Implementation Rules

Use `flutter_riverpod` with `riverpod_annotation` and generated providers.

Requirements:

- Use `@riverpod` annotations.
- Use `@Riverpod(keepAlive: true)` where persistent provider lifecycle is required.
- Use `AsyncNotifier` or `Notifier` for application state management as appropriate.
- Use generated providers instead of manually maintaining repetitive provider declarations.
- Keep business logic inside feature controllers/providers.
- Keep widgets focused on rendering UI and handling user interactions.
- Use `ref.watch()` for reactive state consumption.
- Use `ref.read()` for invoking controller actions.
- Avoid unnecessary provider fragmentation.

Use Freezed for immutable models and complex state classes.

Generated files must be produced through build_runner. Never manually edit generated files.

## 2.2 GoRouter Rules

Use GoRouter even though the initial application has only one primary screen.

Initial route:

`/notices`

Requirements:

- Configure routes centrally.
- Keep navigation separate from UI widgets.
- Do not introduce a separate notice-detail route.
- Expanding a notice must happen inside its existing card.

## 2.3 Dio Rules

Use Dio for all mock API communication.

Requirements:

- Configure a centralized Dio client.
- Implement a mock adapter.
- Keep API requests inside data sources.
- Configure request delays.
- Support deterministic failure simulation.
- Handle API exceptions and convert them into application-level failures.

Do not place Dio requests inside widgets or presentation screens.

## 2.4 Freezed Rules

Use Freezed for:

- Notice models.
- Immutable notice entities where appropriate.
- Application state.
- API response models where beneficial.

Use JSON serialization for API data.

Example conceptual model:

```dart
@freezed
abstract class NoticeModel with _$NoticeModel {
  const factory NoticeModel({
    required String id,
    required String category,
    required String titleEn,
    required String titleBn,
    required String bodyEn,
    required String bodyBn,
    required String publishedAt,
    required bool isRead,
  }) = _NoticeModel;

  factory NoticeModel.fromJson(Map<String, dynamic> json) =>
      _$NoticeModelFromJson(json);
}
```

Adapt the exact implementation to the installed Freezed version.

---

# 3. Design System and UI Guidelines

## 3.1 Design Direction

**Visual mood:** Calm, clean, modern, minimal, and professional.

The interface should look like a modern educational mobile application.

Avoid:

- Excessive gradients.
- Unnecessary shadows.
- Overly colorful components.
- Large decorative illustrations.
- Complicated navigation.
- Unnecessary animations.
- Excessive card decoration.

The interface should prioritize readability and information hierarchy.

## 3.2 Color Palette

Use the assessment's suggested palette.

| Token | Color | Purpose |
|---|---|---|
| Primary | #0891B2 | Primary buttons and accents |
| Unread Surface | #E6F6FA | Unread notice background |
| Dark Text | #0F2530 | Primary text |
| Error | #E5484D | Error indicators |
| White | #FFFFFF | Light background |
| Light Surface | #F3F4F6 | Secondary surfaces |
| Secondary Text | #98A2B3 | Metadata and supporting text |

These values are starting design tokens, not permission to hardcode colors in widgets.

All colors must be accessed through the centralized theme system.

## 3.3 Centralized Theme Architecture

Create:

- AppColors
- AppTheme
- AppSpacing
- AppTypography

Responsibilities:

**AppColors**
- Define semantic color tokens.
- Provide light and dark color schemes.
- Define primary, secondary, background, surface, error, and text colors.

**AppSpacing**
- Define reusable spacing values.
- Follow a 4-point spacing system.
- Prevent arbitrary spacing values throughout the application.

**AppTypography**
- Define text styles.
- Configure title, body, metadata, button, and label typography.
- Support Bangla and English font rendering.

**AppTheme**
- Build ThemeData for light and dark modes.
- Centralize component styling.
- Configure cards, buttons, chips, inputs, snackbars, and other Material components.

### Mandatory Theme Rules

1. Never hardcode colors inside individual widgets.
2. Never scatter arbitrary padding and spacing values throughout the codebase.
3. Use `Theme.of(context)` and centralized theme extensions/tokens.
4. Every reusable component must respect the active theme.
5. Light and dark modes must both be visually complete.
6. Do not use colors that become unreadable in dark mode.
7. Unread status must remain recognizable in both themes.

## 3.4 Theme Mode Behavior

Use Flutter's `ThemeMode.system` as the default.

Expected behavior:

- System light mode → Application light theme.
- System dark mode → Application dark theme.

Keep the architecture ready for a future manual theme preference, but do not build an unnecessary settings screen for this assessment.

## 3.5 Typography

Use a consistent sans-serif font with English and Bangla glyph coverage.

Recommended hierarchy:

| Component | Font Size | Weight |
|---|---:|---|
| Screen title | 22 px | Bold |
| Notice title | 14–15 px | Semi-bold |
| Notice body | 14 px | Regular |
| Metadata | 12 px | Regular |
| Filter label | 12–13 px | Medium |
| Badge | 11 px | Bold |
| Empty heading | 16 px | Semi-bold |

Use a Bangla-compatible font fallback.

Ensure Bengali text does not become clipped or display incorrectly.

## 3.6 Spacing System

Use a consistent 4-point spacing scale.

Suggested tokens:

- `xs`: 4 px
- `sm`: 8 px
- `md`: 12 px
- `lg`: 16 px
- `xl`: 20 px
- `xxl`: 24 px
- `section`: 32 px

Suggested screen measurements:

- Horizontal padding: 16 px.
- Header-to-filter spacing: 16 px.
- Filter gap: 8 px.
- Notice card gap: 10 px.
- Notice card internal padding: 12 px.
- Card radius: 12 px.
- Filter radius: 18 px.

All spacing must come from AppSpacing.

---

# 4. Application Navigation and Screen Structure

## 4.1 Navigation

The application contains one primary screen:

**Notices Screen**

Route:

`/notices`

Use GoRouter for routing.

There must not be a separate notice details page.

## 4.2 Screen Composition

The Notices Screen consists of:

1. System status bar.
2. Application header.
3. Mark All Read action.
4. Filter chips.
5. Notice list.
6. Expandable notice cards.
7. Snackbar overlay when needed.

## 4.3 Required Screen States

All states belong to the same screen.

1. Default Notices.
2. Notice Opened.
3. Save Failed with Rollback.
4. Loading.
5. General Empty.
6. Error.
7. Unread Empty.

---

# 5. Detailed UI Component Specifications

## 5.1 Application Header

Position: Top of the screen.

Layout:

- Left: Notices title.
- Right: Mark all read action.

### Screen Title

Text key:

`notices`

Visual specifications:

- 22 px.
- Bold.
- Primary text color.
- Left aligned.

### Mark All Read Button

Text key:

`mark_all_read`

Visual specifications:

- 13 px.
- Semi-bold.
- Primary cyan.
- Text button.
- No unnecessary background.

Behavior:

1. User taps the action.
2. Capture previous read states.
3. Immediately mark all unread notices as read.
4. Update the unread count.
5. Remove NEW badges.
6. Execute the bulk-save operation.
7. Retain the new state if successful.
8. Restore the previous state if unsuccessful.
9. Display a retry snackbar.

Disable repeated interaction while the operation is in progress.

Hide or disable the action when there are no unread notices.

## 5.2 Filter Chips

Default filters:

- All.
- Unread.

Optional filters:

- Exams.
- Classes.
- General.

Layout:

- Horizontal.
- Compact pill-shaped chips.
- Approximately 30–34 px high.
- 8 px horizontal gap.
- 12 px horizontal internal padding.

Selected style:

- Cyan background.
- White text.
- No visible border.

Unselected style:

- Transparent or theme surface.
- Secondary text.
- 1 px theme outline.

### Unread Count

Display:

`Unread (2)`

The count must be derived from the notice collection.

Never maintain a separate manually updated unread counter.

### Filter Behavior

All:
- Show every notice.

Unread:
- Show only `isRead == false`.

Category:
- Show notices matching the selected category.

When filters change:

- Update the visible list immediately.
- Do not navigate.
- Preserve correct unread count.
- Keep the selected filter active.

If the user opens a notice while Unread is active, it becomes read and disappears from the filtered list.

## 5.3 Notice List

Use a vertically scrollable list.

Recommended widget:

`ListView.separated`

Requirements:

- Consistent spacing.
- Stable keys using notice IDs.
- Smooth scrolling.
- Pull-to-refresh support.
- Efficient rendering.
- No unnecessary full-screen rebuilds.

Sort notices by publication time, newest first.

## 5.4 Notice Card

Each notice has two states:

- Unread.
- Read.

### Card Layout

Use a horizontal arrangement.

**Left: Category Icon**

- 40–44 px square.
- Rounded background.
- Light cyan in the light theme.
- Theme-compatible surface in dark mode.

**Center: Notice Information**

- Title.
- Publication time.
- Category.

**Right: Status**

- NEW badge for unread notices.
- No badge for read notices.

### Unread Appearance

- Clearly emphasized title.
- Semi-bold font.
- Visible NEW badge.
- Distinct unread surface.
- Optional unread indicator dot.

Unread status must not depend exclusively on background color.

### Read Appearance

- Regular-weight title.
- Muted metadata.
- No NEW badge.
- Reduced visual emphasis.

Maintain accessible text contrast.

### Notice Metadata

Example:

`2 h ago · Exams`

Display:

- Relative publication time.
- Category label.
- Separator.

Use secondary typography.

### Category Icon Mapping

- Classes: School or people icon.
- Exams: Document or clipboard icon.
- General: Announcement icon.

Keep icon dimensions consistent.

## 5.5 Expanded Notice Card

When a notice is tapped:

1. Expand the selected card.
2. Show the full notice body.
3. Mark the notice as read immediately.
4. Remove its NEW badge.
5. Update unread count.
6. Begin saving the read state.

### Expanded Layout

Keep the original card header.

Below the header:

- Subtle divider.
- Full notice body.
- Optional attachment chip.
- Appropriate vertical spacing.

Body requirements:

- Multiple-line support.
- Natural text wrapping.
- English and Bangla support.
- Readable line height.
- Theme-based text styling.

### Expansion Rules

- Only one notice may be expanded at a time.
- Tapping the expanded card collapses it.
- Tapping another card expands that card.
- The previous card collapses.
- Use AnimatedSize or equivalent.
- Animation duration: approximately 200–300 ms.

Do not create a new route or screen.

### Read Behavior

Opening an unread notice triggers an optimistic update.

The UI must update before the repository operation completes.

If saving fails:

- Restore the previous unread state.
- Restore the NEW badge.
- Update the unread count.
- Show a snackbar.
- Keep the notice expanded if practical.

## 5.6 Snackbar — Save Failure

Message key:

`save_failed`

Suggested displayed text:

"Couldn't mark as read"

Action key:

`retry`

Visual design:

- Dark navy background.
- White text.
- Rounded corners.
- Contrasting Retry action.
- Bottom placement.
- Respect system insets.

Behavior:

1. Display failure feedback.
2. Restore the previous notice state.
3. Allow Retry.
4. Retry executes the repository operation.
5. Success updates the read state.
6. Failure preserves the correct state and displays feedback again.

Never show raw exception messages or stack traces.

## 5.7 Loading State

Use skeleton placeholders.

Keep the header and filter area visible.

Display approximately four skeleton cards.

Each skeleton card contains:

- Square icon placeholder.
- Long title placeholder.
- Short metadata placeholder.

Use subtle theme-based placeholder colors.

Do not replace the entire screen with a circular progress indicator.

### Loading Timing

The assessment specifies a 5-second loading verification in its state requirements, while another section describes an approximately half-second mock response.

Therefore:

- Make the delay configurable.
- Use 5 seconds for the formal loading acceptance test.
- Allow a shorter delay for normal development if needed.
- Ensure skeletons remain visible until the configured request completes.

## 5.8 General Empty State

Display when the API successfully returns no notices.

Components:

1. Announcement icon.
2. Circular light-cyan background.
3. Heading: No notices yet.
4. Description: New notices from your school show up here.

Suggested measurements:

- Icon container: 80–88 px.
- Heading: 16 px bold.
- Description: 13 px.
- Center alignment.

## 5.9 Unread Empty State

When there are no unread notices, display:

Heading:

"You're all caught up"

Description:

"You've read all the latest notices."

Keep the Unread filter selected.

Do not display the general empty-state message in this situation.

## 5.10 Error State

Display when fetching notices fails.

Components:

1. Warning icon in an error-tinted circular background.
2. Heading: Couldn't load notices.
3. Description: Check your connection and try again.
4. Retry button.

Retry button:

- Cyan background.
- White text.
- Rounded pill.
- Compact dimensions.

Behavior:

- Trigger a fresh repository request.
- Display loading skeletons while retrying.
- Display notices after success.
- Display error state again after failure.

## 5.11 Pull to Refresh

Implement using RefreshIndicator.

Behavior:

1. User pulls downward.
2. Trigger fresh GET request.
3. Display refresh indicator.
4. Fetch updated notices.
5. Merge local read flags.
6. Update the list.
7. Handle errors gracefully.

Do not overwrite persisted read flags with outdated mock API data.

---

# 6. Functional Requirements

| ID | Requirement | Priority |
|---|---|---|
| FR-01 | Repository-based notice fetching | Must |
| FR-02 | Display all notices | Must |
| FR-03 | All/Unread filtering | Must |
| FR-04 | Dynamic unread count | Must |
| FR-05 | Expand notices in place | Must |
| FR-06 | Optimistic mark-as-read | Must |
| FR-07 | Mark all read | Must |
| FR-08 | Rollback after failed saves | Must |
| FR-09 | Prevent duplicate operations | Must |
| FR-10 | Persist read flags | Must |
| FR-11 | Pull-to-refresh | Must |
| FR-12 | Skeleton loading | Must |
| FR-13 | General empty state | Must |
| FR-14 | Error state and retry | Must |
| FR-15 | English and Bangla | Must |
| FR-16 | Light and dark themes | Must |
| FR-17 | Debug failure switches | Must |
| FR-18 | Category filtering | Optional |
| FR-19 | Swipe with undo | Optional |
| FR-20 | Attachment chips | Optional |

---

# 7. Data Model and Mock Dataset

## 7.1 Notice Model

Create an immutable Notice model using Freezed.

Fields:

| Field | Type | Description |
|---|---|---|
| id | String | Unique identifier |
| category | String | classes, exams, general |
| titleEn | String | English title |
| titleBn | String | Bangla title |
| bodyEn | String | English description |
| bodyBn | String | Bangla description |
| publishedAt | String | Publication time |
| isRead | bool | Read status |
| attachmentUrl | String? | Optional attachment |

Use proper JSON serialization.

Keep model responsibilities limited to data representation, serialization, and immutable updates.

Do not put UI or API request logic inside models.

## 7.2 Mock Data

The assessment provides five complete records.

Preserve these records:

1. n_001 — Class rescheduled.
2. n_002 — Holiday notice.
3. n_003 — Exam reminder.
4. n_004 — App update available.
5. n_005 — Live class recording available.

The assessment requires 12 records but provides only five.

Create seven additional fictional records following the same schema.

Ensure:

- Both languages are populated.
- Categories are distributed reasonably.
- Some notices are read.
- Some notices are unread.
- Publication times are available.
- All records have unique IDs.

All data must be fictional.

---

# 8. Mock API Specification

No real backend is required.

Use Dio with a mock adapter.

Load initial notice data from a local JSON asset.

## 8.1 Endpoints

### GET /notices

Returns all notices.

Response:

```json
{
  "server_time": "2026-12-09T10:00:00Z",
  "notices": []
}
```

### GET /notices?filter=unread

Returns only unread notices.

### POST /notices/{id}/read

Marks a notice as read.

Response:

```json
{
  "id": "n_001",
  "is_read": true
}
```

### POST /notices/read-all

Marks all notices as read.

Response:

```json
{
  "updated": 4
}
```

## 8.2 Mock API Responsibilities

- Load JSON data.
- Maintain in-memory read status.
- Simulate request delays.
- Process read-status updates.
- Return updated data.
- Support deterministic failure simulation.

Keep mock API logic separate from repository logic.

## 8.3 Debug Failure Switches

Implement debug-only switches for:

- Fail next load.
- Fail next single-save.
- Fail next bulk-save.

Rules:

- Each switch fails exactly one corresponding operation.
- Reset the switch automatically after failure.
- Do not generate random failures.
- Do not expose debugging controls in production builds.

---

# 9. Optimistic Update and Rollback

This is the most important business requirement.

## 9.1 Single Notice Update

When an unread notice is opened:

1. Capture its previous state.
2. Update `isRead` to true immediately.
3. Update the UI.
4. Recalculate unread count.
5. Start repository save.
6. Retain state on success.
7. Restore previous state on failure.
8. Show Retry snackbar.

## 9.2 Bulk Update

When Mark All Read is tapped:

1. Capture all previous read statuses.
2. Update all notices to read.
3. Set unread count to zero.
4. Execute bulk repository operation.
5. Retain state on success.
6. Restore the snapshot on failure.
7. Display Retry snackbar.

## 9.3 Concurrency Protection

Prevent:

- Repeated taps on the same notice.
- Duplicate save requests.
- Multiple simultaneous bulk operations.
- Conflicting operations on the same notice.
- Older failed operations overwriting newer successful states.

Use operation tracking keyed by notice ID and a bulk-operation lock.

Keep rollback scoped to the operation's original state snapshot.

---

# 10. Local Persistence

Use SharedPreferences.

Persist read status using notice IDs.

Example:

```json
{
  "n_001": true,
  "n_002": false,
  "n_003": true
}
```

Rules:

1. Load persisted read flags at application startup.
2. Fetch notices from the mock API.
3. Merge persisted flags into fetched notices.
4. Treat locally saved read status as authoritative.
5. Save successful read-state changes.
6. Restore the previous persisted state when saving fails.
7. Preserve read status during refresh.
8. Avoid storing unnecessary notice content in SharedPreferences.

Read status must survive application restarts.

---

# 11. Localization — Mandatory English and Bangla Support

Use `easy_localization`.

Supported locales:

- English: `en`
- Bangla: `bn`

Create:

```text
assets/
  translations/
    en.json
    bn.json
```

## 11.1 No Hardcoded User-Facing Text

This is a mandatory architectural rule.

Every user-facing string must come from localization files.

This includes:

- Screen titles.
- Button labels.
- Filter labels.
- Notice categories.
- Empty-state messages.
- Error messages.
- Snackbar messages.
- Retry actions.
- Dialog messages if any.
- Attachment labels.
- Accessibility labels.
- Tooltips.
- Validation messages.

Never write user-facing strings directly inside widgets.

Incorrect:

```dart
Text('Mark all read')
```

Correct:

```dart
Text('mark_all_read'.tr())
```

Use the appropriate translation mechanism for text parameters and pluralization where needed.

## 11.2 Translation Keys

Include at least:

```json
{
  "app_name": "CampusPing",
  "notices": "Notices",
  "mark_all_read": "Mark all read",
  "all": "All",
  "unread": "Unread",
  "new": "NEW",
  "no_notices": "No notices yet",
  "no_notices_description": "New notices from your school show up here",
  "all_caught_up": "You're all caught up",
  "all_caught_up_description": "You've read all the latest notices.",
  "load_error": "Couldn't load notices",
  "load_error_description": "Check your connection and try again.",
  "retry": "Retry",
  "save_failed": "Couldn't mark as read",
  "classes": "Classes",
  "exams": "Exams",
  "general": "General"
}
```

Create corresponding Bangla translations with identical keys.

Do not mix translation logic into domain entities.

Select localized notice fields in the presentation layer based on the current locale.

## 11.3 Localization Requirements

- Proper Bangla text rendering.
- Correct font fallback.
- No clipped Bengali characters.
- Consistent layout across both languages.
- Appropriate text wrapping.
- Localized categories.
- Localized application messages.
- Support dynamic language switching if implemented.

---

# 12. Complete Project Architecture

Use feature-first architecture with three clearly separated layers:

1. Data.
2. Domain.
3. Presentation.

Presentation must never import the data layer directly.

The repository interface belongs to the domain layer.

The repository implementation belongs to the data layer.

## 12.1 Recommended File Structure

```text
lib/
│
├── main.dart
│
├── app/
│   ├── app.dart
│   │
│   ├── router/
│   │   └── app_router.dart
│   │
│   ├── theme/
│   │   ├── app_theme.dart
│   │   ├── app_colors.dart
│   │   ├── app_spacing.dart
│   │   └── app_typography.dart
│   │
│   └── localization/
│       └── localization_config.dart
│
├── core/
│   ├── constants/
│   │   └── app_constants.dart
│   │
│   ├── errors/
│   │   ├── app_exception.dart
│   │   └── failure.dart
│   │
│   ├── network/
│   │   ├── dio_client.dart
│   │   └── mock_api_adapter.dart
│   │
│   ├── storage/
│   │   └── local_storage_service.dart
│   │
│   ├── utils/
│   │   └── date_time_formatter.dart
│   │
│   └── widgets/
│       ├── app_snackbar.dart
│       └── app_loading_indicator.dart
│
├── features/
│   │
│   └── notices/
│       │
│       ├── data/
│       │   ├── datasources/
│       │   │   ├── notice_local_datasource.dart
│       │   │   ├── notice_remote_datasource.dart
│       │   │   └── notice_mock_api.dart
│       │   │
│       │   ├── models/
│       │   │   ├── notice_model.dart
│       │   │   ├── notice_model.freezed.dart
│       │   │   └── notice_model.g.dart
│       │   │
│       │   └── repositories/
│       │       └── notice_repository_impl.dart
│       │
│       ├── domain/
│       │   ├── entities/
│       │   │   ├── notice.dart
│       │   │   └── notice.freezed.dart
│       │   │
│       │   ├── repositories/
│       │   │   └── notice_repository.dart
│       │   │
│       │   └── usecases/
│       │       ├── get_notices.dart
│       │       ├── mark_notice_as_read.dart
│       │       ├── mark_all_as_read.dart
│       │       └── refresh_notices.dart
│       │
│       └── presentation/
│           │
│           ├── providers/
│           │   ├── notice_provider.dart
│           │   └── notice_provider.g.dart
│           │
│           ├── states/
│           │   └── notice_state.dart
│           │
│           ├── screens/
│           │   └── notices_screen.dart
│           │
│           └── widgets/
│               ├── notices_header.dart
│               ├── notice_filter_chips.dart
│               ├── notice_list.dart
│               ├── notice_card.dart
│               ├── expanded_notice_content.dart
│               ├── notice_skeleton.dart
│               ├── notice_empty_state.dart
│               ├── notice_error_state.dart
│               ├── unread_count_badge.dart
│               └── attachment_chip.dart
│
└── generated/
    └── assets.dart
```

Generated files should be created by the appropriate generators. Do not manually create or modify their contents.

## 12.2 Architecture Responsibilities

### Application Layer

**main.dart**

- Initialize Flutter.
- Initialize Easy Localization.
- Initialize SharedPreferences.
- Initialize application dependencies.
- Run ProviderScope.
- Start the application.

**app.dart**

- Configure MaterialApp.router.
- Configure GoRouter.
- Configure supported locales.
- Configure localization delegates.
- Configure light and dark themes.
- Configure ThemeMode.system.

**app_router.dart**

- Define `/notices`.
- Centralize route configuration.
- Avoid navigation logic inside notice cards.

### Theme Layer

**app_colors.dart**

- Centralized semantic color definitions.
- Light and dark color palettes.

**app_spacing.dart**

- Centralized spacing tokens.
- Reusable dimensions.

**app_typography.dart**

- Centralized text styles.
- Bangla-compatible typography.

**app_theme.dart**

- Light ThemeData.
- Dark ThemeData.
- Material component styling.

### Core Layer

**dio_client.dart**

- Configure Dio.
- Configure timeouts.
- Register mock adapter.
- Centralize network configuration.

**mock_api_adapter.dart**

- Intercept API requests.
- Simulate responses.
- Apply request delays.
- Trigger debug failures.

**local_storage_service.dart**

- Read saved read flags.
- Save updated read flags.
- Provide storage abstraction.

**failure.dart**

- Define application failure types.

**app_exception.dart**

- Handle data-layer exceptions.

**app_snackbar.dart**

- Provide reusable snackbar presentation.

### Notices Data Layer

**notice_model.dart**

- Freezed data model.
- JSON serialization.

**notice_local_datasource.dart**

- Load JSON data.
- Access local persistence.
- Read and write local read flags.

**notice_remote_datasource.dart**

- Implement Dio operations.
- Fetch notices.
- Mark individual notices read.
- Mark all notices read.

**notice_mock_api.dart**

- Maintain in-memory mock state.
- Simulate API operations.
- Apply deterministic changes.

**notice_repository_impl.dart**

- Implement repository contract.
- Coordinate data sources.
- Merge remote and local read status.
- Handle persistence.
- Convert exceptions into failures.

### Notices Domain Layer

**notice.dart**

- Define Notice entity.
- Keep it independent of Flutter and Dio.

**notice_repository.dart**

- Define abstract repository operations.

**get_notices.dart**

- Fetch all notices.

**mark_notice_as_read.dart**

- Mark one notice as read.

**mark_all_as_read.dart**

- Perform bulk read operation.

**refresh_notices.dart**

- Handle notice refresh.

Keep use cases focused. Avoid unnecessary abstraction if a simple repository call is sufficient.

### Notices Presentation Layer

**notice_provider.dart**

- Manage application notice state.
- Handle fetching.
- Handle filtering.
- Handle expansion.
- Handle optimistic updates.
- Handle rollback.
- Handle retries.
- Calculate derived state.

**notice_state.dart**

- Define immutable presentation state.
- Store notice collection.
- Store selected filter.
- Store expanded notice ID.
- Represent loading and error conditions.
- Track active operations.

**notices_screen.dart**

- Compose the primary screen.
- Watch Riverpod state.
- Display the correct screen state.
- Handle pull-to-refresh.

**notice_card.dart**

- Display notice information.
- Handle read/unread appearance.
- Trigger expansion.

**expanded_notice_content.dart**

- Display full notice body.
- Display optional attachment.

**notice_filter_chips.dart**

- Render filters.
- Handle filter selection.

**notice_skeleton.dart**

- Render loading placeholders.

**notice_empty_state.dart**

- Render general and unread-specific empty states.

**notice_error_state.dart**

- Render errors and Retry.

---

# 13. Riverpod State Management Architecture

Use Riverpod with code generation.

Recommended implementation:

- Repository provider.
- Main notice controller.
- Derived filtered notice state.
- Derived unread count.
- Operation tracking.

Use `@riverpod` annotations.

Use generated provider declarations.

## 13.1 Main Notice Controller

The main controller is responsible for:

- Initial fetching.
- Refreshing.
- Filtering.
- Expanding notices.
- Single optimistic read updates.
- Bulk optimistic read updates.
- Rollback.
- Retry.
- Concurrency protection.

Use `AsyncNotifier` or `Notifier` based on the state requirements.

The implementation must support both initial asynchronous loading and subsequent local state updates.

## 13.2 Provider Responsibilities

**noticeRepositoryProvider**

Provides the repository implementation.

**noticeProvider**

Manages the main notice state and user operations.

**noticeFilterProvider**

May be used if separating selected filter state improves maintainability.

**expandedNoticeProvider**

May be used if independent expansion state is necessary.

Avoid unnecessary providers when the main controller can handle related state cleanly.

## 13.3 Derived State

Calculate these values from the notice collection:

- Total notice count.
- Unread count.
- Read count.
- Filtered list.
- General empty state.
- Unread empty state.
- Mark All Read availability.

Do not store independently mutable copies of derived values.

---

# 14. Application Workflow

## 14.1 Initial Launch

1. Initialize Flutter.
2. Initialize dependencies.
3. Load persisted read flags.
4. Fetch notices from the mock API.
5. Display skeleton placeholders.
6. Receive mock API response.
7. Merge local read statuses.
8. Display notice list.
9. Calculate unread count.

## 14.2 Opening a Notice

1. User taps an unread notice.
2. Card expands.
3. Notice becomes read immediately.
4. NEW badge disappears.
5. Unread count decreases.
6. Repository operation begins.
7. Success retains state.
8. Failure restores state and shows snackbar.

## 14.3 Mark All Read

1. User taps Mark all read.
2. Capture previous state.
3. Optimistically update all notices.
4. Unread count becomes zero.
5. Execute bulk-save operation.
6. Retain state on success.
7. Restore previous state on failure.

## 14.4 Application Restart

1. Load saved read flags.
2. Fetch original notice data.
3. Merge saved flags.
4. Display correct read/unread state.

---

# 15. Testing Requirements

## 15.1 Unit Tests

Test:

- Notice JSON serialization.
- Repository fetching.
- Unread filtering.
- Local read-status merging.
- Single notice save.
- Bulk save.
- Rollback.
- Persistence.
- Retry.
- Concurrency protection.

## 15.2 Widget Tests

Test:

- Header.
- Mark All Read.
- Filter chips.
- Unread count.
- Unread card.
- Read card.
- Notice expansion.
- Snackbar.
- Loading skeleton.
- General empty state.
- Unread empty state.
- Error state.
- Retry button.

## 15.3 Localization Tests

Verify:

- English rendering.
- Bangla rendering.
- All translation keys exist.
- No missing translation keys.
- No hardcoded user-facing strings.
- No text overflow in either language.

## 15.4 Theme Tests

Verify:

- Light theme.
- Dark theme.
- System theme detection.
- Card colors.
- Filter chip colors.
- Text contrast.
- Snackbar styling.
- Empty and error states.

## 15.5 Manual Verification

1. Launch with a 5-second mock API delay.
2. Verify skeleton visibility throughout the delay.
3. Load all notices.
4. Select Unread.
5. Open an unread notice.
6. Verify immediate read update.
7. Verify unread count decreases.
8. Trigger single-save failure.
9. Verify rollback.
10. Retry and verify success.
11. Trigger bulk-save failure.
12. Verify complete rollback.
13. Retry bulk save.
14. Disconnect internet and test error state.
15. Reconnect and test Retry.
16. Test general empty state.
17. Test unread empty state.
18. Restart the application.
19. Verify read status persistence.
20. Switch English and Bangla.
21. Test light and dark modes.

---

# 16. Acceptance Criteria

## Core Functionality

- [ ] Notice data loads through a repository.
- [ ] Twelve fictional notices are available.
- [ ] All filter works.
- [ ] Unread filter works.
- [ ] Unread count is accurate.
- [ ] Read/unread cards are visually distinguishable.
- [ ] Notice cards expand in place.
- [ ] No separate detail screen exists.
- [ ] Optimistic read update works.
- [ ] Mark All Read works.
- [ ] Single-save rollback works.
- [ ] Bulk-save rollback works.
- [ ] Retry works.
- [ ] Duplicate operations are prevented.
- [ ] Read status survives application restart.

## UI States

- [ ] Loading skeleton works.
- [ ] General empty state works.
- [ ] Unread empty state works.
- [ ] Error state works.
- [ ] Retry works.
- [ ] Pull-to-refresh works.
- [ ] Snackbar displays correctly.

## Technology and Architecture

- [ ] flutter_riverpod is used.
- [ ] riverpod_annotation code generation is used.
- [ ] go_router is configured.
- [ ] dio is used for mock API operations.
- [ ] Freezed models and state are implemented.
- [ ] easy_localization is implemented.
- [ ] English and Bangla translations are complete.
- [ ] No hardcoded user-facing strings exist.
- [ ] Feature-first architecture is followed.
- [ ] Presentation does not directly import the data layer.
- [ ] Repository abstraction is implemented.

## Theme and Design

- [ ] Centralized AppColors.
- [ ] Centralized AppSpacing.
- [ ] Centralized AppTypography.
- [ ] Centralized AppTheme.
- [ ] Light theme works.
- [ ] Dark theme works.
- [ ] System theme detection works.
- [ ] No arbitrary hardcoded widget colors.
- [ ] No arbitrary scattered spacing values.
- [ ] Bangla typography renders correctly.

## Final Quality

- [ ] Code generation succeeds.
- [ ] `dart format .` completed.
- [ ] `flutter analyze` has no issues.
- [ ] Unit tests pass.
- [ ] Widget tests pass.
- [ ] Manual verification completed.

---

# 17. Final Submission Deliverables

The final repository must contain:

1. Complete Flutter source code.
2. At least three meaningful Git commits.
3. Clean `flutter analyze` output.
4. Properly formatted Dart code.
5. README documentation.
6. AI usage log.
7. Screenshots of every required UI state on one phone.
8. Approximately 30-second screen recording.

## README Documentation

Include:

- Project overview.
- Feature list.
- Technology stack.
- Installation instructions.
- How to run the application.
- Folder architecture explanation.
- State management explanation.
- Mock API explanation.
- Local persistence explanation.
- How to activate debug failure switches.
- Important implementation decisions.
- Features intentionally excluded.
- Future improvements.
- AI usage log.

## AI Usage Log

Create a separate file:

`AI_USAGE_LOG.md`

Record prompts individually, in the order they were used.

Include the actual prompts used during development rather than a generic summary.

---

# 18. Implementation Roadmap

Implement the application incrementally.

Do not generate the entire application in one step.

## Phase 1 — Project Foundation

- Create Flutter project.
- Configure dependencies.
- Establish folder architecture.
- Configure GoRouter.
- Configure Riverpod.
- Configure Freezed.
- Configure localization.
- Build theme system.
- Prepare mock JSON.

## Phase 2 — Data Layer

- Implement Dio client.
- Implement mock adapter.
- Implement mock API.
- Implement data sources.
- Implement repository.
- Implement local storage.
- Implement data merging.

## Phase 3 — Core UI

- Notices screen.
- Header.
- Filter chips.
- Notice list.
- Notice cards.
- Expanded card.
- Read/unread styling.

## Phase 4 — State Management

- Generated providers.
- Initial fetching.
- Filtering.
- Unread count.
- Expansion.
- Derived states.

## Phase 5 — Business Logic

- Optimistic single-save.
- Mark All Read.
- Rollback.
- Retry.
- Concurrency protection.
- Persistence.

## Phase 6 — UI States

- Loading skeleton.
- General empty state.
- Unread empty state.
- Error state.
- Pull-to-refresh.
- Snackbar.

## Phase 7 — Verification

- Unit tests.
- Widget tests.
- Localization tests.
- Theme tests.
- Failure simulation.
- Manual acceptance testing.

## Phase 8 — Finalization

- Format code.
- Run code generation.
- Run `flutter analyze`.
- Run tests.
- Prepare README.
- Prepare AI usage log.
- Capture screenshots.
- Record application demonstration.
- Complete Git commits.

**Priority:** Core functionality, optimistic updates, rollback, and persistence must be completed before optional features.

---

# 19. Mandatory Instructions for AI Coding Agents

Treat this PRD and the original Notice 101 assessment brief as the authoritative project requirements.

## Technology Restrictions

1. Use Flutter and Dart 3.
2. Use flutter_riverpod.
3. Use riverpod_annotation with code generation.
4. Use go_router.
5. Use Dio.
6. Use Freezed.
7. Use easy_localization.
8. Use SharedPreferences for local persistence.
9. Do not replace the specified stack with GetX, Bloc, Provider, or another alternative.

## Architecture Restrictions

1. Follow feature-first architecture.
2. Maintain data, domain, and presentation separation.
3. Presentation must not import the data layer.
4. Use repository abstractions.
5. Keep business logic outside widgets.
6. Use immutable models and states.
7. Generate required files through build_runner.
8. Do not manually modify generated files.

## UI Restrictions

1. Follow the supplied assessment wireframes.
2. Use reusable widgets.
3. Use centralized theme definitions.
4. Use centralized spacing tokens.
5. Support light and dark themes.
6. Use system theme detection by default.
7. Ensure Bangla and English render correctly.
8. Do not hardcode user-facing strings.
9. Avoid unnecessary screens and navigation.
10. Do not introduce features outside the defined scope before core completion.

## Business Logic Restrictions

1. Implement optimistic updates.
2. Implement rollback.
3. Protect against duplicate requests.
4. Preserve local read states.
5. Implement deterministic failure simulation.
6. Implement Retry.
7. Verify every important state.

## Development Workflow

- Inspect the project before modifying files.
- Implement one phase at a time.
- Explain important architecture decisions.
- Run code generation after model/provider changes.
- Test business logic before moving forward.
- Run formatting and static analysis.
- Do not claim functionality is complete without verifying it.

**Final objective:** Deliver a professional, maintainable Flutter application that satisfies every mandatory assessment requirement. Prioritize correctness, architectural quality, and a polished user experience over unnecessary complexity.