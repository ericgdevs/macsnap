# Research: Ultimate macOS Tiling / Snap Tool

**Feature**: [spec.md](spec.md)  
**Plan**: [plan.md](plan.md)  
**Date**: 2026-01-15

This file captures key implementation decisions so the plan has no unresolved clarifications.

## Decision 1: How to identify a window consistently

- **Decision**: Use `CGWindowID` as the stable identifier in layout/group logic.
- **Rationale**: It is numeric, deterministic, and works well as a key in `LayoutEngine` I/O.
- **How**:
  - Enumerate candidate windows via `CGWindowListCopyWindowInfo`.
  - When operating via Accessibility, extract the window number (window id) from the AX window
    using the window-number attribute (commonly exposed as a numeric window id).
- **Alternatives considered**:
  - Process id + index: less stable and harder to persist across enumeration.
  - Window title: privacy-sensitive and unstable.

## Decision 2: How to detect drag-to-snap without idle polling

- **Decision**: Prefer event-driven detection; use a hybrid only while the user is actively dragging.
- **Rationale**: Constitution discourages polling; responsiveness must still feel instant.
- **Approach**:
  - Primary: use event taps (or equivalent event monitoring) to detect mouse drag state transitions.
  - While dragging: compute snap intent by checking the active/focused window frame against
    snap zones and show overlay preview.
  - On drag end (mouse up): commit the snap by applying frames.
  - When idle: no polling.
- **Alternatives considered**:
  - Constant polling of focused window frame: rejected (hot loop while idle).
  - Pure AX notifications: can be unreliable across apps/OS versions; keep as optional enhancement.

## Decision 3: Display mapping and usable tiling rect

- **Decision**: Use `NSScreen.visibleFrame` as the canonical tiling rectangle.
- **Rationale**: It respects menu bar, dock, notch, and OS-reserved regions.
- **Approach**:
  - Map windows to displays by choosing the display containing the largest portion of the window.
  - All layouts for a group are computed within that display’s visible frame.

## Decision 4: Deterministic layout math and pixel rounding

- **Decision**: Do all layout splitting in integer pixel space and distribute remainder pixels deterministically.
- **Rationale**: Prevent 1px gaps/overlaps from floating-point rounding and ensure determinism.
- **Approach**:
  - Convert tiling rect to integer pixel bounds.
  - For N columns/rows: compute base width/height via integer division.
  - Distribute leftover pixels to the earliest slots (e.g., left-to-right, top-to-bottom).
- **Alternatives considered**:
  - CGFloat math with `.integral`: can drift depending on rounding direction.

## Decision 5: Group membership and no-op behavior at 5+

- **Decision**: Track one `LayoutGroup` per display with a hard cap of 4 windows.
- **Rationale**: Matches product spec and constitution: >4 must do nothing.
- **Rules**:
  - Joining: a snap action attempts to add the target window to that display group.
  - If size would exceed 4: strict no-op (no window frames changed).
  - Maximize: default behavior removes the window from the group (configurable).

## Decision 6: Minimal settings storage

- **Decision**: Use `UserDefaults` for settings only.
- **Rationale**: No persistence beyond preferences is needed for MVP; avoids privacy risk.
- **Alternatives considered**:
  - History database: rejected (scope + privacy).

## Decision 7: Error handling and notifications

- **Decision**: Treat all window ops as fallible; fail per-window without crashing; notify non-blockingly.
- **Rationale**: Some apps restrict resizing/moving; permission can change.
- **Approach**:
  - Any failed resize/move returns an error object; the system skips that window and continues.
  - If an operation impacts the user-visible result, show a small notification.

