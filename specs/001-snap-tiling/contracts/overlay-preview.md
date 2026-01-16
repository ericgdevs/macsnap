# Contract: Overlay Preview

## Purpose

While the user drags a window near a snap zone, show a subtle overlay preview of the target rect.

## Behavior

- Only active while dragging.
- Must not steal focus.
- Must be per-display (preview on the display currently targeted).
- Must be disabled when the setting `overlayPreviewEnabled=false`.

## Implementation Notes (non-binding)

- Use a transparent, borderless window above normal content.
- Render a rounded rectangle highlight for the target rect.
- Updates should be throttled to remain smooth and avoid heavy AX queries.
