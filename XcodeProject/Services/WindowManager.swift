import Foundation
import AppKit
import ApplicationServices

// Private API declaration for getting window ID from AXUIElement
@_silgen_name("_AXUIElementGetWindow")
func AXUIElementGetWindow(_ element: AXUIElement, _ windowID: UnsafeMutablePointer<CGWindowID>) -> AXError

/// Manages window enumeration and manipulation via Accessibility API
class WindowManager {
    static let shared = WindowManager()
    
    private init() {}
    
    // MARK: - Window Enumeration
    
    /// Get all visible, standard windows (excluding minimized)
    func enumerateWindows() -> [WindowRef] {
        guard let windowList = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] else {
            Log.warning("Failed to enumerate windows")
            return []
        }
        
        var windows: [WindowRef] = []
        
        for info in windowList {
            guard let windowId = info[kCGWindowNumber as String] as? CGWindowID,
                  let pid = info[kCGWindowOwnerPID as String] as? pid_t,
                  let layer = info[kCGWindowLayer as String] as? Int,
                  layer == 0 else { // Standard window layer
                continue
            }
            
            // Skip minimized windows
            if let isOnScreen = info[kCGWindowIsOnscreen as String] as? Bool, !isOnScreen {
                continue
            }
            
            windows.append(WindowRef(windowId: windowId, pid: pid))
        }
        
        return windows
    }
    
    /// Get the currently focused window
    func getFocusedWindow() -> WindowRef? {
        guard let app = NSWorkspace.shared.frontmostApplication else {
            Log.debug("WindowManager: No frontmost application")
            return nil
        }
        
        Log.debug("WindowManager: Frontmost app is \(app.localizedName ?? "unknown") (pid: \(app.processIdentifier))")
        
        let axApp = AXUIElementCreateApplication(app.processIdentifier)
        var focusedWindow: CFTypeRef?
        
        let result = AXUIElementCopyAttributeValue(axApp, kAXFocusedWindowAttribute as CFString, &focusedWindow)
        
        Log.debug("WindowManager: AXUIElementCopyAttributeValue result: \(result.rawValue)")
        
        guard result == .success, let window = focusedWindow else {
            Log.debug("WindowManager: Failed to get focused window (result: \(result.rawValue))")
            return nil
        }
        
        // Get window ID
        var windowId: CGWindowID = 0
        let windowIdResult = withUnsafeMutablePointer(to: &windowId) { windowIdPtr in
            AXUIElementGetWindow(window as! AXUIElement, windowIdPtr)
        }
        
        guard windowIdResult == .success else {
            return nil
        }
        
        return WindowRef(windowId: windowId, pid: app.processIdentifier)
    }
    
    // MARK: - Window Frame Operations
    
    /// Read window frame in screen coordinates
    func getWindowFrame(_ windowRef: WindowRef) -> CGRect? {
        let axWindow = getAXWindow(for: windowRef)
        guard let axWindow = axWindow else { return nil }
        
        var position: CFTypeRef?
        var size: CFTypeRef?
        
        let posResult = AXUIElementCopyAttributeValue(axWindow, kAXPositionAttribute as CFString, &position)
        let sizeResult = AXUIElementCopyAttributeValue(axWindow, kAXSizeAttribute as CFString, &size)
        
        guard posResult == .success, sizeResult == .success,
              let posValue = position, let sizeValue = size else {
            return nil
        }
        
        var point = CGPoint.zero
        var cgSize = CGSize.zero
        
        guard AXValueGetValue(posValue as! AXValue, .cgPoint, &point),
              AXValueGetValue(sizeValue as! AXValue, .cgSize, &cgSize) else {
            return nil
        }
        
        return CGRect(origin: point, size: cgSize)
    }
    
    /// Set window frame with retries for stubborn apps
    func setWindowFrame(_ windowRef: WindowRef, frame: CGRect, maxRetries: Int = 3) -> Bool {
        let axWindow = getAXWindow(for: windowRef)
        guard let axWindow = axWindow else {
            Log.warning("Cannot get AX window for \(windowRef.windowId)")
            return false
        }
        
        for attempt in 0..<maxRetries {
            if attemptSetFrame(axWindow, frame: frame) {
                // Verify the frame was set
                Thread.sleep(forTimeInterval: 0.05) // Brief delay for window to update
                
                if let currentFrame = getWindowFrame(windowRef),
                   abs(currentFrame.origin.x - frame.origin.x) < 5 &&
                   abs(currentFrame.origin.y - frame.origin.y) < 5 &&
                   abs(currentFrame.size.width - frame.size.width) < 5 &&
                   abs(currentFrame.size.height - frame.size.height) < 5 {
                    return true
                }
            }
            
            if attempt < maxRetries - 1 {
                Thread.sleep(forTimeInterval: 0.1 * Double(attempt + 1)) // Exponential backoff
            }
        }
        
        Log.warning("Failed to set window frame after \(maxRetries) attempts")
        return false
    }
    
    private func attemptSetFrame(_ axWindow: AXUIElement, frame: CGRect) -> Bool {
        var origin = frame.origin
        var size = frame.size
        let posValue = AXValueCreate(.cgPoint, &origin)!
        let sizeValue = AXValueCreate(.cgSize, &size)!
        
        let posResult = AXUIElementSetAttributeValue(axWindow, kAXPositionAttribute as CFString, posValue)
        let sizeResult = AXUIElementSetAttributeValue(axWindow, kAXSizeAttribute as CFString, sizeValue)
        
        return posResult == .success && sizeResult == .success
    }
    
    // MARK: - Helpers
    
    /// Check if a window still exists
    func windowExists(_ windowRef: WindowRef) -> Bool {
        return getAXWindow(for: windowRef) != nil
    }
    
    private func getAXWindow(for windowRef: WindowRef) -> AXUIElement? {
        let axApp = AXUIElementCreateApplication(windowRef.pid)
        var windows: CFTypeRef?
        
        let result = AXUIElementCopyAttributeValue(axApp, kAXWindowsAttribute as CFString, &windows)
        guard result == .success, let windowArray = windows as? [AXUIElement] else {
            return nil
        }
        
        // Find matching window by ID
        for axWindow in windowArray {
            var windowId: CGWindowID = 0
            let result = withUnsafeMutablePointer(to: &windowId) { windowIdPtr in
                AXUIElementGetWindow(axWindow, windowIdPtr)
            }
            if result == .success && windowId == windowRef.windowId {
                return axWindow
            }
        }
        
        return nil
    }
}
