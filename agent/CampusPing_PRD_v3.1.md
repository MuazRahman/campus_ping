# Product Requirements Document (PRD)
# CampusPing — Student Notice Board Application

**Project Name:** CampusPing
**Assessment Reference:** Notice 101
**Version:** 3.1 (Revised implementation baseline)
**Source Documents:** Notice 101 assessment brief + CampusPing PRD v2.0 + OpenCode-generated PRD v3.0
**Platform:** Android (Flutter)
**Framework:** Flutter / Dart 3 (latest stable)
**Architecture:** Feature-First, Layered (data / domain / presentation)
**State Management:** Riverpod with Code Generation
**Target Users:** Students

---

## 0. How to Read This Document

- **§1–§4** — Product context, assessment requirements, technology stack.
- **§5–§7** — Design system, screen structure, pixel-level UI component specs (derived from the brief's wireframes).
- **§8–§11** — Functional requirements, data model, complete 12-record mock dataset, mock API spec.
- **§12–§14** — Business logic (optimistic updates, rollback, concurrency), persistence, localization.
- **§15–§17** — Architecture, Riverpod state design, application workflows.
- **§18–§21** — Testing, acceptance criteria, deliverables, roadmap.
- **§22** — Mandatory rules for AI coding agents.
- **§22** — **Reconciliation Log**: decisions made when the brief and earlier PRDs differ.

Where the Assessment Brief and earlier PRDs disagree, **§22 decides**. Where this document adds detail beyond the brief, it does so to remove ambiguity for implementers — it never reduces a mandatory requirement.

---

# 1. Project Overview

## 1.1 Product Description

CampusPing is a lightweight student notice board application. Students see school notices on a **single screen**, unread notices stand out at a glance, and tapping a notice **opens it in place** (the card expands to show the full text) and **marks it read instantly**. A failed save must **roll back kindly**: the item becomes unread again and a snackbar offers Retry — never a raw error.

The application provides a single-screen experience featuring expandable notice cards, read/unread management, filtering, pull-to-refresh, skeleton loading, and persistent read status.

The primary objective is to build a polished, responsive, and reliable notice board while demonstrating professional Flutter development practices:

- Riverpod state management with code generation.
- Repository pattern with strict layer separation.
- Feature-first architecture.
- Optimistic UI updates with rollback.
- Local data persistence.
- Localization (English + Bangla).
- Centralized theme management (light + dark).

> **Assessor's framing (brief, page 1):** *"Finishing the core well beats starting everything. Use AI tools as much as you like. You must be able to know about every file and every design choice you submit."*

## 1.2 Problem Statement

Students frequently miss important announcements because they cannot easily distinguish new notices from previously read notices. Traditional notice boards may also require unnecessary navigation to view complete announcement details.

CampusPing solves these problems through:

1. Clearly distinguishable unread notices (not by color alone).
2. Expandable notice cards — no detail screen.
3. Instant read-status updates on tap.
4. Dynamic unread-count tracking.
5. Unread filtering with a friendly "all caught up" empty view.
6. Automatic rollback when saving fails.
7. Persistent read status across application restarts.

## 1.3 Product Goals

- Provide a simple, single-screen notice board.
- Make unread notices immediately recognizable **without depending on color alone**.
- Display complete notice details through expandable cards.
- Implement optimistic read-status updates (single + bulk) with rollback.
- Preserve read status after application restarts.
- Support Bangla and English.
- Support light and dark themes with system detection.
- Handle all list/fetch states: Loading, Empty, Error (+ Unread-empty).
- Maintain clean, maintainable, and scalable code architecture.

## 1.4 Project Scope

### Core Features (Must Have)

- Notice listing fetched through a **repository** from a **mock API** (local JSON, delayed response).
- All / Unread filter chips with an **unread count badge**.
- Pull-to-refresh.
- Optimistic mark-as-read on open, and Mark all read, **both with rollback** if the mock save fails.
- Double-tap / duplicate-operation protection.
- Expand card in place (no separate detail screen).
- Read state survives app restart (local storage).
- Skeleton loading state.
- General empty state.
- Error state with Retry.
- Unread empty state ("You're all caught up").
- English and Bangla localization (`easy_localization`), no hard-coded user text.
- Light and dark themes, colors/spacing from the theme.
- Deterministic debug failure switches (next load / next save / next bulk save fails **once**).

### Optional Features (Bonus — only after all core requirements are complete)

- Category filter chips (Exams / Classes / General — visible in the wireframe, but classified as bonus by the brief).
- Swipe to mark read/unread with undo.
- Attachment chips for notices containing a link.

### Out of Scope

- Authentication, user registration.
- Real backend integration, real API keys.
- Push notifications, real-time synchronization.
- Notice creation or administration.
- Settings screen (theme/language switching UI) — architecture must *allow* it, but do not build it.

---

# 2. Assessment Brief — Authoritative Extract

This section mirrors `Assessment Brief.pdf` (Notice 101) so the PRD is self-contained. Text is quoted or closely paraphrased; the PDF remains the original source.

## 2.1 Goal (page 1)

> "A small notice board on a single screen. Students see notices, unread ones stand out, and tapping a notice opens it in place and marks it read straight away. A failed save must roll back kindly."

**Design direction:** Calm, clear and scannable. Unread items are obvious at a glance and read items fade back.

**Suggested palette:** `#0891B2` `#E6F6FA` `#0F2530` `#E5484D`

**Screens:** (1) Notices, (2) Notice opened (in place), (3) Save failed (rollback).

## 2.2 Required States (page 2)

> "Every list or fetch screen needs these."

1. **Loading State** — Display skeleton placeholders. Keep the Mock API call enabled with a **5-second delay**. Verify that skeleton loading remains visible during those 5 seconds.
2. **Empty State** — Comment out the Mock API response to trigger the empty state. Verify that the empty-state UI appears correctly.
3. **Error State** — Display error message with a Retry action. For this local mock-adapter implementation, use the deterministic fail-next-load switch to reproduce the error state; airplane mode does not affect local mock responses. Verify that Retry succeeds after the switch auto-resets.

**Expected Result:** All three states (Loading, Empty, Error) properly implemented and visually verified.

## 2.3 UI/UX Requirements (page 2)

- Unread is obvious **without colour alone**.
- Tapping a notice opens it in place (card expands to show full text) and marks it read instantly. The unread badge counts down at once.
- A failed save rolls back kindly: the item becomes unread again and a snackbar offers Retry. **No raw error.**
- Pull to refresh and skeletons. The Unread filter shows a friendly empty view ("You're all caught up").

## 2.4 Must Have / Bonus (page 3)

**Must have**
- Fetch notices through a repository from a mock API (the local JSON file, answered after 5 sec delay). *A Dio mock adapter is a good way; a plain fake class is fine too.*
- List with All / Unread filter chips and an unread count badge. Pull to refresh.
- Optimistic mark-as-read (on open) and Mark all read, both with rollback if the mock save fails. Protect against double taps.
- Tapping a notice expands it in place to show the full text. **No separate detail screen.** Read state survives an app restart (local storage).

**Bonus (optional)**
- Category filter chips.
- Swipe to mark read or unread with undo.
- Show an attachment chip when a notice has a link.

**Data**
- Mock JSON with **12 notices** in English and Bangla (category, time, read flag).
- No random errors: a small debug switch makes the next load or save **fail once**, so you can show the error state and the rollback.

## 2.5 Stack and Rules (page 3)

- Latest stable Flutter, Dart 3.
- `flutter_riverpod` with `riverpod_annotation` codegen, `go_router`, `dio`, `freezed`.
- Folders per feature: `features/<name>/{data,domain,presentation}`. **Screens never import the data layer.**
- Bangla and English with `easy_localization`. **No hard-coded user text.**
- Colours and spacing from the theme. Light and dark mode.
- Mock data only. No real API keys.

## 2.6 Deliverables (page 3)

- Git repo with **at least 3 meaningful commits**.
- `flutter analyze` clean, code formatted.
- README: how to run, key decisions, what you cut, what you would do with more time.
- **AI usage log in the README: all prompts in a file one by one.**
- Screenshots of every screen on one phone, plus a **30-second screen recording**.

## 2.7 Mock API Table (page 3)

| Call | Returns | Notes |
|---|---|---|
| `GET /notices` | 200 `{ server_time, notices: [...] }` | All notices, same shape |
| `GET /notices?filter=unread` | 200 | Only notices with `is_read: false` |
| `POST /notices/{id}/read` | 200 `{ id, is_read: true }` | Marks one notice as read |
| `POST /notices/read-all` | 200 `{ updated: <count> }` | Marks all notices as read |

**Keep the read state:** keep read flags in memory inside the mock API (after a successful read, the next GET returns the new state), **and** save them in local storage so they survive an app restart. All data is fictional.

> Note: the brief says a mock API answering after *"about half a second"* is acceptable so loading state is visible, while the states section mandates a **5-second** delay for verification. **Decision: see §22-D2 — the delay is a single configurable constant (5 s in verification builds, ~0.5 s during development).**

## 2.8 Wireframe Sheets (extracted from the PDF)

Two wireframe images are embedded in the brief. Their observable specifications are baked into §7:

**Sheet 1 — Screens**
1. **Notices:** status bar → header row (`Notices` bold left, `Mark all read` cyan right) → filter chips (`All` selected cyan pill, `Unread`, `Exams`, `Classes` — the chip row **wraps to a second line**) → stacked notice cards. Unread cards: bold title + cyan `New` badge + metadata `2 h ago · Exams`. Read cards: faded grey title, muted metadata, no badge.
2. **Notice opened (in place):** the tapped card keeps its header and expands below with the full body (wireframe shows body text lines), badge removed, unread count decremented; other cards follow beneath.
3. **Save failed (rollback):** card reverts to unread (badge restored) and a **dark navy snackbar** at the bottom shows `Couldn't mark as read` with an **amber/orange `RETRY`** action.

**Sheet 2 — States**
1. **Loading:** header visible; skeleton rows = rounded square icon placeholder + long title bar + short metadata bar (**5 skeletons** in the wireframe).
2. **Empty:** megaphone icon inside a light-cyan circle, heading **"No notices yet"**, description "New notices from your school show up here".
3. **Error:** warning-triangle icon inside a light-red circle, heading **"Couldn't load notices"**, description "Check your connection and try again.", cyan pill **Retry** button.

---

# 3. Mandatory Technology Stack

The following technologies are mandatory. **Do not replace them with alternative libraries** (no GetX, Bloc, Provider, etc.).

| Technology | Package | Purpose |
|---|---|---|
| Flutter | latest stable SDK | Application framework |
| Dart | Dart 3 | Programming language |
| Riverpod | `flutter_riverpod` | State management |
| Riverpod Annotation | `riverpod_annotation` | Provider annotations |
| Riverpod Generator | `riverpod_generator` | Provider code generation |
| GoRouter | `go_router` | Navigation and routing |
| Dio | `dio` | HTTP client (mock adapter transport) |
| Dio Mock Adapter | `http_mock_adapter` | Mock HTTP responses for Dio |
| Freezed | `freezed` | Immutable models and states |
| Freezed Annotation | `freezed_annotation` | Freezed annotations |
| JSON Serializable | `json_serializable` | JSON serialization |
| Build Runner | `build_runner` | Code generation |
| Easy Localization | `easy_localization` | Bangla and English localization |
| Shared Preferences | `shared_preferences` | Local persistence |

Dev/testing additions (permitted): `flutter_test`, `mocktail` (or `mockito`) for tests, `riverpod_generator`/`build_runner` dev deps.

## 3.1 Riverpod Implementation Rules

- Use `@riverpod` annotations and **generated** providers (`*.g.dart` from build_runner).
- Use `@Riverpod(keepAlive: true)` where a persistent provider lifecycle is required (e.g., repository, storage service).
- Use one generated `AsyncNotifier<NoticeState>` (or a generated `Notifier<NoticeState>` with an explicit fetch-status field) for the notice feature. Prefer `AsyncNotifier` when its loading/error lifecycle maps cleanly to the screen; use a Freezed state with explicit status when retaining existing data during refresh and rollback is clearer. Choose one approach, keep the controller cohesive, and explain the trade-off briefly in the README. Do not mix both patterns for the same state.
- Keep business logic in feature controllers/providers; widgets only render and forward user events.
- Use `ref.watch()` for reactive state, `ref.read()` for invoking actions.
- Avoid unnecessary provider fragmentation (§16.3).
- Freezed for immutable models and state classes. **Never hand-edit generated files.**

## 3.2 GoRouter Rules

- Single primary screen, route: `/notices` (initial route).
- Configure routes centrally in `app/router/app_router.dart`.
- **Do not introduce a notice-detail route.** Expansion happens inside the card.

## 3.3 Dio Rules

- Centralized Dio client (`core/network/dio_client.dart`) with timeouts and the mock adapter registered.
- API requests live **only** in data sources — never in widgets or screens.
- Configurable request delay; deterministic (not random) failure simulation.
- Transport/mock exceptions are converted into application-level `Failure` values at the repository boundary. UI code receives a safe failure type/message key, never a raw Dio exception.

## 3.4 Freezed Rules

Used for: notice model, domain entity, application state, API response wrappers.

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
    String? attachmentUrl,
  }) = _NoticeModel;

  factory NoticeModel.fromJson(Map<String, dynamic> json) =>
      _$NoticeModelFromJson(json);
}
```

Adapt syntax to the installed Freezed version (constructor/`fromJson` placement may differ between Freezed 2.x and 3.x — verify against the generated output, do not guess).

---

# 4. Design System and UI Guidelines

## 4.1 Design Direction

**Visual mood:** Calm, clear, scannable, modern, minimal, professional — a modern educational mobile application. Unread items are obvious at a glance; read items fade back.

**Avoid:** excessive gradients, unnecessary shadows, overly colorful components, large decorative illustrations, complicated navigation, unnecessary animations, excessive card decoration.

Priority: readability and information hierarchy.

## 4.2 Color Palette

| Token | Color | Purpose |
|---|---|---|
| `primary` | `#0891B2` | Primary buttons, accents, selected chips, `New` badge, `Mark all read` |
| `unreadSurface` | `#E6F6FA` | Unread notice background, icon tile background, empty-state circle |
| `darkText` | `#0F2530` | Primary text, snackbar background (dark navy) |
| `error` | `#E5484D` | Error indicators, error icon tint |
| `white` | `#FFFFFF` | Light background, text on dark |
| `lightSurface` | `#F3F4F6` | Secondary surfaces, skeleton bars |
| `secondaryText` | `#98A2B3` | Metadata, supporting text, read titles |
| `snackbarAction` | `#F5A623` (amber) | Snackbar `RETRY` action (per wireframe) |
| `errorSurface` | `#FDECEC` (derived) | Light-red circle behind error icon (per wireframe) |

