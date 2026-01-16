# Changelog

All notable changes to MacSnap will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- Drag-to-edge snapping (left, right, top)
- Blue preview overlay during drag
- Deterministic per-display layout groups (1-4 windows)
- Strict no-op enforcement at 5+ windows per display
- Settings UI with live updates:
  - Enable/disable drag snapping
  - Show/hide preview overlay
  - Adjust snap sensitivity (20-100 points)
  - Configure maximize behavior
  - Toggle notifications
- Menu bar application (⊞ icon)
- Accessibility permission checks
- User notifications for permission requests and snap refusals
- Performance instrumentation with os_signpost
- Comprehensive error handling and logging
- Unit tests for layout engine and group management
- Multi-display support with isolated groups

### Architecture
- Pure layout engine (deterministic, unit tested)
- Event-driven drag monitoring (NSEvent global monitors)
- Service-based app shell
- UserDefaults-backed settings
- Accessibility API for window control

### Known Limitations

#### App Compatibility
- **Window Resizing**: Some apps restrict programmatic window resizing (e.g., System Settings, Calculator). MacSnap will log warnings for these but won't crash.
- **Stubborn Windows**: Apps with unusual Accessibility implementations may require multiple resize attempts. MacSnap uses exponential backoff retries.
- **Minimized Windows**: Ignored by design (only visible windows are snappable)

#### Layout Constraints
- **5+ Windows**: Strict limit of 4 windows per display. Attempting to add a 5th window results in a safe no-op (no changes to existing windows).
- **Fixed Layouts**: Only supports 1/2/3/4 window layouts (full, 2-column, 3-column, 2x2 grid). No nested or custom layouts.
- **No Spaces Management**: Layout groups don't span Spaces

#### Multi-Display Behavior
- **Display Migration**: When a window moves to a different display (e.g., monitor unplugged), it's automatically removed from its old group on the next snap action
- **Per-Display Isolation**: Groups are completely isolated by display ID; no cross-display reflow

#### System Integration
- **Not Full-Screen**: Top-edge maximize fills visible screen area but doesn't enter macOS native full-screen mode
- **Permission Required**: Accessibility permission is mandatory; without it, all snap operations are refused (safe no-op)
- **Menu Bar Only**: No Dock icon (LSUIElement=true)

#### Performance
- **Drag Throttling**: Overlay updates are throttled to 50ms to avoid excessive AX queries
- **AX Latency**: Some operations may have slight delays due to Accessibility API roundtrips

### Roadmap

#### v0.1.0 (MVP)
- [x] Drag-to-snap with preview
- [x] Group management (1-4 windows)
- [x] Settings UI
- [ ] Xcode project file
- [ ] GitHub Actions CI
- [ ] Signed release build

#### Future Considerations
- Keyboard shortcuts for manual layout
- Undo last snap operation
- Custom edge zones
- Gaps between windows
- Homebrew distribution

### Breaking Changes
- None (unreleased)

### Security
- **Local-Only**: No network calls, no telemetry, no cloud sync
- **Privacy**: No keystroke recording; window titles not logged beyond operational need
- **Sandboxing**: Not currently sandboxed (requires Accessibility entitlement)

### Dependencies
- macOS 13.0+
- Swift 5.9+
- Xcode 15.0+

---

## [0.0.0] - Initial Spec

### Added
- Feature specification (specs/001-snap-tiling/)
- Technical plan and architecture
- Task breakdown
- Constitution document (.specify/memory/constitution.md)
- Development setup guide (SETUP.md)

