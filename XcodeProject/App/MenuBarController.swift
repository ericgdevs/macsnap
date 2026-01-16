import AppKit
import SwiftUI

class MenuBarController {
    private var statusItem: NSStatusItem?
    private var settingsWindow: NSWindow?
    
    // Services
    private let permissionManager = PermissionManager.shared
    private let windowManager = WindowManager.shared
    private let displayManager = DisplayManager.shared
    private let snapDetector = SnapDetector()
    private let groupManager = GroupManager.shared
    private let settings = Settings.shared
    
    // Drag monitoring
    private var dragMonitor: DragMonitor?
    private var overlayWindows: [DisplayId: OverlayPreviewWindow] = [:]
    
    // Throttling
    private var lastUpdateTime: Date = Date()
    private let updateThrottle: TimeInterval = 0.05 // 50ms
    
    init() {
        setupMenuBar()
        setupDragMonitoring()
        observeSettingsChanges()
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    private func observeSettingsChanges() {
        NotificationCenter.default.addObserver(
            forName: .settingsDidChange,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.handleSettingsChange()
        }
    }
    
    private func handleSettingsChange() {
        Log.debug("MenuBarController: Settings changed, restarting drag monitoring")
        
        // Restart drag monitoring to pick up new settings
        dragMonitor?.stopMonitoring()
        dragMonitor = nil
        setupDragMonitoring()
        
        // Hide all overlays (they may be disabled now)
        if !settings.overlayPreviewEnabled {
            hideAllOverlays()
        }
    }
    
    private func setupMenuBar() {
        // Create status bar item
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        
        if let button = statusItem?.button {
            // Set icon (for now, use text; replace with SF Symbol or custom image later)
            button.title = "⊞"
            button.toolTip = "MacSnap"
        }
        
        // Create menu
        let menu = NSMenu()
        
        let settingsItem = NSMenuItem(title: "Settings…", action: #selector(openSettings), keyEquivalent: ",")
        settingsItem.target = self
        menu.addItem(settingsItem)
        
        menu.addItem(NSMenuItem.separator())
        
        let quitItem = NSMenuItem(title: "Quit MacSnap", action: #selector(quit), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)
        
        statusItem?.menu = menu
    }
    
    private func setupDragMonitoring() {
        guard settings.dragSnappingEnabled else { return }
        
        dragMonitor = DragMonitor()
        
        dragMonitor?.onDragStart = { [weak self] window in
            self?.handleDragStart(window)
        }
        
        dragMonitor?.onDragUpdate = { [weak self] window, frame in
            self?.handleDragUpdate(window: window, frame: frame)
        }
        
        dragMonitor?.onDragEnd = { [weak self] window, frame in
            self?.handleDragEnd(window: window, frame: frame)
        }
        
        dragMonitor?.startMonitoring()
    }
    
    // MARK: - Drag Handlers
    
    private func handleDragStart(_ window: WindowRef) {
        Log.debug("Drag started for window \(window.windowId)")
    }
    
    private func handleDragUpdate(window: WindowRef, frame: CGRect) {
        // Throttle updates
        let now = Date()
        guard now.timeIntervalSince(lastUpdateTime) >= updateThrottle else { return }
        lastUpdateTime = now
        
        guard settings.overlayPreviewEnabled else { return }
        
        // Get display for window
        guard let displayId = displayManager.getDisplayForWindow(frame: frame),
              let visibleFrame = displayManager.getVisibleFrame(for: displayId) else {
            hideAllOverlays()
            return
        }
        
        // Get corresponding screen
        guard let screen = NSScreen.screens.first(where: { screen in
            if let screenId = displayManager.getDisplayForWindow(frame: screen.frame) {
                return screenId == displayId
            }
            return false
        }) else {
            return
        }
        
        // Detect snap zone
        if let intent = snapDetector.detectSnapZone(windowFrame: frame, displayFrame: screen.frame) {
            let previewFrame = snapDetector.computePreviewFrame(for: intent, visibleFrame: visibleFrame)
            showOverlay(for: displayId, screen: screen, targetRect: previewFrame)
        } else {
            hideOverlay(for: displayId)
        }
    }
    
    private func handleDragEnd(window: WindowRef, frame: CGRect) {
        hideAllOverlays()
        
        // Measure snap pipeline performance
        let perfContext = Log.beginInterval("SnapPipeline")
        defer { perfContext.end() }
        
        // Check if window still exists (may have been closed mid-drag)
        if !windowManager.windowExists(window) {
            Log.debug("Window \(window.windowId) disappeared mid-drag - safe no-op")
            return
        }
        
        // Check permission
        guard permissionManager.hasAccessibilityPermission else {
            Log.warning("Accessibility permission missing - refusing snap")
            NotificationService.shared.notifyPermissionRequired()
            return
        }
        
        guard settings.dragSnappingEnabled else { return }
        
        // Get display for window
        guard let displayId = displayManager.getDisplayForWindow(frame: frame),
              let visibleFrame = displayManager.getVisibleFrame(for: displayId) else {
            return
        }
        
        // Get screen for detection
        guard let screen = NSScreen.screens.first(where: { screen in
            if let screenId = displayManager.getDisplayForWindow(frame: screen.frame) {
                return screenId == displayId
            }
            return false
        }) else {
            return
        }
        
        // Detect snap intent
        guard let intent = snapDetector.detectSnapZone(windowFrame: frame, displayFrame: screen.frame) else {
            return
        }
        
        Log.info("Snap detected: \(intent) for window \(window.windowId)")
        
        // Handle maximize separately if it removes from group
        if intent == .topMaximize && settings.maximizeRemovesFromGroup {
            groupManager.handleMaximize(windowId: window.windowId, displayId: displayId)
            
            // Just maximize without reflow
            let targetFrame = visibleFrame
            _ = windowManager.setWindowFrame(window, frame: targetFrame)
            return
        }
        
        // Try to join group
        let joined = groupManager.proposeJoin(windowId: window.windowId, displayId: displayId, intent: intent)
        
        guard joined else {
            // Strict no-op: group is full
            return
        }
        
        // Get updated group
        guard let group = groupManager.getGroup(for: displayId) else { return }
        
        // Compute layout for entire group
        guard let layout = LayoutEngine.computeLayout(windowIds: group.windowIds, visibleFrame: visibleFrame) else {
            Log.error("Failed to compute layout for group")
            return
        }
        
        // Apply layout to all windows in group
        for (windowId, targetFrame) in layout {
            let windowRef = WindowRef(windowId: windowId, pid: window.pid) // TODO: track PIDs properly
            
            // Check if window still exists before resizing
            if !windowManager.windowExists(windowRef) {
                Log.debug("Window \(windowId) no longer exists - skipping resize")
                groupManager.remove(windowId: windowId, fromDisplay: displayId)
                continue
            }
            
            if !windowManager.setWindowFrame(windowRef, frame: targetFrame) {
                Log.warning("Failed to set frame for window \(windowId) - window may not support resizing")
            }
        }
        
        Log.info("Applied layout to \(group.count) windows")
    }
    
    // MARK: - Overlay Management
    
    private func showOverlay(for displayId: DisplayId, screen: NSScreen, targetRect: CGRect) {
        if overlayWindows[displayId] == nil {
            overlayWindows[displayId] = OverlayPreviewWindow(screen: screen)
        }
        
        overlayWindows[displayId]?.showPreview(for: targetRect)
    }
    
    private func hideOverlay(for displayId: DisplayId) {
        overlayWindows[displayId]?.hidePreview()
    }
    
    private func hideAllOverlays() {
        for overlay in overlayWindows.values {
            overlay.hidePreview()
        }
    }
    
    // MARK: - Settings
    
    @objc private func openSettings() {
        if settingsWindow == nil {
            let settingsView = SettingsView()
            let hostingController = NSHostingController(rootView: settingsView)
            
            let window = NSWindow(contentViewController: hostingController)
            window.title = "MacSnap Settings"
            window.styleMask = [.titled, .closable]
            window.setContentSize(NSSize(width: 400, height: 300))
            window.center()
            
            settingsWindow = window
        }
        
        settingsWindow?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
    
    @objc private func quit() {
        dragMonitor?.stopMonitoring()
        NSApplication.shared.terminate(nil)
    }
}