These are **starting design tokens, not permission to hardcode colors in widgets.** Define the derived tokens (`errorSurface`, `snackbarAction`, dark-mode variants) in `AppColors` as part of the theme system.

### Dark-mode derived values (suggested)

| Token | Dark value | Purpose |
|---|---|---|
| `darkSurface` | `#11181C` / `#0F2530` | App background |
| `darkCard` | `#17262E` | Card surface |
| `unreadSurfaceDark` | `#0E2A33` | Unread card background (cyan-tinted, still distinct) |
| `primaryDark` | `#22B5D8` | Brightened cyan for AA contrast on dark |
| `secondaryTextDark` | `#8A97A3` | Metadata on dark |

Exact dark values are an implementation decision — but they must satisfy §4.6 rules.

## 4.3 Centralized Theme Architecture

Create exactly four theme files under `app/theme/`:

**`app_colors.dart` — AppColors**
- Semantic color tokens (light + dark palettes).
- Primary, secondary, background, surface, error, text, badge, snackbar tokens.
- Expose as `ThemeExtension` or static token class consumed via `Theme.of(context)`.

**`app_spacing.dart` — AppSpacing**
- 4-point spacing scale (§4.5). Prevents arbitrary spacing values.

**`app_typography.dart` — AppTypography**
- Text styles for title, body, metadata, button, label, badge.
- Bangla-compatible font rendering.

