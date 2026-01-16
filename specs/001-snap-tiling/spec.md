# Feature Specification: Ultimate macOS Tiling / Snap Tool

**Feature Branch**: `001-snap-tiling`  
**Created**: 2026-01-15  
**Status**: Draft  
**Input**: A macOS app that enables drag-to-snap (left/right/top maximize), deterministic
auto reflow up to 4 windows per display, and does nothing when a 5th window would join.

## User Scenarios & Testing *(mandatory)*

<!--
  IMPORTANT: User stories should be PRIORITIZED as user journeys ordered by importance.
  Each user story/journey must be INDEPENDENTLY TESTABLE - meaning if you implement just ONE of them,
  you should still have a viable MVP (Minimum Viable Product) that delivers value.
  
  Assign priorities (P1, P2, P3, etc.) to each story, where P1 is the most critical.
  Think of each story as a standalone slice of functionality that can be:
  - Developed independently
  - Tested independently
  - Deployed independently
  - Demonstrated to users independently
-->

### User Story 1 - Drag-to-Snap With Preview (Priority: P1)

As a user, I can drag a window to an edge and have it snap instantly into a predictable
region, with a subtle preview overlay while dragging.

**Why this priority**: This is the core promise ("Windows-style" snapping) and the
minimum usable product.

**Independent Test**: Can be tested by snapping a single window to left, right, and top
on a display and verifying the final window frame matches the target region.

**Acceptance Scenarios**:

1. **Given** drag snapping is enabled and permission is granted, **When** I drag a window
  near the left edge and release, **Then** the window snaps to fill the left region of
  its current display.
2. **Given** drag snapping is enabled and permission is granted, **When** I drag a window
  near the right edge and release, **Then** the window snaps to fill the right region
  of its current display.
3. **Given** drag snapping is enabled and permission is granted, **When** I drag a window
  near the top edge and release, **Then** the window "maximizes" to fill the visible
  display area without entering macOS full-screen.
4. **Given** overlay preview is enabled, **When** I drag a window within the snap
  sensitivity threshold of a snap zone, **Then** I see a subtle overlay preview of the
  target placement.
5. **Given** permission is not granted, **When** I attempt to snap a window, **Then**
  the system refuses safely (no window frames are changed), shows a non-blocking
  notification explaining what is needed, and does not crash.

---

### User Story 2 - Deterministic Auto Reflow (Up to 4) (Priority: P2)

As a user, when I snap multiple windows on the same display, the tool automatically
reflows them into equal-sized slots with deterministic ordering, up to 4 windows.

**Why this priority**: Predictable multi-window layout is the main differentiator over
simple two-way snapping.

**Independent Test**: Can be tested by snapping 2, 3, 4, then attempting a 5th window on
the same display and verifying the resulting frames and the no-op behavior.

**Acceptance Scenarios**:

1. **Given** one snapped window on a display, **When** I snap a second window, **Then**
  the two windows become a 50/50 split (two equal columns).
2. **Given** two snapped windows on a display, **When** I snap a third window, **Then**
  all three windows become equal-width columns across the display.
3. **Given** three snapped windows on a display, **When** I snap a fourth window, **Then**
  all four windows become equal-sized in a 2x2 grid.
4. **Given** four windows are already in the active layout group on a display, **When** I
  attempt to snap a fifth window into that group, **Then** the system does nothing (no
  window frames are changed) and an optional notification may be shown.
5. **Given** I snap windows in a specific sequence, **When** the same sequence is
  repeated with the same window set and display geometry, **Then** the resulting frames
  are identical.

---

### User Story 3 - Multi-Display Groups + Minimal Settings (Priority: P3)

As a user, I can use snapping on multiple displays independently, and I can adjust a
small set of settings to match my preferences.

**Why this priority**: Multi-monitor users are common in the target audience; minimal
settings keep the product useful without becoming complex.

**Independent Test**: Can be tested by snapping windows on two displays and verifying
groups and reflows do not affect the other display.

**Acceptance Scenarios**:

1. **Given** I have two displays, **When** I snap windows on display A, **Then** only the
  windows on display A are reflowed.
2. **Given** a window is moved so that most of it is on a different display, **When** I
  snap it, **Then** it snaps within the display that contains the largest portion of
  the window.
3. **Given** drag snapping is disabled in settings, **When** I drag a window near a snap
  edge and release, **Then** the system does not change the window frame.
4. **Given** "maximize removes from group" is enabled (default), **When** I snap a window
  to maximize, **Then** that window is no longer governed by the display's active layout
  group.
5. **Given** my machine is offline, **When** I use snapping and reflow, **Then** all
  functionality works normally (the app does not require network access).

---

### Edge Cases

<!--
  ACTION REQUIRED: The content in this section represents placeholders.
  Fill them out with the right edge cases.
-->

- Accessibility permission is not granted: snapping is refused safely and the user is
  informed without blocking or crashing.
- A window cannot be resized or moved (app restrictions): no crash; leave window as-is
  and notify non-blockingly.
- A window is macOS full-screen already: the system does not attempt to change
  full-screen state; snapping behavior is refused or no-op.
