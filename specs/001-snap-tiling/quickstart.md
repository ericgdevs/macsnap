# Quickstart: Ultimate macOS Tiling / Snap Tool

**Feature**: [spec.md](spec.md)  
**Plan**: [plan.md](plan.md)  
**Date**: 2026-01-15

## Prerequisites

- macOS 13+
- Xcode (Swift toolchain)

## Build & Run (Development)

1. Open the Xcode project.
2. Build and run the app.
3. The app appears as a menu bar icon.

## Grant Accessibility Permission

Snapping requires Accessibility permission.

1. Open **System Settings** → **Privacy & Security** → **Accessibility**.
2. Enable the app.
3. Return to the app and retry snapping.

## Using Snapping

- Drag a window to the **left edge** → snap left.
- Drag a window to the **right edge** → snap right.
- Drag a window to the **top edge** → maximize (fills visible area; not macOS full-screen).

## Multi-Window Rules

- 2 windows: 50/50 columns.
- 3 windows: 3 equal columns.
- 4 windows: 2x2 grid.
- Attempting to add a 5th window to the display group: strict no-op.

## Troubleshooting

- If snapping does nothing, check Accessibility permission.
- Some apps cannot be resized/moved; MacSnap will skip them and show a non-blocking notification.

