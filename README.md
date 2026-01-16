# MacSnap

Fast, predictable macOS window snapping & tiling.

MacSnap is a native macOS menu bar app for Windows-style drag-to-edge snapping with deterministic, equal-sized tiling (up to 4 windows per display) and safe no-op behavior beyond that.

## Status

This repository is currently **spec-first**: the feature design docs are present, but the macOS app implementation (`MacSnap.xcodeproj`, sources, tests) has not landed yet.

- Spec: `specs/001-snap-tiling/spec.md`
- Plan: `specs/001-snap-tiling/plan.md`
- Tasks: `specs/001-snap-tiling/tasks.md`
- Quickstart: `specs/001-snap-tiling/quickstart.md`
- Constitution (non-negotiables): `.specify/memory/constitution.md`

## Features (Planned)

### Drag-to-snap

- Left edge → snap window into tiling layout (left intent)
- Right edge → snap window into tiling layout (right intent)
- Top edge → maximize to fill the usable screen area
	- Does **not** enter macOS full-screen (does not use the green full-screen button)

### Deterministic tiling (up to 4 windows)

MacSnap reflows windows into equal-sized slots using deterministic ordering rules.

| Windows in group | Layout |
|---:|---|
| 1 | Fills available space |
| 2 | 50/50 split (two equal columns) |
| 3 | Three equal columns |
| 4 | 2×2 equal grid |
| 5+ | **Strict no-op** (no window frames are changed) |

Notes:

- Layout groups are **per display**.
- Snapping/resizing happens **only** when the user initiates a snap action.

## Non-goals

- No nested layouts
- No Spaces management
- No automation around macOS full-screen entry/exit

## Requirements

- macOS 13+
- Accessibility permission (required to read/move/resize other apps’ windows)

## Install / Run (Development)

Not available yet — the Xcode project and app sources are not committed.

Once the implementation lands, expected dev flow is:

1. Open `MacSnap.xcodeproj` in Xcode
2. Build & Run the `MacSnap` scheme
3. Grant Accessibility permission (see below)

## Grant Accessibility Permission

Snapping requires Accessibility permission.

1. Open **System Settings** → **Privacy & Security** → **Accessibility**
2. Enable **MacSnap**
3. Relaunch the app if prompted

If permission is missing, MacSnap should refuse snapping safely (no window frames changed) and show a non-blocking notification.

## Usage (Once Implemented)

- Launch MacSnap (menu bar icon)
- Drag a standard app window toward:
	- left edge to snap left
	- right edge to snap right
	- top edge to “maximize” to visible area
- A translucent overlay preview shows the target region (if enabled)

## Settings (Planned)

- Enable/disable drag snapping
- Overlay preview on/off
- Edge snap sensitivity threshold
- “Maximize removes window from group” (default: on)
- Optional: notify on snap refusal (>4)

## Privacy

MacSnap is designed to be local-only:

- No network calls
- No telemetry/analytics
- No keystroke recording
- Avoid persisting/logging window titles beyond operational need

## Known Limitations (Expected)

- Some apps restrict moving/resizing; MacSnap should do best-effort placement and notify non-blockingly
- Minimized windows are ignored
- Does not manage layouts across Spaces

## Contributing

- Please follow the spec-first workflow in `specs/001-snap-tiling/`.
- The constitution in `.specify/memory/constitution.md` is the source of truth for non-negotiables (determinism, no-op >4, no background resizing, local-only).

## License

TBD (no license file committed yet).