**`app_theme.dart` — AppTheme**
- `ThemeData light` and `ThemeData dark`.
- Centralized component styling: cards, chips, buttons, snackbars, skeletons, divider, icon tiles.

### Mandatory Theme Rules

1. Never hardcode colors inside individual widgets.
2. Never scatter arbitrary padding/spacing values; all spacing from `AppSpacing`.
3. Use `Theme.of(context)` / theme extensions.
4. Every reusable component respects the active theme.
5. Light and dark modes must both be visually complete.
6. No colors that become unreadable in dark mode.
7. Unread status remains recognizable in **both** themes.

## 4.4 Theme Mode Behavior

- Default: `ThemeMode.system`.
- System light → light theme; system dark → dark theme.
- Architecture ready for a future manual theme preference, but **no settings screen** in this assessment.

## 4.5 Typography

Consistent sans-serif font with English **and Bangla** glyph coverage (e.g., `Noto Sans Bengali` fallback or a font with Bengali coverage; verify rendering).

| Component | Font Size | Weight |
|---|---:|---|
| Screen title | 22 px | Bold |
| Notice title (unread) | 14–15 px | Semi-bold/Bold |
| Notice title (read) | 14–15 px | Regular |
| Notice body (expanded) | 14 px | Regular, line-height ~1.5 |
| Metadata | 12 px | Regular |
| Filter label | 12–13 px | Medium |
| Badge (`New`) | 11 px | Bold |
| Empty heading | 16 px | Semi-bold/Bold |
| Empty description | 13 px | Regular |
| Snackbar message | 13–14 px | Regular |
| Snackbar action | 13 px | Bold, uppercase (`RETRY`) |

- Bengali text must not clip or misrender; test line wrapping in `bn`.

## 4.6 Spacing System (4-point scale)

Tokens: `xs` 4 · `sm` 8 · `md` 12 · `lg` 16 · `xl` 20 · `xxl` 24 · `section` 32.

Screen measurements:

| Measurement | Value |
|---|---:|
| Horizontal page padding | 16 px |
| Header-to-filter spacing | 16 px |
| Filter chip gap (both axes, wrapping) | 8 px |
| Notice card gap | 10 px |
| Notice card internal padding | 12–16 px |
| Card radius | 12 px |
| Filter chip radius | 18 px (pill) |
| Icon tile size | 40–44 px, radius 10–12 px |
| Icon tile inner icon | 20–22 px |

All spacing must come from `AppSpacing`.

---



## 4.7 Accessibility and Responsive Behavior

- Interactive controls should provide a minimum 48 × 48 logical-pixel tap target where practical.
- Provide semantic labels that announce notice title and read/unread status to screen readers.
- Do not communicate read status, errors, or selection by color alone; pair color with text, icon, weight, or another visual cue.
- Maintain readable contrast in both themes and support larger system text without clipping or hiding essential actions.
- Verify the layout on at least one compact and one standard Android screen size. Avoid fixed heights for text-bearing cards.

# 5. Application Navigation and Screen Structure

## 5.1 Navigation

One primary screen: **Notices Screen**, route `/notices`, via GoRouter. **No notice-details page.**

## 5.2 Screen Composition (top → bottom)

1. System status bar (system-provided).
2. Application header (title + Mark all read).
3. Filter chips (wrapping row).
4. Notice list (scrollable, pull-to-refresh) — or skeleton/empty/error content.
5. Expandable notice cards.
6. Snackbar overlay when needed (bottom, above system insets).

## 5.3 Required Screen States (all on the same screen)

| # | State | Trigger |
|---|---|---|
| 1 | Default notices | Successful fetch with ≥1 visible notice |
| 2 | Notice opened | Card tapped → expands + marked read |
| 3 | Save failed + rollback | Mock save fails (debug switch) |
| 4 | Loading (skeletons) | Initial fetch / retry / refresh in progress |
| 5 | General empty | API returns 0 notices |
| 6 | Error | Fetch fails (debug switch or real no-network) |
| 7 | Unread empty | Unread filter active, 0 unread notices |

---

# 6. Functional Requirements

| ID | Requirement | Priority |
|---|---|---|
| FR-01 | Repository-based notice fetching from mock API | Must |
| FR-02 | Display all notices (12 records, newest first) | Must |
| FR-03 | All / Unread filtering | Must |
| FR-04 | Dynamic unread count derived from collection | Must |
| FR-05 | Expand notices in place (no detail route) | Must |
| FR-06 | Optimistic mark-as-read on open | Must |
| FR-07 | Mark all read (optimistic, bulk) | Must |
| FR-08 | Rollback after failed single and bulk saves | Must |
| FR-09 | Prevent duplicate operations (double taps, in-flight saves) | Must |
| FR-10 | Persist read flags (survive restart) | Must |
| FR-11 | Pull-to-refresh (merges local read flags) | Must |
| FR-12 | Skeleton loading state (≥5 s verification) | Must |
| FR-13 | General empty state | Must |
| FR-14 | Error state + Retry | Must |
| FR-15 | English + Bangla, no hard-coded user text | Must |
| FR-16 | Light + dark themes, system detection | Must |
| FR-17 | Deterministic debug failure switches (fail-once each) | Must |
| FR-18 | Unread empty state ("You're all caught up") | Must |
| FR-19 | Unread distinguishable without color alone | Must |
| FR-20 | Category filter chips | Optional |
| FR-21 | Swipe to mark read/unread with undo | Optional |
| FR-22 | Attachment chips | Optional |

---

# 7. Detailed UI Component Specifications

> Derived from the brief's two wireframe sheets (§2.8) plus the v2.0 PRD. Where the wireframe is observable, it wins.

## 7.1 Application Header

Layout: single row — **left:** screen title; **right:** Mark all read action.

**Screen title**
- Key: `notices`
- 22 px, Bold, primary text color (`darkText`), left aligned.

**Mark all read button**
- Key: `mark_all_read`
- 13–14 px, Semi-bold, primary cyan, `TextButton` with no unnecessary background.
- Right aligned; standard tap target (min 48 px height hit area).

Behavior:
1. Capture previous read states (snapshot).
2. Immediately mark all unread notices read (optimistic).
3. Update unread count → 0; remove all `New` badges.
4. Execute bulk-save via repository.
5. Success → retain; failure → restore snapshot, show Retry snackbar.
6. Disable repeated interaction while in progress (in-flight lock).
7. Hide or disable the action when there are no unread notices.

## 7.2 Filter Chips

Default filters: **All**, **Unread**. Optional (bonus): **Exams**, **Classes**, **General**.

Layout (wireframe-accurate):
- Chips live in a **wrapping row** (`Wrap`, 8 px gaps) — the wireframe shows `Classes` wrapping to a second line. (Not a horizontally scrolling row.)
- Pill shape, ~30–34 px high, 12 px horizontal internal padding, radius 18 px.
- Labels 12–13 px Medium.

Selected style: cyan (`primary`) background, white text, no visible border.
Unselected style: transparent/theme surface, secondary text, 1 px theme outline.

**Unread chip count:** displayed as `Unread (2)` — count **derived from the notice collection**, never a separately mutated counter.

**Filter behavior**
- `All` → every notice. `Unread` → `isRead == false`. Category → matching category.
- Filter change updates the visible list immediately; no navigation; unread count stays correct; selected filter persists.
- Opening a notice while `Unread` is active → it becomes read → **it disappears from the filtered list** (keep the card visible until collapse animation completes if practical; otherwise remove immediately — document the choice).

## 7.3 Notice List

- `ListView.separated`, vertical, consistent 10 px gaps.
- Stable keys: `ValueKey(notice.id)`.
- Sorted by publication time, **newest first**.
- Efficient rendering; no unnecessary full-screen rebuilds.
- Wrapped in `RefreshIndicator` (§7.11).

