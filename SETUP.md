# MacSnap Development Setup

## Current Status

Source code is implemented for Phase 1 (Setup) and Phase 2 (Foundational). The Xcode project file needs to be created manually.

## Prerequisites

- macOS 13+
- Xcode 15+ (with Swift 5.9+)
- Command Line Tools: `xcode-select --install`

## Creating the Xcode Project

Since Xcode project files are complex binary plists, you'll need to create the project using Xcode:

### Option 1: Create from Xcode GUI

1. Open Xcode
2. File → New → Project
3. Select **macOS** → **App**
4. Product Name: `MacSnap`
5. Organization Identifier: `com.macsnap` (or your own)
6. Interface: **SwiftUI**
7. Language: **Swift**
8. Save in the MacSnap repo root (so `MacSnap.xcodeproj` is at the same level as the `MacSnap/` folder)

### Option 2: Use Swift Package Manager (Simpler)

A `Package.swift` file is included. You can build using:

```bash
swift build
```

However, for a macOS menu bar app with proper entitlements and Info.plist, the Xcode GUI approach is recommended.

### Add Existing Files to Project

Once the Xcode project is created:

1. In Xcode project navigator, delete the auto-generated `MacSnapApp.swift` and `ContentView.swift`
2. Right-click the `MacSnap` target → Add Files to "MacSnap"
3. Add all Swift files from these directories:
   - `MacSnap/App/`
   - `MacSnap/UI/`
   - `MacSnap/Services/`
   - `MacSnap/Domain/`
   - `MacSnap/Layout/`
4. For test targets, add files from:
   - `MacSnapTests/Layout/`
   - `MacSnapIntegrationTests/` (if including integration tests)

### Configure Target Settings

1. **General** tab:
   - Deployment Target: macOS 13.0
   - Bundle Identifier: `com.macsnap.MacSnap` (or match your organization)
/Users/eric/Library/Developer/Xcode/DerivedData/XcodeProject-bnuosofynhswqccnieogryviuada/Index.noindex/Build/Products/Debug/
2. **Signing & Capabilities**:
   - Enable App Sandbox: **No** (required for Accessibility API)
   - Or add entitlement: `com.apple.security.automation.apple-events`

3. **Info** tab:
   - Replace auto-generated Info.plist with `MacSnap/Info.plist`
   - Or merge the keys (especially `LSUIElement=true` and `NSAppleEventsUsageDescription`)

4. **Build Settings**:
   - Swift Language Version: Swift 5

## Build & Run

1. Select the `MacSnap` scheme
2. Product → Run (or ⌘R)
3. The app will launch as a menu bar item (no dock icon)

## Grant Accessibility Permission

1. Open **System Settings** → **Privacy & Security** → **Accessibility**
2. Click the lock to make changes
3. Enable **MacSnap**
4. Relaunch the app if prompted

## Next Steps

- Implement Phase 3 (US1): Drag-to-snap with preview
- Implement Phase 4 (US2): Deterministic reflow (2-4 windows)
- Implement Phase 5 (US3): Multi-display + settings UI
- Polish: Performance, docs, CI

## Testing

Run unit tests:
```bash
# From Xcode
Product → Test (or ⌘U)

# Or from command line (if using Swift Package Manager)
swift test
```

Key tests:
- `LayoutMathTests`: Splitting logic, pixel rounding, determinism
- `LayoutEngineTests`: Layout computation, strict no-op at 5+ windows, no-overlap

## Troubleshooting

- **"MacSnap would like to control this computer using accessibility features"**: Expected - grant permission
- **Cannot build**: Ensure Xcode is set to use the correct Swift toolchain (`xcodebuild -version`)
- **Menu bar icon not appearing**: Check that `LSUIElement=true` is in Info.plist
