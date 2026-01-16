# Data Model: Ultimate macOS Tiling / Snap Tool

**Feature**: [spec.md](spec.md)  
**Plan**: [plan.md](plan.md)  
**Date**: 2026-01-15

This is a conceptual model for the feature (not a persistence schema).

## Entities

### Display

Represents a physical display and its usable tiling rectangle.

- **displayId**: Stable display identifier (e.g., `CGDirectDisplayID`)
- **visibleFrame**: The usable rectangle for placement (from `NSScreen.visibleFrame`)

### Window

Represents a user-facing app window we can move/resize.

- **windowId**: `CGWindowID` (used as the stable identifier across the system)
- **pid**: Owning process identifier
- **frame**: Current window frame (in screen coordinates)
- **isMinimized**: Whether the window is minimized (minimized windows are ignored)
- **canMove/canResize**: Capability flags derived from accessibility attributes (best-effort)

### SnapZone

A region used to infer snap intent.

- **type**: `left | right | top`
- **threshold**: Distance from edge to consider “in zone”

### SnapIntent

The user’s intent at the time of snap.

- **case left**
- **case right**
- **case topMaximize**

### LayoutSlot

A deterministic target rectangle for a window.

- **index**: 0-based index in stable ordering
- **rect**: Target rectangle

### LayoutGroup

The set of windows on a display governed by the tiler.

- **displayId**: The display this group belongs to
- **windowIds**: Ordered list of window ids (size 0..4)
- **lastIntent**: Last snap intent applied (optional, used for ordering decisions)

**Constraints**:
- Max size is 4 windows.
- Attempting to add a 5th window is a strict no-op.

### Settings

Preferences stored locally in `UserDefaults`.

- **dragSnappingEnabled**: Bool
- **overlayPreviewEnabled**: Bool
- **snapSensitivity**: Distance threshold (points/pixels)
- **maximizeRemovesFromGroup**: Bool (default true)
- **notifyOnRefusal**: Bool (default true)

### Notification

A non-blocking user-facing message.

- **kind**: `permissionRequired | snapRefused | operationFailed`
- **message**: Human-readable string

## State Transitions

### Group membership

- **Join**: On user snap to left/right, the active window attempts to join the display group.
- **No-op**: If join would exceed 4 windows, group and window frames do not change.
- **Maximize**:
  - If `maximizeRemovesFromGroup=true`: remove window from group.
  - Else: treat maximize as a snap action that can still reflow the group (future extension; optional).