## 7.4 Notice Card

Two visual states: **unread** and **read**.

**Layout (horizontal):**

| Position | Content |
|---|---|
| Left | Category icon tile: 40–44 px rounded square, light-cyan bg in light theme, theme-compatible surface in dark; 20–22 px icon |
| Center | Title (max 2 lines), metadata line |
| Right | `New` badge (unread only) |

**Category icon mapping** (consistent dimensions):
- `classes` → school / people / videocam icon
- `exams` → assignment (clipboard) icon
- `general` → campaign (megaphone) icon

**Unread appearance**
- Semi-bold/bold title in primary text color.
- Visible cyan `New` badge (11 px Bold; wireframe shows `New`, translation key `new` → "NEW"/"নতুন").
- Unread surface background (`#E6F6FA` light) **or** 1 px cyan-tinted border — must be recognizable in dark mode too.
- Optional unread indicator dot.
- **Must not depend exclusively on background color** (bold weight + badge + optional dot satisfy this).

**Read appearance**
- Regular-weight title, muted (`secondaryText`), no badge, reduced visual emphasis (wireframe: faded grey).

**Metadata**
- Format: `2 h ago · Exams` / `Yesterday · Classes` / `Mon · General`
- Relative time + ` · ` + localized category, in secondary typography (12 px).
- See §7.12 for time formatting rules.

**Card chrome:** white/theme surface, 1 px light outline, radius 12 px, internal padding 12–16 px. No heavy shadows.

## 7.5 Expanded Notice Card (Notice opened in place)

On tap:
1. Expand the selected card.
2. Show full notice body.
3. Mark read immediately (optimistic) → badge removed → unread count decremented → save starts.

**Expanded layout:** keep the original card header; below it a subtle divider, then the full body text (multi-line, natural wrapping, en/bn, readable line height ~1.5, theme text style), optional attachment chip (bonus), appropriate vertical spacing.

**Expansion rules**
- Only **one** notice expanded at a time.
- Tapping the expanded card collapses it; tapping another card moves expansion (previous collapses).
- Use `AnimatedSize` (or equivalent), duration **200–300 ms**.
- **No new route or screen.**

**Read behavior & failure:** see §12 (optimistic update + rollback). On failure: restore unread state + badge + count, show snackbar, keep the card expanded if practical.

## 7.6 Snackbar — Save Failure