- A window overlaps two displays: snapping uses the display containing the largest
  portion of the window.
- Display usable area changes (dock/menu bar/notch changes, display connect/disconnect):
  subsequent user-initiated snaps use the updated visible area.
- Rapid repeated snaps: results remain deterministic and do not create layout drift.
- Attempting to add a 5th window: strict no-op; existing windows are not disturbed.

## Requirements *(mandatory)*

### Constitution Constraints (MacSnap) *(mandatory for this repo)*

- This feature explicitly excludes nested layouts, Spaces management, and macOS
  full-screen automation.
- Layout groups are capped at 4 windows per display; attempts to exceed the cap are a
  strict no-op.
- Performance targets: layout computation <50ms and end-to-end snap <150ms on typical
  machines.
- Privacy/security: local-only; minimum required permissions (Accessibility); no
  keystroke recording; no window title recording beyond operational need.
- UX rules: 2 windows = 50/50; 3 windows = equal columns; 4 windows = equal 2x2.

### Assumptions & Dependencies

- The app operates only on standard windowed applications; it does not enter or exit
  macOS full-screen on the user's behalf.
- Snapping requires Accessibility permission; without it, snap actions are refused
  safely with a non-blocking notification.
- "Typical machine" means a consumer Mac from the last ~5 years running a supported
  macOS version.

<!--
  ACTION REQUIRED: The content in this section represents placeholders.
  Fill them out with the right functional requirements.
-->

### Functional Requirements

- **FR-001**: Users MUST be able to snap a window by dragging it to the left edge.
- **FR-002**: Users MUST be able to snap a window by dragging it to the right edge.
- **FR-003**: Users MUST be able to "maximize" a window by dragging it to the top edge
  without entering macOS full-screen.
- **FR-004**: The system MUST show a placement preview overlay while a dragged window is
  within the snap sensitivity threshold of a snap zone (when enabled).
- **FR-005**: The system MUST maintain an independent layout group per display.
- **FR-006**: For N windows in a display's active layout group, where N ∈ {2,3,4}, the
  system MUST assign equal-sized slots using this deterministic strategy:
  - N=2: two equal columns.
  - N=3: three equal columns.
  - N=4: 2x2 grid of equal rectangles.
- **FR-007**: When a snap would cause a display's active layout group to exceed 4
  windows, the system MUST perform a strict no-op (do not change any window frames).
- **FR-008**: The system MUST apply a deterministic window ordering policy:
  - Newest snapped window prefers the slot nearest the snap intent (leftmost for left,
    rightmost for right).
  - Reflows preserve relative order where possible.
- **FR-009**: The system MUST be deterministic: repeating the same snap sequence with
  the same window set and display geometry yields the same final frames.
- **FR-010**: The system MUST never resize or reposition windows unless a user
  initiates a snap action.
- **FR-011**: The system MUST provide minimal settings:
  - Enable/disable drag snapping.
  - Overlay preview on/off.
  - Snap sensitivity threshold.
  - "Maximize removes from group" toggle (default: enabled).
  - Optional: notification on snap refusal (>4) (default: enabled).
- **FR-012**: The system MUST be local-only and MUST not perform network calls.
- **FR-013**: The system MUST require only Accessibility permission for operation.
- **FR-014**: The system MUST not record keystrokes.
- **FR-015**: The system MUST not persist or log window titles beyond what is required
  for operation.
- **FR-016**: The system MUST handle operational errors without crashing and MUST show
  non-blocking notifications for failures that impact snapping.

### Key Entities *(include if feature involves data)*

- **Display**: A physical screen, with a visible (usable) area for placing windows.
- **Window**: A user-visible application window that may be moved/resized.
- **Snap Zone**: A screen-edge zone (left, right, top) that indicates a target action.
- **Layout Group**: The set of windows on a display currently governed by the tiler.
- **Layout Slot**: A deterministic target rectangle assigned to a window.
- **Snap Intent**: The user's target zone (left/right/top) used for ordering decisions.
- **Setting**: A user preference that changes snap behavior (enable, overlay, threshold,
  maximize-group behavior, refusal notification).
- **Notification**: A non-blocking user-facing message about success/refusal/errors.

## Success Criteria *(mandatory)*

<!--
  ACTION REQUIRED: Define measurable success criteria.
  These must be technology-agnostic and measurable.
-->

### Measurable Outcomes

- **SC-001**: A snap action (drag-release to left/right/top) completes in under 150ms
  end-to-end for 95% of attempts on a typical machine.
- **SC-002**: Layout computation time is under 50ms for 95% of attempts for groups of
  size 1-4 windows.
- **SC-003**: For repeated snap sequences with identical inputs, final window frames are
  identical 100% of the time.
- **SC-004**: Adding a 5th window to a 4-window layout group results in a strict no-op
  in 100% of attempts (no existing window frame changes).
- **SC-005**: The app produces zero crashes during a 60-minute interactive session of
  snapping/reflowing across at least two displays.
- **SC-006**: The app makes zero network requests during normal operation.
