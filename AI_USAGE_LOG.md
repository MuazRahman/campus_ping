# AI Usage Log — CampusPing

## Purpose

This document records how AI was used during the development of CampusPing. It is intended to make the development process transparent: what I asked the coding assistant to do, how I evaluated its output, how I refined the implementation, and how I checked that the resulting behaviour worked.

I used AI as a development assistant, not as a substitute for reviewing the requirements or validating the code. I reviewed the generated changes, followed up when a requirement was unclear or incomplete, and asked for evidence through tests, code inspection, and visual verification.

> **Accuracy note:** The prompts below are reproduced from the supplied development record. Short prompts such as `continue` are kept as they were actually sent. I have not rewritten them into more sophisticated prompts after the fact, because this log is intended to represent the real development process.

## Development environment

- **Project:** CampusPing — Flutter notice application
- **Coding assistant:** OpenCode
- **Project directory:** `D:\Flutter\projects\campus_ping`
- **Main reference materials:** Notice 101 assessment brief and the initial project PRD
- **Development approach:** Requirements analysis → architecture and implementation → targeted refinement → verification

---

## 1. Requirements analysis and planning

### Prompt 1 — Create the implementation specification

**Prompt sent**

> read the @agent/prd.md and @agent/Assessment Brief.pdf and generate a final super complete prd md file in @agent/ directory

**Reference files provided**

- `agent/prd_init.md` — initial PRD
- `agent/Assessment Brief.pdf` — Notice 101 assessment brief and wireframes

**Why I used this prompt**

I wanted the coding assistant to consider both the assessment contract and the existing product specification before implementation. The goal was to produce one detailed working document that could guide development and reduce ambiguity during coding.

**Result and follow-up**

- The assistant extracted the assessment requirements and reviewed the supplied wireframes.
- It produced a consolidated PRD with functional requirements, UI states, architecture, implementation phases, and acceptance criteria.
- It also documented decisions for conflicting or ambiguous details, rather than silently choosing one interpretation.

### Prompt 2 — Identify the visual design tokens

**Prompt sent**

> what are the colors

**Why I used this prompt**

Before implementing the UI, I needed to identify the palette represented in the supplied design references and centralize it in the theme system.

**Result**

The assistant identified the principal colors from the references, including the cyan brand color, text colors, unread surface, error color, and snackbar colors. These values informed the centralized `AppColors` implementation.

---

## 2. Core implementation

### Prompt 3 — Begin implementation

**Prompt sent**

> start building

**Implementation scope**

The assistant proceeded through the initial implementation phases using the PRD as the working specification.

**Reported result**

- Set up the feature-first project structure and required dependencies.
- Added the notice JSON dataset and English/Bangla localization resources.
- Implemented centralized colors, spacing, typography, and light/dark themes.
- Added shared application services, failure handling, date formatting, and the Dio client.
- Implemented the notice data and domain layers, including the mock API, data sources, models, repository implementation, entities, and use cases.
- Generated Freezed, JSON serialization, and Riverpod code through the project code-generation workflow.

### Prompt 4 — Continue implementation

**Prompt sent**

> continue

**Implementation scope**

The assistant continued with the remaining planned application phases.

**Reported result**

- Implemented the Freezed notice state and Riverpod controller/providers.
- Built the notices screen and reusable UI components for the header, filters, cards, expanded content, attachments, loading, empty, and error states.
- Connected routing, localization, theme configuration, and local storage.
- Implemented optimistic single-item and bulk read updates, rollback, duplicate-request protection, retry handling, and persistence.
- Added unit, controller, repository, mock API, widget, localization, and theme tests.
- Ran formatting, static analysis, tests, and a web release build as recorded in the development notes.

---

## 3. Verification and iterative refinement

The following prompts were used to inspect the implementation against specific assessment requirements. This stage was important because a successful code generation step does not, by itself, prove that a feature behaves correctly.

### Follow-up 1 — Verify rollback behaviour

**Prompt sent**

> is saved failed roll back implemented?

**Reason for asking**

I wanted to verify that a failed save restores the previous read state instead of leaving the UI in an incorrect optimistic state.

**Reported result**

The assistant inspected the single-save and bulk-save rollback paths, described the snapshot and stale-operation protections, and ran the focused tests associated with those behaviours.

