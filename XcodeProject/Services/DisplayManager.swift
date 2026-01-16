import Foundation
import AppKit
import CoreGraphics

/// Manages display information and window-to-display mapping
class DisplayManager {
    static let shared = DisplayManager()
    
    private init() {}
    
    // MARK: - Display Mapping
    
    /// Choose display by largest window intersection
    func getDisplayForWindow(frame: CGRect) -> DisplayId? {
        var bestDisplay: DisplayId?
        var largestIntersection: CGFloat = 0
        
        for screen in NSScreen.screens {
            let screenFrame = screen.frame
            let intersection = frame.intersection(screenFrame)
            let area = intersection.width * intersection.height
            
            if area > largestIntersection {
                largestIntersection = area
                bestDisplay = getDisplayId(for: screen)
            }
        }
        
        return bestDisplay
    }
    
    /// Get visible frame (usable tiling area) for display
    func getVisibleFrame(for displayId: DisplayId) -> CGRect? {
        guard let screen = getScreen(for: displayId) else {
            return nil
        }
        
        return screen.visibleFrame
    }
    
    /// Get all active displays
    func getActiveDisplays() -> [DisplayId] {
        return NSScreen.screens.compactMap { getDisplayId(for: $0) }
    }
    
    // MARK: - Coordinate Conversion
    
    /// Convert from Accessibility coordinates (origin top-left) to screen coordinates (origin bottom-left)
    func axToScreen(point: CGPoint) -> CGPoint {
        // AX uses top-left origin, screen uses bottom-left
        // Get main screen height to flip Y coordinate
        guard let mainScreen = NSScreen.main else {
            return point
        }
        
        let flippedY = mainScreen.frame.height - point.y
        return CGPoint(x: point.x, y: flippedY)
    }
    
    /// Convert from screen coordinates to Accessibility coordinates
    func screenToAx(point: CGPoint) -> CGPoint {
        guard let mainScreen = NSScreen.main else {
            return point
        }
        
        let flippedY = mainScreen.frame.height - point.y
        return CGPoint(x: point.x, y: flippedY)
    }
    
    /// Convert rect from Accessibility to screen coordinates
    func axToScreen(rect: CGRect) -> CGRect {
        let origin = axToScreen(point: rect.origin)
        // Note: size doesn't need conversion, just origin
        // But Y needs adjustment because flip changes meaning
        let adjustedOrigin = CGPoint(x: origin.x, y: origin.y - rect.height)
        return CGRect(origin: adjustedOrigin, size: rect.size)
    }
    
    /// Convert rect from screen to Accessibility coordinates
    func screenToAx(rect: CGRect) -> CGRect {
        let adjustedOrigin = CGPoint(x: rect.origin.x, y: rect.origin.y + rect.height)
        let origin = screenToAx(point: adjustedOrigin)
        return CGRect(origin: origin, size: rect.size)
    }
    
    // MARK: - Helpers
    
    private func getDisplayId(for screen: NSScreen) -> DisplayId? {
        guard let screenNumber = screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber else {
            return nil
        }
        return CGDirectDisplayID(screenNumber.uint32Value)
    }
    
    private func getScreen(for displayId: DisplayId) -> NSScreen? {
        return NSScreen.screens.first { screen in
            guard let screenId = getDisplayId(for: screen) else { return false }
            return screenId == displayId
        }
    }
}
