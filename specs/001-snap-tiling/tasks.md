---

description: "Task list for Ultimate macOS Tiling / Snap Tool"
---

# Tasks: Ultimate macOS Tiling / Snap Tool

**Input**: Design documents from `/specs/001-snap-tiling/`
**Prerequisites**: plan.md (required), spec.md (required), plus research.md, data-model.md, contracts/, quickstart.md

**Tests**: Required for layout engine math/assignment and regressions; add integration tests for permission state + basic window enumeration where feasible.

**Organization**: Tasks are grouped by user story to enable independent implementation and testing.

## Format

Every task MUST follow:

Example: `- [ ] T012 [P] [US1] Implement SnapDetector in MacSnap/Services/SnapDetector.swift`

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Initialize the macOS app skeleton and repo scaffolding.

- [ ] T001 Create Xcode project + targets (App + unit tests + integration tests) in MacSnap.xcodeproj
- [X] T002 [P] Add app entry point and menu bar wiring in MacSnap/App/MacSnapApp.swift
- [X] T003 [P] Implement status bar icon with "Settings…" and "Quit" actions in MacSnap/App/MenuBarController.swift
- [X] T004 [P] Create Settings window shell (no functionality yet) in MacSnap/UI/SettingsView.swift
- [X] T005 [P] Add logging utility wrapper (os_log) with runtime debug toggle in MacSnap/Services/Logging.swift
- [X] T006 [P] Add non-blocking notification/toast service abstraction in MacSnap/Services/NotificationService.swift
- [X] T007 Add basic app-wide error boundary helpers (catch/log/notify) in MacSnap/Services/ErrorHandling.swift

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Core primitives that block all user stories (permissions, window/display access, domain models, pure layout engine).

- [X] T008 Implement settings model + defaults persisted to UserDefaults in MacSnap/Domain/Settings.swift
- [X] T009 Implement domain models (SnapIntent, LayoutGroup, WindowRef, DisplayId) in MacSnap/Domain/Models.swift
- [X] T010 Implement Accessibility permission checks and “open System Settings” affordance in MacSnap/Services/PermissionManager.swift
- [X] T011 Implement window enumeration (visible/standard windows, ignore minimized) in MacSnap/Services/WindowManager.swift
- [X] T012 Implement focused window detection in MacSnap/Services/WindowManager.swift
- [X] T013 Implement window frame read/write with retries/backoff for stubborn apps in MacSnap/Services/WindowManager.swift
- [X] T014 Implement display mapping: choose display by largest window intersection in MacSnap/Services/DisplayManager.swift
- [X] T015 Implement tiling rect computation from NSScreen.visibleFrame in MacSnap/Services/DisplayManager.swift
- [X] T016 Implement coordinate conversion helpers (AX ↔ screen coordinates) in MacSnap/Services/DisplayManager.swift

### Layout Engine (Pure) — Tests First

- [X] T017 [P] Define pure layout math helpers (split columns/rows, 2x2 grid) in MacSnap/Layout/LayoutMath.swift
- [X] T018 [P] Define deterministic pixel rounding utilities and remainder distribution rules in MacSnap/Layout/LayoutMath.swift
- [X] T019 [P] Write unit tests for LayoutMath splitting + pixel rounding in MacSnapTests/Layout/LayoutMathTests.swift
- [X] T020 Implement LayoutEngine contract (1/2/3/4 + no-op at 5+) in MacSnap/Layout/LayoutEngine.swift
- [X] T021 Write unit tests for LayoutEngine frames, non-overlap, determinism in MacSnapTests/Layout/LayoutEngineTests.swift

### Integration Smoke Tests (Feasible)

- [ ] T022 Implement basic permission state test harness (skippable if not trusted) in MacSnapIntegrationTests/PermissionsAndEnumerationTests.swift
- [ ] T023 Implement basic window enumeration smoke test (skippable if not trusted) in MacSnapIntegrationTests/PermissionsAndEnumerationTests.swift

**Checkpoint**: Foundation ready — user story work can begin.

---

## Phase 3: User Story 1 - Drag-to-Snap With Preview (Priority: P1) 🎯 MVP

**Goal**: Snap a window to left/right/top with a subtle preview overlay during drag.

**Independent Test**: Run the app, grant Accessibility permission, then drag one window to left/right/top and verify it snaps to the correct visible-frame region; preview overlay appears near the edge.

### Tasks

- [X] T024 [P] [US1] Implement snap zone detection for left/right/top based on window frame proximity in MacSnap/Services/SnapDetector.swift
- [X] T025 [P] [US1] Implement overlay preview window (transparent, no focus steal) in MacSnap/UI/OverlayPreviewWindow.swift
- [X] T026 [P] [US1] Implement overlay renderer for target CGRect highlight in MacSnap/UI/OverlayPreviewWindow.swift
- [X] T027 [US1] Implement drag lifecycle detection (event-driven preferred; hybrid only while dragging) in MacSnap/Services/DragMonitor.swift
- [X] T028 [US1] Wire DragMonitor → SnapDetector → OverlayPreview updates (throttled) in MacSnap/App/MenuBarController.swift
- [X] T029 [US1] On drag end, commit snap using LayoutEngine (group size 1) via WindowManager in MacSnap/App/MenuBarController.swift
- [X] T030 [US1] If permission missing, refuse snap with non-blocking notification (no frame changes) in MacSnap/App/MenuBarController.swift

**Checkpoint**: US1 works independently.

---

## Phase 4: User Story 2 - Deterministic Auto Reflow (Up to 4) (Priority: P2)