### Follow-up 2 — Verify local persistence choice

**Prompt sent**

> did you used any local db?

**Reason for asking**

I wanted to understand exactly what was persisted locally and whether the implementation had introduced a database that was not required by the assessment.

**Reported result**

The assistant confirmed that read flags were stored with `shared_preferences`; no SQLite, Hive, Isar, or Drift database was introduced.

### Follow-up 3 — Audit the core assessment requirements

**Prompt sent**

> Fetch notices through a repository from a mock API (the local JSON file, answered after 5sec delay). A Dio mock adapter is a good way to do it, a plain fake class is fine too.  
> List with All / Unread filter chips and an unread count badge. Pull to refresh.  
> Optimistic mark-as-read (on open) and Mark all read, both with rollback if the mock save fails. Protect against double taps.  
> Tapping a notice expands it in place to show the full text. There is no separate detail screen. Read state survives an app restart (local storage). all these requirement are fulfilled?

**Reason for asking**

Rather than assuming the implementation met the brief, I asked for a requirement-by-requirement audit of the main user flows.

**Reported result**

The assistant checked the listed requirements against the implementation and its tests, and provided code references and verification evidence.

### Follow-up 4 — Understand theme and language behaviour

**Prompt sent**

> how to switch language or theme

**Reason for asking**

At this point I wanted to understand whether theme and locale were controlled by the operating system or by application settings.

**Reported result**

The assistant explained the existing system-driven behaviour and how to change the operating-system or browser settings that controlled it.

### Follow-up 5 — Evaluate the settings interaction

**Prompt sent**

> is the apprach is good or should add a right appbar action drawer to add theme, language swich?

**Reason for asking**

I wanted to evaluate whether adding in-app controls would improve usability without moving away from the supplied wireframe or adding unnecessary navigation.

**Reported result**

The assistant recommended retaining system defaults and avoiding a new drawer. It suggested a compact menu in the existing header as a smaller alternative if in-app controls were needed.

### Follow-up 6 — Implement the settings menu

**Prompt sent**

> PopupMenuButton (⋮) add this too with existing feature

**Reported result**

- Added a header popup menu for System/Light/Dark theme selection and English/Bangla language selection.
- Added persisted theme preference support while retaining System as the default.
- Moved shared dependency-injection providers to the application-wide `core/di` location.
- Added localization keys and tests for defaults, persistence, menu selection, language switching, and compact header layout.
- Visual verification exposed a locale-refresh issue in the filter chips; the implementation was corrected and covered by tests.

### Follow-up 7 — Improve light-theme contrast

**Prompt sent**

> in light theme the text, card, icon all are looking fade

**Reason for asking**

The initial light theme did not provide enough visual separation. I reported the visible issue and asked for a refinement rather than accepting the generated styling as finished.

**Reported result**

- The assistant identified low-contrast secondary text and weak separation between cards and the page background.
- It adjusted secondary text, page tint, card borders, and skeleton contrast while retaining the brand color.
- Contrast-related tests and a visual check of the light theme were added or rerun.

### Follow-up 8 — Understand the dependency-injection structure

**Prompt sent**

> what is @lib/core/di/

**Reason for asking**

I wanted to understand why shared providers were placed in `core/di` and what responsibility that folder had.

**Reported result**

The assistant explained the application-wide dependency providers and the reason for moving shared storage dependencies out of the notices feature: the header settings menu needed access to shared preferences without creating an inverted feature dependency.

### Follow-up 9 — Add directional swipe actions

**Prompts sent**

> Swipe to mark read or unread with undo. is this implemented

> yes with directional swip not toggle button

**Reason for asking**

I first checked whether the optional swipe behaviour already existed. After confirming that it did not, I clarified the interaction: the action needed to depend on swipe direction, not a toggle button.

**Reported result**

- Added the mark-as-unread path through the repository, use case, mock API, and persistence layers.
- Refactored the read-state operation so read and unread changes shared rollback and retry behaviour.
- Added directional swipe interactions: right to mark read and left to mark unread.
- Added Undo feedback, failure recovery, accessibility actions, localization, and tests for both directions and edge cases.

### Follow-up 10 — Specify refresh loading behaviour

**Prompt sent**

> when pull for refresh the loading skeleton placeholder will show

**Reason for asking**