- Message key: `save_failed` → "Couldn't mark as read" / "পড়া হয়েছে চিহ্নিত করা যায়নি"
- Action key: `retry` → "Retry" / "আবার চেষ্টা করুন" — displayed uppercase (`RETRY`) in **amber** per wireframe.
- Visual: **dark navy background (`#0F2530`)**, white text, rounded corners, bottom placement, respects system insets.
- Behavior: show failure feedback → restore previous state → Retry re-executes the repository op → success updates state; failure keeps correct state and shows feedback again.
- **Never show raw exception messages or stack traces.**
- Only one failure snackbar visible at a time (replace, don't stack).

## 7.7 Loading State (Skeletons)

- Header + filter area stay visible (wireframe: header only shown above skeletons — keep filters visible per v2.0 PRD; either is acceptable, prefer keeping filters visible but non-interactive).
- **5 skeleton cards** (wireframe count; ≥4 acceptable).
- Each skeleton: rounded-square icon placeholder + long title bar + short metadata bar, using `lightSurface`/`secondaryText` at low opacity, subtle shimmer **optional** (brief allows minimal animation; a static skeleton is safest).
- **Do not** replace the whole screen with a circular progress indicator.
- Skeletons remain visible until the configured request completes.

**Delay configuration:** one constant (e.g., `AppConstants.mockDelay`) — **5000 ms** for the formal loading acceptance test, ~500 ms during development (§22-D2).

## 7.8 General Empty State

Shown when the API successfully returns **no notices** (and the Unread filter is not the cause).

Components (wireframe-accurate):
1. Megaphone/campaign icon.
2. Circular light-cyan background (~80–96 px).
3. Heading: `no_notices` — "No notices yet" (16 px Bold).
4. Description: `no_notices_description` — "New notices from your school show up here" (13 px, secondary).
5. Center aligned.

## 7.9 Unread Empty State

When the Unread filter is active and unread count is 0:
- Heading: `all_caught_up` — "You're all caught up"
- Description: `all_caught_up_description` — "You've read all the latest notices."
- Keep the **Unread filter selected**.
- **Do not** show the general empty-state message in this situation.

## 7.10 Error State

Shown when fetching notices fails (debug switch or real network loss).

Components (wireframe-accurate):
1. Warning triangle icon in a **light-red circular background** (~80–96 px), icon tinted `error`.
2. Heading: `load_error` — "Couldn't load notices" (16 px Bold).
3. Description: `load_error_description` — "Check your connection and try again." (13 px, secondary).
4. **Retry** button: cyan background, white text, rounded pill, compact.

Behavior: Retry → fresh repository request → skeletons while loading → notices on success → error state again on failure.

## 7.11 Pull to Refresh

`RefreshIndicator` wrapping the list.

1. User pulls down → indicator shows.
2. Fresh `GET /notices`.
3. Merge **local persisted read flags** into the response (local flags are authoritative).
4. Update list; keep expanded state and filter if possible.
5. Errors: keep current list if we have one; otherwise show error state; show failure feedback without raw errors.

**Never overwrite persisted read flags with outdated mock API data.**

## 7.12 Time Formatting

Mock data provides `published_at` as a time-of-day string (e.g., `"09:45:00"`) — see §22-D4. The presentation layer derives display labels via `core/utils/date_time_formatter.dart`:

- Same day → `X h ago` (or `Just now` < 1 min / `X m ago` if within the same hour).
- Previous day → `Yesterday`.
- Older → weekday abbreviation (`Mon`, `Tue`, …) — matches wireframe `Mon · General`.
- Choose English/Bangla relative labels from localization keys.
- Deterministic, testable pure functions (unit-tested).

---

# 8. Data Model and Mock Dataset

## 8.1 Notice Model (data layer, Freezed)

| Field | Type | Description |
|---|---|---|
| `id` | `String` | Unique identifier (`n_001`…`n_012`) |
| `category` | `String` | `classes` \| `exams` \| `general` |
| `titleEn` | `String` | English title |
| `titleBn` | `String` | Bangla title |
| `bodyEn` | `String` | English body |
| `bodyBn` | `String` | Bangla body |
| `publishedAt` | `String` | Publication time (`HH:mm:ss`) |
| `isRead` | `bool` | Read status (server default; local flag wins) |
| `attachmentUrl` | `String?` | Optional link (bonus) |

JSON keys are **snake_case** (`title_en`, `published_at`, `is_read`) — use `@JsonKey(name: ...)`.

Rules: models only represent/serialize data. No UI or request logic in models. Domain layer has its own `Notice` entity (or maps the model at the repository boundary — document the choice).

## 8.2 Complete 12-Record Mock Dataset

The brief provides **5 records** (n_001–n_005, quoted below with faithful Bangla transcription) and requires **12 total**. Seven fictional records (n_006–n_012) are defined here, following the same schema, with both languages populated, categories distributed, mixed read/unread (final split: **6 unread / 6 read**), unique IDs, and times spread across the day. All data is fictional.

**Seed records from the brief:**

| id | category | title_en / title_bn | published_at | is_read |
|---|---|---|---|---|
| n_001 | classes | Class rescheduled / ক্লাসের সময় পরিবর্তন | 09:45:00 | false |
| n_002 | general | Holiday notice / ছুটির বিজ্ঞপ্তি | 11:59:59 | true |
| n_003 | exams | Exam reminder / পরীক্ষার অনুস্মারক | 16:00:01 | false |
| n_004 | general | App update available / অ্যাপের নতুন সংস্করণ এসেছে | 17:30:00 | true |
| n_005 | classes | Live class recording available / লাইভ ক্লাস রেকর্ডিং পাওয়া যাচ্ছে | 19:00:00 | true |

**Added records (fictional, n_006–n_012):**

| id | category | title_en / title_bn | published_at | is_read |
|---|---|---|---|---|
| n_006 | general | Library closed for maintenance / রক্ষণাবেক্ষণের জন্য লাইব্রেরি বন্ধ | 08:15:00 | false |
| n_007 | exams | Admit card download starts / প্রবেশপত্র ডাউনলোড শুরু | 12:30:00 | false |
| n_008 | classes | Science lab shifted to Room 204 / বিজ্ঞান ল্যাব ২০৪ নম্বর ঘরে সরানো হয়েছে | 13:10:00 | true |
| n_009 | general | Semester fee deadline extended / সেমিস্টার ফি পরিশোধের সময়সীমা বাড়ানো হয়েছে | 15:45:00 | false |
| n_010 | exams | Parent-teacher meeting on Friday / শুক্রবার অভিভাবক-শিক্ষক সভা | 18:20:00 | true |
| n_011 | classes | Coding club registration open / কোডিং ক্লাব নিবন্ধন চলছে | 20:05:00 | false |
| n_012 | general | Campus Wi-Fi maintenance tonight / রাতে ক্যাম্পাস ওয়াই-ফাই রক্ষণাবেক্ষণ | 21:40:00 | true |

Bodies (en/bn) for n_006–n_012 are written to match the seed records' tone: one or two plain sentences, school context, no real entities. Example:

```json
{
  "id": "n_007",
  "category": "exams",
  "title_en": "Admit card download starts",
  "title_bn": "প্রবেশপত্র ডাউনলোড শুরু",
  "body_en": "Admit cards for Model Test 2 are available now. Download and print yours before Friday.",
  "body_bn": "মডেল টেস্ট ২-এর প্রবেশপত্র এখন ডাউনলোড করা যাচ্ছে। শুক্রবারের আগে এটি ডাউনলোড করে প্রিন্ট করে নিন।",
  "published_at": "12:30:00",
  "is_read": false,
  "attachment_url": null
}
```

**Storage:** `assets/data/notices.json` — payload shape exactly as §9.1. Loaded through the mock API, **not** read directly by widgets.

---

# 9. Mock API Specification

No real backend. Dio + `http_mock_adapter`; mock responses are served locally from the bundled JSON dataset. The app does not require internet access for this assessment.

## 9.1 Endpoints

### `GET /notices`

```json
{
  "server_time": "2026-12-09T10:00:00Z",
  "notices": [ /* all notices with current in-memory is_read */ ]
}
```

### `GET /notices?filter=unread`

Same shape; `notices` contains only `is_read == false`.

### `POST /notices/{id}/read`

```json
{ "id": "n_001", "is_read": true }
```

### `POST /notices/read-all`

```json
{ "updated": 4 }
```

## 9.2 Mock API Responsibilities

- Load JSON asset once; maintain **in-memory read status** (a successful read is reflected in subsequent GETs).
- Simulate request delay (configurable; §7.7).
- Process read-status updates (single + bulk).
- Support **deterministic** failure simulation.
- Keep mock API logic separate from repository logic (mock API = transport fakes; repository = merging, persistence, failure conversion).

## 9.3 Debug Failure Switches (debug-only)

Three debug-only switches:
1. **Fail next load** — next `GET /notices` fails (drives Error state).
2. **Fail next single-save** — next `POST /notices/{id}/read` fails (drives single rollback).
3. **Fail next bulk-save** — next `POST /notices/read-all` fails (drives bulk rollback).

Rules:
- Each switch fails **exactly one** corresponding operation, then **auto-resets**.
- **No random failures.**
- Not exposed in release builds (`kDebugMode` only) — e.g., a hidden long-press on the header title, a debug menu, or code-level toggles. Document the activation method in the README.
- Empty state is triggered by commenting out the mock response (per brief) — keep this documented as an alternative to a switch.

---

# 10. Optimistic Update and Rollback (core business requirement)

## 10.1 Single Notice Update (open an unread notice)

1. Capture the notice's previous state (snapshot).
2. Set `isRead = true` immediately; update UI (badge gone, count decremented).
3. Start repository save (in-flight keyed by notice ID).
4. Success → retain state; persist the flag locally.
5. API failure → restore the previous in-memory state, restore `New` badge, recalculate count, and show the Retry snackbar. Persisted flags remain unchanged.
6. Local persistence failure after API success → do not revert the successful read state; record a retryable persistence issue and show localized, non-blocking feedback.

## 10.2 Bulk Update (Mark all read)

1. Capture all previous read statuses (snapshot).
2. Optimistically mark all read; unread count → 0; remove all badges.
3. Execute bulk repository operation (bulk lock held).
4. API success → retain the new state and persist all updated flags.
5. API failure → restore the full in-memory snapshot; persisted flags remain unchanged; show Retry snackbar.
6. Local persistence failure after API success → retain the API-success state and retry local persistence later; do not revert the bulk operation.

## 10.3 Concurrency Protection

Prevent:
- Repeated taps on the same notice while its save is in flight.
- Duplicate save requests.
- Multiple simultaneous bulk operations.
- Conflicting operations on the same notice.
- **Older failed operations overwriting newer successful states** (stale-failure guard: an operation's rollback only applies if no newer operation has touched that notice).

Mechanisms: in-flight `Set<String>` of notice IDs + a bulk-operation boolean lock + per-operation snapshots. Rollback is always scoped to the operation's own snapshot.

---

# 11. Local Persistence (SharedPreferences)

Persist read flags keyed by notice ID:

```json
{ "n_001": true, "n_002": false, "n_003": true }
```

Rules:
1. Load persisted flags before presenting the first loaded list. The initial fetch and preference read may run concurrently, but the UI must not publish a final merged list until both have completed.
2. Fetch notices from the mock API.
3. Merge persisted flags into fetched notices — **local saved read status is authoritative**.
4. For a read mutation, first update the UI optimistically; after the mock API confirms success, persist the resulting read flags.
5. If the mock API save fails, restore the in-memory snapshot and leave persisted flags unchanged. If SharedPreferences persistence fails after the mock API succeeds, keep the server/mock API success in memory, surface a localized non-blocking persistence warning, and retry persistence on the next launch/refresh; do not incorrectly roll back a successful API operation.
6. Preserve read flags across pull-to-refresh.
7. Store **only** read flags — no notice content in SharedPreferences.

Read status must survive application restarts.

---

# 12. Localization (mandatory English + Bangla)

`easy_localization`; locales `en` and `bn`; files:

```text
assets/translations/en.json
assets/translations/bn.json
```

## 12.1 No Hardcoded User-Facing Text (mandatory architectural rule)

Every user-facing string comes from localization files: screen titles, button labels, filter labels, notice categories, empty/error messages, snackbar messages, retry actions, dialog messages, attachment labels, accessibility labels, tooltips, validation messages.

Incorrect: `Text('Mark all read')` · Correct: `Text('mark_all_read'.tr())`

Use parameterized/pluralization APIs where needed. Never mix translation logic into domain entities; select localized notice fields (`titleEn`/`titleBn`) **in the presentation layer** based on the current locale.

## 12.2 Complete Translation Key Set

**`en.json`**

```json
{
  "app_name": "CampusPing",
  "notices": "Notices",
  "mark_all_read": "Mark all read",
  "all": "All",
  "unread": "Unread",
  "unread_with_count": "Unread ({count})",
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
  "general": "General",
  "attachment": "Open attachment",
  "refresh_success": "Notices updated",
  "refresh_failed": "Couldn't refresh notices",
  "time_just_now": "Just now",
  "time_minutes_ago": "{count} m ago",
  "time_hours_ago": "{count} h ago",
  "time_yesterday": "Yesterday",
  "a11y_notice_unread": "Unread notice: {title}",
  "a11y_notice_read": "Read notice: {title}",
  "a11y_expand_notice": "Expand notice",
  "a11y_collapse_notice": "Collapse notice"
}
```

**`bn.json`** (identical keys)

```json
{
  "app_name": "ক্যাম্পাসপিং",
  "notices": "বিজ্ঞপ্তি",
  "mark_all_read": "সবটি পড়া হয়েছে",
  "all": "সব",
  "unread": "অপঠিত",
  "unread_with_count": "অপঠিত ({count})",
  "new": "নতুন",
  "no_notices": "এখনো কোনো বিজ্ঞপ্তি নেই",
  "no_notices_description": "আপনার স্কুল থেকে নতুন বিজ্ঞপ্তি এখানে দেখা যাবে",
  "all_caught_up": "আপনি সব দেখে ফেলেছেন",
  "all_caught_up_description": "আপনি সাম্প্রতিক সব বিজ্ঞপ্তি পড়ে ফেলেছেন।",
  "load_error": "বিজ্ঞপ্তি লোড করা যায়নি",
  "load_error_description": "সংযোগ পরীক্ষা করে আবার চেষ্টা করুন।",
  "retry": "আবার চেষ্টা",
  "save_failed": "পড়া হয়েছে চিহ্নিত করা যায়নি",
  "classes": "ক্লাস",
  "exams": "পরীক্ষা",
  "general": "সাধারণ",
  "attachment": "সংযুক্তি খুলুন",
  "refresh_success": "বিজ্ঞপ্তি আপডেট হয়েছে",
  "refresh_failed": "বিজ্ঞপ্তি রিফ্রেশ করা যায়নি",
  "time_just_now": "এইমাত্র",
  "time_minutes_ago": "{count} মিনিট আগে",
  "time_hours_ago": "{count} ঘণ্টা আগে",
  "time_yesterday": "গতকাল",
  "a11y_notice_unread": "অপঠিত বিজ্ঞপ্তি: {title}",
  "a11y_notice_read": "পঠিত বিজ্ঞপ্তি: {title}",
  "a11y_expand_notice": "বিজ্ঞপ্তি খুলুন",
  "a11y_collapse_notice": "বিজ্ঞপ্তি বন্ধ করুন"
}
```

*(Both files must contain **identical key sets** — enforced by a test, §18.3.)*

## 12.3 Localization Requirements

- Proper Bangla rendering; correct font fallback; no clipped Bengali characters.
- Consistent layout across both languages; appropriate wrapping (chip row and cards must survive longer Bangla strings).
- Localized categories, messages, relative times.
- Dynamic language switching must work if implemented (no architecture blockers).

---

# 13. Project Architecture

Feature-first, three layers: **data**, **domain**, **presentation**.

- Presentation **must never import the data layer**.
- Repository **interface** in domain; repository **implementation** in data.
- Screens never import the data layer (brief, §2.5).

## 13.1 File Structure

```text
lib/
├── main.dart
├── app/
│   ├── app.dart
│   ├── router/app_router.dart
│   ├── theme/
│   │   ├── app_theme.dart
│   │   ├── app_colors.dart
│   │   ├── app_spacing.dart
│   │   └── app_typography.dart
│   └── localization/localization_config.dart
├── core/
│   ├── constants/app_constants.dart          # delay values, storage keys, endpoints
│   ├── errors/
│   │   ├── app_exception.dart                # data-layer exceptions
│   │   └── failure.dart                      # app-level Failure types
│   ├── network/
│   │   ├── dio_client.dart
│   │   └── mock_api_adapter.dart             # delays + debug failure switches
│   ├── storage/local_storage_service.dart    # SharedPreferences abstraction
│   ├── utils/date_time_formatter.dart
│   └── widgets/
│       ├── app_snackbar.dart
│       └── app_loading_indicator.dart
├── features/notices/
│   ├── data/
│   │   ├── datasources/
│   │   │   ├── notice_local_datasource.dart   # JSON asset + read-flag storage
│   │   │   ├── notice_remote_datasource.dart  # Dio operations
│   │   │   └── notice_mock_api.dart           # in-memory mock state
│   │   ├── models/notice_model.dart           # + .freezed.dart / .g.dart (generated)
│   │   └── repositories/notice_repository_impl.dart
│   ├── domain/
│   │   ├── entities/notice.dart               # + .freezed.dart (generated)
│   │   ├── repositories/notice_repository.dart # abstract contract
│   │   └── usecases/
│   │       ├── get_notices.dart
│   │       ├── mark_notice_as_read.dart
│   │       ├── mark_all_as_read.dart
│   │       └── refresh_notices.dart
│   └── presentation/
│       ├── providers/notice_provider.dart     # + .g.dart (generated)
│       ├── states/notice_state.dart
│       ├── screens/notices_screen.dart
│       └── widgets/
│           ├── notices_header.dart
│           ├── notice_filter_chips.dart
│           ├── notice_list.dart
│           ├── notice_card.dart
│           ├── expanded_notice_content.dart
│           ├── notice_skeleton.dart
│           ├── notice_empty_state.dart
│           ├── notice_error_state.dart
│           ├── unread_count_badge.dart
│           └── attachment_chip.dart           # bonus
├── assets/
│   ├── data/notices.json
│   └── translations/{en,bn}.json
└── test/                                       # unit + widget + localization + theme tests
```

Generated files come from build_runner only — never hand-created or hand-edited.

## 13.2 Layer Responsibilities (summary)

| Layer | Owns | Must not own |
|---|---|---|
| **Application** (`main.dart`, `app/`) | bootstrapping, GoRouter, themes, localization config | feature logic |
| **Theme** | AppColors / AppSpacing / AppTypography / AppTheme | widget-specific styling decisions |
| **Core** | Dio client, mock adapter, storage service, failures, formatters, shared widgets | feature-specific logic |
| **Data** | models, data sources, mock API, repository impl, merging + persistence + failure conversion | UI, business rules beyond persistence |
| **Domain** | entity, abstract repository, focused use cases | Flutter/Dio imports |
| **Presentation** | providers/controller, state, screen, widgets, UI rendering and event forwarding; controller orchestrates optimistic updates and rollback | direct data-layer imports, Dio calls |

Each file must have one clear responsibility. Do not create a use-case class or provider solely to increase the file count; keep simple operations in the controller/repository when an extra abstraction adds no meaningful testability or separation.

---

# 14. Riverpod State Management Architecture

Code-generated providers via `@riverpod`.

## 14.1 Main Notice Controller (`noticeProvider`)

Responsibilities:
- Initial fetch, refresh (pull-to-refresh), filtering, expansion.
- Single optimistic read update + rollback.
- Bulk optimistic read update + rollback.
- Retry, concurrency protection (in-flight sets, bulk lock, stale-failure guard).
- Derived-state calculation.

Must support **async initial loading and subsequent synchronous local updates** — see §3.1 for acceptable shapes.

## 14.2 State Shape (`notice_state.dart`, Freezed)

```text
NoticeState
├── status: initial | loading | loaded | error        (fetch status)
├── notices: List<Notice>                             (full collection, newest first)
├── selectedFilter: all | unread | (category…)         (filter selection)
├── expandedNoticeId: String?
├── pendingSaveIds: Set<String>                        (in-flight single saves)
├── isBulkSaveInProgress: bool
├── lastFailure: Failure?                              (drives snackbar, non-raw)
└── isRefreshing: bool
```

Derived (computed, **never stored as mutable copies**): total count, unread count, read count, filtered list, `isGeneralEmpty`, `isUnreadEmpty`, `canMarkAllRead`.

## 14.3 Providers

| Provider | Kind | Purpose |
|---|---|---|
| `noticeRepositoryProvider` | `@Riverpod(keepAlive: true)` | repository implementation |
| `noticeProvider` | `@riverpod` | main state + user operations |
| `noticeFilterProvider` | optional | only if separating filter state improves clarity |
| `expandedNoticeProvider` | optional | only if independent expansion is necessary |

Avoid unnecessary providers when the main controller handles related state cleanly.

---

# 15. Application Workflows

## 15.1 Initial Launch

1. Initialize Flutter → Easy Localization → SharedPreferences → dependencies → `ProviderScope`.
2. Load persisted read flags.
3. Fetch notices from mock API (skeletons visible for the configured delay).
4. Merge local read statuses (local authoritative).
5. Display list; compute unread count.

## 15.2 Opening a Notice

Tap unread notice → card expands → read immediately (badge gone, count down) → repository save → success retains; failure restores + snackbar with Retry.

## 15.3 Mark All Read

Tap → snapshot → optimistic bulk update (count 0) → bulk save → success retains; failure restores snapshot + Retry snackbar. Locked while in flight.

## 15.4 Pull to Refresh

Pull → GET /notices → merge persisted flags → update list → graceful error handling.

## 15.5 Application Restart

Load saved flags → fetch notices → merge → correct read/unread display.

## 15.6 Failure Simulation Walkthroughs (for demo/recording)

- **Error state:** enable the deterministic "fail next load" switch → Retry → re-fetch → success. The mock adapter is local and does not depend on internet connectivity, so airplane mode is not a reliable error trigger.
- **Single rollback:** enable "fail next single-save" → tap unread notice → badge restored + snackbar → Retry → success.
- **Bulk rollback:** enable "fail next bulk-save" → Mark all read → full restore + snackbar → Retry → success.
- **Empty state:** comment out mock response (brief's method) or use an empty-dataset debug toggle.
- **Loading:** set delay to 5000 ms → verify skeletons throughout.

---

# 16. Testing Requirements

## 16.1 Unit Tests

- Notice JSON serialization (snake_case keys, optional attachment).
- Repository fetching + exception → Failure conversion.
- Unread filtering + derived unread count.
- Local read-flag merging (local authoritative; refresh does not clobber).
- Single save success/failure; bulk save success/failure.
- Rollback correctness (snapshot scoped; stale-failure guard).
- Persistence round-trip (SharedPreferences).
- Retry behavior.
- Concurrency protection (double tap, concurrent bulk, in-flight ID set).
- Relative-time formatting (today/yesterday/older, en+bn).
- Debug switches fail exactly once and auto-reset.

## 16.2 Widget Tests

Header · Mark all read (enabled/disabled/hidden) · filter chips (selection, `Unread (n)` count) · unread card · read card · expansion (single expanded, toggle, animation) · `New` badge presence/absence · snackbar (message, Retry action, no raw errors) · loading skeleton · general empty · unread empty · error state + Retry · pull-to-refresh · attachment chip (if built).

## 16.3 Localization Tests

- English and Bangla render.
- **Key-parity test:** `en.json` and `bn.json` have identical key sets; no missing keys.
- No hardcoded user-facing strings (grep-style test for `Text('...')` literals in `lib/`).
- No text overflow in either language (golden or layout test on long strings).

## 16.4 Theme Tests

Light theme, dark theme, system theme detection, card colors, chip colors, contrast, snackbar styling, empty/error styling, unread visibility in **both** themes, no hardcoded colors in widgets (static analysis / review).

## 16.5 Manual Verification Checklist

1. Launch with 5-second mock delay → skeletons visible throughout.
2. Load all notices (12 present, newest first).
3. Select Unread → only unread shown; count correct.
4. Open an unread notice → immediate read update; count decreases; badge gone.
5. Trigger single-save failure → rollback + snackbar; Retry → success.
6. Trigger bulk-save failure → complete rollback; Retry → success.
7. Double-tap a notice quickly → only one save request.
8. Trigger error state with fail-next-load → Retry after the switch auto-resets → success.
9. General empty state (mock response commented out).
10. Unread empty state after reading everything; filter stays on Unread.
11. Pull-to-refresh with persisted read flags → flags preserved.
12. Restart app → read status persists, including after a successful single and bulk update.
13. Switch English ↔ Bangla → all strings, no clipping/overflow.
14. Light ↔ dark (system) → both complete; unread obvious in both.
15. Category chips (if built) filter correctly.

---



## 16.6 Required Edge-Case Tests

The following cases are specifically required because optimistic UI and persistence can otherwise produce subtle state corruption:

1. Two rapid taps on the same unread notice produce one request and one state transition.
2. A single-save failure cannot overwrite a later successful operation (stale-operation guard).
3. A bulk operation cannot overlap another bulk operation.
4. A single save cannot race with Mark all read and restore an obsolete snapshot. Define and test a consistent policy: while bulk save is active, disable per-card read mutations; while a single save is active, bulk save may either wait or be disabled until it settles.
5. Pull-to-refresh during a save must not reintroduce stale read flags.
6. Persistence failure after API success keeps the API-confirmed state and retries local persistence; it must not show a false “save failed” rollback.
7. Retry must submit only the failed operation and must not duplicate an already successful request.

# 17. Acceptance Criteria

## Core Functionality
- [ ] Notice data loads through a repository from the mock API.
- [ ] Twelve fictional notices available (5 seed + 7 added), en + bn populated.
- [ ] All filter works; Unread filter works; unread count accurate.
- [ ] Read/unread cards visually distinguishable **without color alone**.
- [ ] Cards expand in place; **no separate detail screen**; only one expanded at a time.
- [ ] Optimistic mark-as-read on open works.
- [ ] Mark all read works (optimistic, disabled while in flight).
- [ ] Single-save rollback works; bulk-save rollback works.
- [ ] Retry works from snackbar (single and bulk).
- [ ] Duplicate operations prevented (double taps, concurrent bulk).
- [ ] Read status survives application restart.

## UI States
- [ ] Loading skeleton works and stays visible for the 5-second verification delay.
- [ ] General empty state works (mock response disabled).
- [ ] Unread empty state works ("You're all caught up", filter stays selected).
- [ ] Error state works; Retry succeeds after the fail-once switch has reset.
- [ ] Pull-to-refresh works and preserves read flags.
- [ ] Snackbar shows dark navy + amber RETRY; no raw errors anywhere.

## Technology and Architecture
- [ ] `flutter_riverpod` + `riverpod_annotation` codegen (generated providers used).
- [ ] `go_router` configured with `/notices`; no detail route.
- [ ] `dio` (+ mock adapter) used for all mock API operations, confined to data layer.
- [ ] Freezed models and state implemented; generated files from build_runner only.
- [ ] `easy_localization` with complete `en`/`bn`; no hardcoded user-facing strings.
- [ ] Feature-first structure `features/notices/{data,domain,presentation}`.
- [ ] Presentation does not import the data layer; repository abstraction in domain.

## Theme and Design
- [ ] Centralized AppColors / AppSpacing / AppTypography / AppTheme.
- [ ] Light + dark themes complete; system detection default.
- [ ] No arbitrary hardcoded widget colors or scattered spacing values.
- [ ] Bangla typography renders correctly in all states.

## Final Quality
- [ ] `dart format .` applied; `flutter analyze` clean.
- [ ] Unit + widget + localization + theme tests pass.
- [ ] Manual verification checklist (§16.5) completed.

---

# 18. Final Submission Deliverables

1. Complete Flutter source code.
2. **At least 3 meaningful Git commits.**
3. Clean `flutter analyze` output; formatted code.
4. **README** covering: project overview, feature list, technology stack, installation/run instructions, folder architecture, state management explanation, mock API explanation, local persistence explanation, **how to activate debug failure switches**, key implementation decisions, features intentionally excluded ("what you cut"), future improvements ("what you would do with more time").
5. **AI usage log** — `AI_USAGE_LOG.md` (also referenced from README): **every prompt used during development, recorded individually and in order** — actual prompts, not a generic summary.
6. **Screenshots of every required UI state on one phone** (default, opened, save-failed, loading, empty, error, unread-empty, light, dark, en, bn).
7. **~30-second screen recording** demonstrating the flow.

---

# 19. Implementation Roadmap

Implement incrementally — **do not generate the entire application in one step.**

| Phase | Contents |
|---|---|
| **1 — Foundation** | Create project; deps; folder architecture; GoRouter; Riverpod; Freezed; localization; theme system; mock JSON (12 records) |
| **2 — Data layer** | Dio client; mock adapter; mock API (in-memory read flags, delays, debug switches); data sources; repository impl; local storage; merging |
| **3 — Core UI** | Notices screen; header; filter chips; list; cards; expanded content; read/unread styling |
| **4 — State** | Generated providers; initial fetch; filtering; unread count; expansion; derived states |
| **5 — Business logic** | Optimistic single-save; Mark all read; rollback; retry; concurrency protection; persistence |
| **6 — UI states** | Skeletons; general empty; unread empty; error + retry; pull-to-refresh; snackbar |
| **7 — Verification** | Unit/widget/localization/theme tests; failure simulation; manual acceptance (§16.5) |
| **8 — Finalization** | Format; codegen; analyze; tests; README; AI usage log; screenshots; recording; Git commits |

**Priority:** core functionality, optimistic updates, rollback, and persistence before any optional feature.

---

# 20. Mandatory Instructions for AI Coding Agents

Treat this PRD **and** the original Notice 101 brief as the authoritative requirements.

## Technology Restrictions
1. Flutter + Dart 3 (latest stable).
2. `flutter_riverpod` with `riverpod_annotation` codegen.
3. `go_router`, `dio`, `freezed`, `easy_localization`, `shared_preferences`.
4. No GetX / Bloc / Provider / alternatives.

## Architecture Restrictions
1. Feature-first; data/domain/presentation separation.
2. Presentation must not import the data layer; screens never import data.
3. Repository abstraction; business logic outside widgets.
4. Immutable models and states (Freezed).
5. All generated files via build_runner; never hand-edit them.

## UI Restrictions
1. Follow the supplied wireframes (§2.8, §7).
2. Reusable widgets; centralized theme + spacing tokens.
3. Light + dark, system detection default; Bangla + English correct.
4. No hardcoded user-facing strings.
5. No unnecessary screens/navigation (no detail route).
6. No out-of-scope features before core completion.

## Business Logic Restrictions
1. Optimistic updates + rollback (single and bulk).
2. Duplicate-request protection; stale-failure guard.
3. Local read states preserved (authoritative on merge).
4. Deterministic fail-once debug switches; no random failures; debug-only.
5. Retry everywhere a save/load can fail; never surface raw errors.
6. Verify every important state before claiming completion.

## Development Workflow
- Inspect the project before modifying files.
- Implement one phase at a time; explain important architecture decisions.
- Run codegen after model/provider changes.
- Test business logic before moving forward; run `dart format .` and `flutter analyze`.
- **Do not claim functionality is complete without verifying it.**
- You must be able to explain every file and every design choice submitted.

**Final objective:** a professional, maintainable Flutter application satisfying every mandatory assessment requirement. Demonstrate correctness, clear reasoning, and ownership of the submitted code; avoid unnecessary complexity.

---



## 20.1 Developer Ownership and AI-Assisted Workflow

AI assistance is permitted, but the submitted developer remains responsible for the implementation. For each phase, the developer must be able to explain:

- which files were added or changed and why;
- where state, business rules, persistence, and transport responsibilities live;
- how optimistic updates, rollback, retries, and concurrency protection work;
- which tests demonstrate the behavior and what remains unverified;
- why any optional feature was included or deliberately excluded.

Use AI in short, reviewable iterations: analyze requirements → propose architecture → implement one vertical slice → inspect the diff → run tests/analyzer → fix issues → record the actual prompt in `AI_USAGE_LOG.md`. Do not accept generated code without reading it. Before merging a phase, remove unused abstractions, duplicate logic, dead code, and unrelated changes.

# 21. Acceptance Evidence Matrix

Quick traceability from brief requirement → where it is specified → how it is verified:

| Brief requirement | Specified in | Verified by |
|---|---|---|
| Repository + mock API fetch | §3.3, §9, §13 | Unit tests, §16.5.1 |
| 12 notices en/bn | §8.2 | Data test, §16.5.2 |
| All/Unread chips + unread badge | §7.2 | Widget tests, §16.5.2–3 |
| Pull to refresh | §7.11 | §16.5.11 |
| Optimistic read + rollback + double-tap protection | §10 | Unit + widget tests, §16.5.4–7 |
| Expand in place, no detail screen | §7.5, §3.2 | Widget tests, route review |
| Read state survives restart | §11 | §16.5.12 |
| Loading skeletons ≥5 s | §7.7, §22-D2 | §16.5.1 |
| Empty state | §7.8 | §16.5.9 |
| Error state + Retry | §7.10 | §16.5.8 |
| Unread "all caught up" empty | §7.9 | §16.5.10 |
| Debug fail-once switches | §9.3 | §16.5.5–6, unit tests |
| easy_localization, no hard-coded text | §12 | Localization tests §16.3 |
| Theme colors/spacing, light+dark | §4 | Theme tests §16.4, §16.5.14 |
| Feature folders, no data import in screens | §13 | Review + analyze |
| Git 3+ commits, analyze clean, README, AI log, screenshots, recording | §18 | Final submission check |

---

# 22. Reconciliation Log — Binding Decisions

Conflicts and ambiguities across the assessment brief and earlier PRD versions, resolved for this implementation:

| ID | Conflict / ambiguity | Binding decision |
|---|---|---|
| **D1** | The brief permits either a plain fake class or a Dio mock adapter; the project stack requires Dio. | Use Dio with the published `http_mock_adapter` package. Keep adapter setup and mock transport inside the data/network layer. |
| **D2** | The brief mentions a 5-second loading verification delay and approximately 0.5-second normal mock responses. | Use one configurable delay: 500 ms by default and 5,000 ms in the documented verification/demo configuration. The skeleton must remain visible for the configured request duration. |
| **D3** | Brief provides 5 records but requires 12 | Ship **exactly 12**: the 5 seed records verbatim (+ faithful Bangla transcription) plus 7 fictional records defined in §8.2 (6 unread / 6 read, all categories represented). |
| **D4** | Brief's `published_at` is a time-of-day string (`"09:45:00"`), but wireframes show `2 h ago`, `Yesterday`, `Mon` | Keep `published_at` exactly as given (schema fidelity). Presentation derives relative labels via `date_time_formatter.dart` using the mock `server_time` as the reference clock. If the combined timestamp would be in the future, treat it as the previous day only when that interpretation is consistent with the dataset; otherwise show a localized time-of-day. Never mutate the seed data format. Tests must inject a fixed reference time; do not depend on the real device clock. |
| **D5** | Wireframe shows category chips (`Exams`, `Classes`), brief lists category filters as **bonus** | Category chips are **optional (FR-20)** — implement only after all Must-haves pass acceptance. All/Unread are mandatory. |
| **D6** | Wireframe chip row wraps to a second line; v2.0 said "horizontal" layout | Use a **wrapping `Wrap` row** with 8 px gaps (wireframe wins over prose). |
| **D7** | Snackbar action color unspecified in v2.0 ("contrasting"); wireframe shows amber `RETRY` on dark navy | Token `snackbarAction = #F5A623`, background `#0F2530`, action rendered uppercase and localized. |
| **D8** | v2.0: "~4 skeleton cards"; wireframe shows 5 | **5 skeletons** (≥4 acceptable). |
| **D9** | Brief shows only header above skeletons; v2.0 keeps header + filters visible | Keep **header + filter chips visible** (filters non-interactive while loading) — matches "keep the header and filter area visible". |
| **D10** | AI usage log: brief says "in the README", v2.0 says separate `AI_USAGE_LOG.md` | Create **`AI_USAGE_LOG.md`** with every prompt in order, **and** link/embed it from the README (satisfies both). |
| **D11** | The brief describes disabling the mock response for Empty and disconnecting internet for Error, but the app uses a local mock adapter. | Empty is verified by returning an empty notices array (also document how to temporarily disable the fixture response). Error is verified using the deterministic fail-next-load switch. Airplane mode is not a valid trigger for a local mock adapter. |
| **D12** | Text extraction may not preserve every Bangla glyph exactly. | Compare the five supplied seed records visually with the original assessment PDF before submission. Treat the PDF as authoritative for those source records; do not claim transcription fidelity until visually checked. |

---

*End of CampusPing PRD v3.1. This document is the implementation specification; the original Notice 101 assessment brief remains authoritative wherever an assessment requirement is stated.*