**Goal**: Maintain a per-display layout group up to 4 windows; reflow into equal slots deterministically; strict no-op on 5th.

**Independent Test**: Snap 2 windows → verify 50/50; snap 3 → verify 3 equal columns; snap 4 → verify 2x2; attempt 5th → verify no windows moved/resized.

### Tests (Required for the layout engine + grouping rules)

- [ ] - [X] T031 [P] [US2] Add unit tests for group ordering rules (left intent → leftmost slot, right intent → rightmost slot) in MacSnapTests/Grouping/GroupManagerTests.swift
- [ ] T032 [P] [US2] Add unit test for strict no-op when adding 5th window (no frames changed) in MacSnapTests/Grouping/GroupManagerTests.swift

### Implementation

- [X] T033 [P] [US2] Implement GroupManager data model (per-display groups, ordered windowIds) in MacSnap/Services/GroupManager.swift
- [X] T034 [US2] Implement proposeJoin logic with intent-based insertion and stable ordering in MacSnap/Services/GroupManager.swift
- [X] T035 [US2] Implement strict no-op behavior for >4 and refusal notification hook in MacSnap/Services/GroupManager.swift
- [X] T036 [US2] Integrate group membership updates on snap commit in MacSnap/App/MenuBarController.swift
- [X] T037 [US2] Compute reflow frames using LayoutEngine for group sizes 2-4 and apply via WindowManager in MacSnap/App/MenuBarController.swift
- [X] T038 [US2] Implement optional “snap refused (>4)” notification in MacSnap/Services/NotificationService.swift
- [X] T039 [US2] Ensure reflows preserve relative order where possible (stable ordering) in MacSnap/Services/GroupManager.swift

**Checkpoint**: US2 works independently and deterministically.

---

## Phase 5: User Story 3 - Multi-Display Groups + Minimal Settings (Priority: P3)

**Goal**: Groups and snapping operate independently per display, and users can toggle minimal settings.

**Independent Test**: Snap windows on two displays and confirm reflow is isolated per display; change settings and confirm behavior changes without restarting.

### Tasks

- [X] T040 [US3] Ensure group keying is by DisplayId and not global in MacSnap/Services/GroupManager.swift
- [X] T041 [US3] When committing a snap, map the window to display-by-largest-intersection and use that display’s group in MacSnap/App/MenuBarController.swift
- [X] T042 [US3] Handle windows moving between displays: remove from old display group on next snap and reassign in MacSnap/Services/GroupManager.swift
- [X] T043 [P] [US3] Implement Settings UI toggles (drag snapping, overlay preview) in MacSnap/UI/SettingsView.swift
- [X] T044 [P] [US3] Implement Settings UI controls (threshold slider, maximize-removes-from-group, notify-on-refusal) in MacSnap/UI/SettingsView.swift
- [X] T045 [US3] Bind SettingsView to UserDefaults-backed Settings model in MacSnap/Domain/Settings.swift
- [X] T046 [US3] Apply settings live in DragMonitor/SnapDetector/OverlayPreview pipeline in MacSnap/App/MenuBarController.swift

**Checkpoint**: US3 works independently.

---

## Final Phase: Polish & Cross-Cutting Concerns

**Purpose**: Reliability, performance, documentation, and CI.

- [ ] T047 [P] Add structured error logging + os_signpost timings for snap pipeline in MacSnap/Services/Logging.swift
- [ ] T048 Add performance guardrails: throttle overlay updates and avoid heavy AX queries in hot loops in MacSnap/Services/DragMonitor.swift
- [ ] T049 Add “window disappeared mid-drag” handling (safe no-op + notify) in MacSnap/App/MenuBarController.swift
- [ ] T050 Add “window cannot resize/move” handling (best-effort + notify) in MacSnap/Services/WindowManager.swift
- [ ] T051 Add unit test for LayoutEngine strict no-op when group size is 5+ in MacSnapTests/Layout/LayoutEngineTests.swift
- [ ] T052 Write README covering install/run, permissions, how snapping works, troubleshooting in README.md
- [ ] T053 Add CHANGELOG and known limitations section in CHANGELOG.md
- [ ] T054 Add GitHub Actions CI to build + run unit tests in .github/workflows/ci.yml
- [ ] T055 (Optional) Add Homebrew cask/notarization notes in docs/distribution.md

---

## Dependencies & Execution Order

### User Story Completion Order

- US1 (P1) depends on: Phase 1 + Phase 2
- US2 (P2) depends on: Phase 1 + Phase 2 + US1 snap commit plumbing
- US3 (P3) depends on: Phase 1 + Phase 2 + US1/US2 (adds multi-display correctness + settings UI)

### Dependency Graph

Setup → Foundational → US1 → US2 → US3 → Polish

---

## Parallel Execution Examples

### US1

- [P] tasks T024–T026 can be implemented in parallel (separate files).

### US2

- [P] tasks T031–T033 can be implemented in parallel (tests + GroupManager skeleton).

### US3

- [P] tasks T043–T044 can be implemented in parallel (Settings UI pieces).

---

## Implementation Strategy

### MVP Scope (Recommended)

- Implement Phase 1 + Phase 2 + US1.

### Incremental Delivery

1. Setup + Foundational (permission/window/display + pure layout + tests)
2. US1 drag-to-snap + preview (single window)
3. US2 grouping + deterministic reflow (2–4 windows, strict no-op at 5)
4. US3 multi-display correctness + settings UI
5. Polish reliability/performance/docs/CI
