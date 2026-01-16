# Contract: Core Services

These are conceptual contracts (protocol boundaries) to keep logic testable and deterministic.

## PermissionManager

Responsibilities:
- Determine whether Accessibility permission is granted.
- Provide a user-guidance action to open System Settings when missing.

Contract:
- `isTrusted() -> Bool`
- `requestIfNeeded() -> Void` (non-blocking)

## WindowManager

Responsibilities:
- Enumerate candidate windows (non-minimized, standard windows).
- Read window frame.
- Set window frame.

Contract:
- `focusedWindowId() throws -> CGWindowID`
- `frame(windowId: CGWindowID) throws -> CGRect`
- `setFrame(windowId: CGWindowID, frame: CGRect) throws -> Void`
- `enumerateVisibleWindows() throws -> [CGWindowID]`

Error handling:
- All methods are fallible; callers must catch and surface errors non-blockingly.

## DisplayManager

Responsibilities:
- Provide visible tiling frame per display.
- Map a window to the display containing the largest portion of its frame.

Contract:
- `visibleFrame(displayId: DisplayId) -> CGRect`
- `displayForWindow(frame: CGRect) -> DisplayId`

## SnapDetector

Responsibilities:
- Determine snap intent during drag based on pointer/window proximity.

Contract:
- `snapIntent(forWindowFrame: CGRect, inDisplayVisibleFrame: CGRect, threshold: CGFloat) -> SnapIntent?`

## GroupManager

Responsibilities:
- Track per-display ordered membership up to 4.
- Apply ordering rules based on snap intent.
- Enforce strict no-op for >4.

Contract:
- `currentGroup(displayId) -> LayoutGroup`
- `proposeJoin(displayId, windowId, intent) -> GroupUpdate` (may be no-op)
- `remove(displayId, windowId) -> Void`

