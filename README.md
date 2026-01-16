# MacSnap

Fast, predictable macOS window snapping & tiling.

MacSnap is a native macOS menu bar app for Windows-style drag-to-edge snapping with deterministic, equal-sized tiling (up to 4 windows per display) and safe no-op behavior beyond that.

## Status

⚠️ **Implementation In Progress** - Core features implemented, Xcode project setup required to build and run.

- ✅ Spec: [specs/001-snap-tiling/spec.md](specs/001-snap-tiling/spec.md)
- ✅ Plan: [specs/001-snap-tiling/plan.md](specs/001-snap-tiling/plan.md)
- 🚧 Implementation: 48 of 55 tasks complete (87%)
- ✅ Core drag-to-snap functionality (US1)
- ✅ Group management with strict no-op (US2)
- ✅ Settings UI (US3)
- ⏳ Documentation and CI (in progress)

## Quick Start

### Prerequisites

- macOS 13.0 or later
- Xcode 15.0 or later
- Accessibility permissions (required for window control)

### Installation

1. Clone the repository:

- Spec: `specs/001-snap-tiling/spec.md`
- Plan: `specs/001-snap-tiling/plan.md`
- Tasks: `specs/001-snap-tiling/tasks.md`
- Quickstart: `specs/001-snap-tiling/quickstart.md`
- Constitution (non-negotiables): `.specify/memory/constitution.md`

### Installation

1. Clone the repository:
   ```bash
   git clone https://github.com/ericgdevs/macsnap.git
   cd macsnap
   ```

2. Create Xcode project (see [SETUP.md](SETUP.md) for detailed instructions):
   - Open Xcode
   - File → New → Project → macOS → App
   - Add all Swift files from `MacSnap/` directory
   - Add unit test files from `MacSnapTests/` directory
   - Configure `Info.plist` with required permissions

3. Build and run:
   ```bash
   # Open in Xcode
   open MacSnap.xcodeproj
   
   # Or use Swift Package Manager
   swift build
   ```

4. Grant Accessibility permission:
   - System Settings → Privacy & Security → Accessibility
   - Enable MacSnap

### Usage

1. Launch MacSnap (appears in menu bar as ⊞)
2. Drag any window toward a screen edge:
   - **Left edge**: Snap to left tiling layout
   - **Right edge**: Snap to right tiling layout  
   - **Top edge**: Maximize to visible screen area
3. A blue preview overlay shows where the window will snap
4. Release to commit the snap

### Settings

Click the ⊞ menu bar icon → Settings to configure:

- **Drag Snapping**: Enable/disable snap functionality
- **Preview Overlay**: Show/hide blue preview during drag
- **Snap Sensitivity**: Adjust proximity threshold (20-100 points)
- **Maximize Behavior**: Remove window from group when maximized
- **Notifications**: Show alerts when snaps are refused

## Features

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

## Troubleshooting

### App doesn't snap windows

1. **Check Accessibility permission**:
   - System Settings → Privacy & Security → Accessibility
   - Ensure MacSnap is checked

2. **Verify drag snapping is enabled**:
   - Click ⊞ menu bar icon → Settings
   - Ensure "Enable drag snapping" is checked

3. **Check snap sensitivity**:
   - Settings → Snap Sensitivity slider
   - Try increasing to 80-100 if snaps aren't detecting

### Window won't resize

Some apps restrict programmatic resizing. MacSnap will log warnings for these windows but won't crash.

### Preview overlay not showing

- Settings → "Show overlay preview during drag" must be enabled
- Overlay only appears when dragging near edges (within sensitivity threshold)

### Group is full (5+ windows)

MacSnap enforces a strict limit of 4 windows per display. When attempting to add a 5th window, the snap is refused with no changes to existing windows. This is intentional to maintain deterministic layouts.

### Checking logs

View MacSnap logs in Console.app:
```bash
log stream --predicate 'subsystem == "com.macsnap.app"' --level debug
```

## Architecture

MacSnap follows a service-based architecture:

- **Pure Layout Engine**: Deterministic frame computation (unit tested)
- **Event-Driven Monitoring**: No polling, uses NSEvent global monitors
- **Per-Display Groups**: Layout groups isolated by display
- **Accessibility API**: Window control via AXUIElement
- **Settings**: UserDefaults-backed preferences with live updates

See [specs/001-snap-tiling/plan.md](specs/001-snap-tiling/plan.md) for detailed architecture.

## Development

### Project Structure

```
MacSnap/
├── App/
│   ├── MacSnapApp.swift          # App entry point
│   └── MenuBarController.swift   # Menu bar + snap pipeline
├── Domain/
│   ├── Models.swift               # Core domain models
│   └── Settings.swift             # User preferences
├── Layout/
│   ├── LayoutEngine.swift         # Pure layout computation
│   └── LayoutMath.swift           # Math helpers
├── Services/
│   ├── DragMonitor.swift          # Event-driven drag detection
│   ├── SnapDetector.swift         # Snap zone detection
│   ├── GroupManager.swift         # Per-display group management
│   ├── WindowManager.swift        # Window enumeration/manipulation
│   ├── DisplayManager.swift       # Display information
│   ├── PermissionManager.swift    # Accessibility permissions
│   ├── NotificationService.swift  # User notifications
│   ├── ErrorHandling.swift        # Safe execution wrappers
│   └── Logging.swift              # Structured logging + signposts
└── UI/
    ├── OverlayPreviewWindow.swift # Snap preview overlay
    └── SettingsView.swift         # Settings UI

MacSnapTests/
├── Layout/
│   ├── LayoutEngineTests.swift    # Layout computation tests
│   └── LayoutMathTests.swift      # Math helper tests
└── Grouping/
    └── GroupManagerTests.swift    # Group management tests
```

### Running Tests

```bash
# In Xcode
⌘U

# Or via command line
swift test
```

### Constitution

MacSnap adheres to strict design principles defined in [`.specify/memory/constitution.md`](.specify/memory/constitution.md):

- **Deterministic layouts**: Same inputs always produce same outputs
- **Strict no-op at 5+**: No changes when group is full
- **User-initiated only**: No automatic resize/move
- **Local-only**: No network, no cloud sync
- **Zero crashes**: Error boundaries everywhere

## Contributing

See [specs/001-snap-tiling/](specs/001-snap-tiling/) for feature specs and implementation plan.

## License

MIT License - see LICENSE file for details.

## Acknowledgments

Inspired by Windows Snap and Rectangle.app, designed for macOS with strict determinism and safety guarantees.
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