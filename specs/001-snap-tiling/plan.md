# Implementation Plan: Ultimate macOS Tiling / Snap Tool

**Branch**: `001-snap-tiling` | **Date**: 2026-01-15 | **Spec**: [specs/001-snap-tiling/spec.md](spec.md)
**Input**: Feature specification from `/specs/001-snap-tiling/spec.md`

**Note**: This template is filled in by the `/speckit.plan` command. See `.github/agents/speckit.plan.agent.md` for the execution workflow.

## Summary

Build a macOS menu bar app that provides Windows-style drag-to-edge snapping (left/right/top)
with a subtle overlay preview and deterministic auto reflow up to 4 windows per display.
The core layout algorithm is a pure `LayoutEngine` that maps (display visible frame,
group windows, ordering, snap intent) → (windowId → CGRect) and is unit-tested.

Implementation uses macOS Accessibility (AXUIElement) to read/move/resize windows,
CoreGraphics to enumerate/map windows, and NSScreen visible frames for correct sizing
around menu bar/dock/notch.

## Technical Context

<!--
  ACTION REQUIRED: Replace the content in this section with the technical details
  for the project. The structure here is presented in advisory capacity to guide
  the iteration process.
-->

**Language/Version**: Swift 5.9+ (Xcode toolchain)  
**Primary Dependencies**: SwiftUI + AppKit + CoreGraphics + ApplicationServices (AX) (no 3rd-party)  
**Storage**: UserDefaults (settings only)  
**Testing**: XCTest (unit tests for pure layout math; integration tests where feasible)  
**Target Platform**: macOS 13+ (menu bar app)  
**Project Type**: Native macOS app (single Xcode project)  
**Performance Goals**: <50ms layout compute; <150ms end-to-end snap response; overlay feedback during drag  
**Constraints**: Local-only (no network), Accessibility permission only, event-driven (no idle polling), deterministic frames  
**Scale/Scope**: Per-display groups up to 4 windows; do nothing for >4 in group

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

### MacSnap Gates (from .specify/memory/constitution.md)

- **Scope**: No nested layouts, no Spaces manager, no macOS full-screen automation.
- **Group size**: Any behavior for >4 windows in a snap group MUST be a no-op.
- **User control**: No background resizing; windows resize only on user-initiated snap.
- **Determinism**: Same inputs MUST yield the same frames.
- **Testing**: Layout engine changes MUST include unit tests; bug fixes MUST add regression tests; add integration tests for permissions/window enumeration where feasible.
- **Privacy**: No network calls; request only Accessibility permissions; never record keystrokes; avoid persisting/logging window titles beyond operational need.
- **Performance**: Target <50ms layout compute and <150ms end-to-end; prefer event-driven hooks; avoid heavy accessibility queries in hot loops.
- **Reliability**: Zero crashes; all errors caught/logged and surfaced as non-blocking notifications.

## Project Structure

### Documentation (this feature)

```text
specs/001-snap-tiling/
├── plan.md              # This file (/speckit.plan command output)
├── research.md          # Phase 0 output (/speckit.plan command)
├── data-model.md        # Phase 1 output (/speckit.plan command)
├── quickstart.md        # Phase 1 output (/speckit.plan command)
├── contracts/           # Phase 1 output (/speckit.plan command)
└── tasks.md             # Phase 2 output (/speckit.tasks command - NOT created by /speckit.plan)
```

### Source Code (repository root)
<!--
  ACTION REQUIRED: Replace the placeholder tree below with the concrete layout
  for this feature. Delete unused options and expand the chosen structure with
  real paths (e.g., apps/admin, packages/something). The delivered plan must
  not include Option labels.
-->

```text
MacSnap.xcodeproj/

MacSnap/
├── App/
│   ├── MacSnapApp.swift           # App entry
│   └── MenuBarController.swift    # Status item + settings window
├── UI/
│   ├── OverlayPreviewWindow.swift # Transparent overlay window per display
│   └── SettingsView.swift         # Minimal settings UI
├── Services/
│   ├── PermissionManager.swift
│   ├── WindowManager.swift
│   ├── DisplayManager.swift
│   ├── SnapDetector.swift
│   └── NotificationService.swift
├── Domain/
│   ├── Models.swift               # SnapIntent, LayoutGroup, WindowRef, etc.
│   └── Settings.swift             # UserDefaults-backed settings
└── Layout/
  ├── LayoutEngine.swift         # Pure layout computation
  └── LayoutMath.swift           # Pixel rounding + splitting helpers

MacSnapTests/
└── Layout/
  ├── LayoutEngineTests.swift
  └── LayoutMathTests.swift

MacSnapIntegrationTests/           # where feasible (permissions/window enumeration)
└── PermissionsAndEnumerationTests.swift
```

**Structure Decision**: Single native macOS Xcode project with explicit separation
between UI/services (impure) and layout logic (pure, unit-tested).

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

| Violation | Why Needed | Simpler Alternative Rejected Because |
|-----------|------------|-------------------------------------|
| [e.g., 4th project] | [current need] | [why 3 projects insufficient] |
| [e.g., Repository pattern] | [specific problem] | [why direct DB access insufficient] |