I wanted pull-to-refresh to display the loading skeleton specified by the assessment's state requirements, rather than leaving the existing list visible during the request.

**Reported result**

- Updated the refresh state transition to show the five-card skeleton while the refresh request was running.
- Retained the fetched notices so a failed refresh could recover to the existing content and show the retry feedback.
- Added overlap protection and controller/widget tests for the refresh transition.
- Verified the refresh flow in the release web build at the recorded viewport.

### Follow-up 11 — Verify the required offline error state

**Prompt sent**

> 3. Error State ... Turn off the internet connection to see this state. ... specially Turn off the internet connection to see this state. is all the requirements fulfilled

**Reason for asking**

The mock API used local data, so I questioned whether disconnecting the internet would actually trigger the error state required by the brief. This was a check for a gap between the implementation and the assessment's specified demonstration method.

**Reported result**

- The assistant identified that a local-only mock API would not fail merely because the device went offline.
- It added network-status checking before simulated repository operations.
- Offline loading and refresh now produced the error state with retry; offline save operations rolled back and displayed failure feedback.
- Offline/reconnect tests and visual checks were added or rerun.

### Follow-up 12 — Continue state verification

**Prompt sent**

> continue

**Reported result**

The assistant continued checking the remaining UI states, including the general empty state, initial loading skeleton, and Unread empty state, using the debug controls and release web build.

### Follow-up 13 — Review the quality of this AI usage log

**Prompt sent**

> AI_USES_LOG.md is actually a tricks to verify me how much efficiently i can prompt ai and generate optimized best output. so is it required to update the md file to demonstrate my top notch prompting ability should you modify it

**Reason for asking**

I wanted to make sure the log communicated effective AI-assisted development rather than looking like a list of disconnected commands.

**Reported result**

The assistant advised keeping the record honest instead of retroactively rewriting prompts to make them appear more sophisticated. It also identified a missing prompt in the log and recommended documenting the actual workflow and outcomes clearly.

---

## 4. What this process demonstrates

The development record shows several ways I used AI during implementation:

1. **Specification-driven generation:** I provided the assessment brief and an existing PRD before asking for implementation.
2. **Incremental delivery:** I divided the work into stages instead of relying only on one large code-generation request.
3. **Requirement verification:** I asked the assistant to audit important assessment requirements against the code and tests.
4. **Targeted correction:** When I noticed a concrete issue—such as weak light-theme contrast or refresh loading behaviour—I described the issue and requested a focused change.
5. **Clarification of interaction details:** I refined ambiguous behaviour, such as specifying directional swipes rather than a toggle.
6. **Edge-case investigation:** I questioned whether local mock data could satisfy the brief's offline error-state demonstration and asked for the gap to be addressed.
7. **Understanding the generated code:** I asked about architectural decisions and dependencies so I could understand the implementation rather than treating generated code as a black box.
8. **Verification before completion:** I asked for tests, static analysis, and visual checks instead of relying only on the assistant's claim that a task was complete.

## 5. Verification record

The development notes report the following checkpoints:

| Checkpoint | Reported result |
|---|---:|
| After settings-menu and locale work | 78 tests passing |
| After light-theme contrast refinement | 80 tests passing |
| After directional swipe support | 93 tests passing |
| After refresh skeleton behaviour | 95 tests passing |
| After offline error-state support | 98 tests passing |

The notes also report clean `flutter analyze` runs and successful release web builds at the relevant checkpoints. These are historical results from the development record; the final repository should be checked again before submission.

## 6. Remaining submission responsibilities

The development record states that the AI did not create or fabricate the required screenshots or screen recording. Those assets must be captured from the actual running application and added to the submission.

Before submitting, I should personally:

- Run `dart format .`.
- Run `flutter analyze`.
- Run `flutter test`.
- Build and launch the application using the documented commands.
- Recheck the required states on the target device or agreed viewport.
- Review the Git history and ensure the submitted source matches the tested version.
- Be prepared to explain the architecture, state transitions, repository flow, persistence strategy, rollback logic, and the purpose of the tests.

---

**Final note:** This log records the actual prompts and the development outcomes described in the supplied session notes. It is not intended to claim that every prompt was perfectly phrased. The evidence of effective AI use is the complete workflow: giving the tool context, evaluating its output, identifying gaps, refining requirements, and verifying the result.
