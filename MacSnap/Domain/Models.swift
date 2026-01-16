import Foundation
import CoreGraphics

// MARK: - SnapIntent

/// The user's snap intent
enum SnapIntent: Equatable, Hashable {
    case left
    case right
    case topMaximize
}

// MARK: - DisplayId

/// Stable display identifier
typealias DisplayId = CGDirectDisplayID

// MARK: - WindowRef

/// Reference to a window we can manipulate
struct WindowRef: Equatable, Hashable {
    let windowId: CGWindowID
    let pid: pid_t
    
    init(windowId: CGWindowID, pid: pid_t) {
        self.windowId = windowId
        self.pid = pid
    }
}

// MARK: - LayoutGroup

/// Per-display group of windows governed by the tiler (max 4)
struct LayoutGroup: Equatable {
    let displayId: DisplayId
    private(set) var windowIds: [CGWindowID]
    var lastIntent: SnapIntent?
    
    init(displayId: DisplayId, windowIds: [CGWindowID] = [], lastIntent: SnapIntent? = nil) {
        self.displayId = displayId
        self.windowIds = windowIds
        self.lastIntent = lastIntent
    }
    
    var count: Int {
        windowIds.count
    }
    
    var isFull: Bool {
        windowIds.count >= 4
    }
    
    mutating func add(_ windowId: CGWindowID, intent: SnapIntent) -> Bool {
        // Strict no-op if already at capacity
        guard !isFull else { return false }
        
        // Remove if already present (to update position)
        windowIds.removeAll { $0 == windowId }
        
        // Insert based on intent
        switch intent {
        case .left:
            // Left intent → leftmost position
            windowIds.insert(windowId, at: 0)
        case .right:
            // Right intent → rightmost position
            windowIds.append(windowId)
        case .topMaximize:
            // Maximize → append (or remove if setting says so)
            windowIds.append(windowId)
        }
        
        lastIntent = intent
        return true
    }
    
    mutating func remove(_ windowId: CGWindowID) {
        windowIds.removeAll { $0 == windowId }
    }
    
    func contains(_ windowId: CGWindowID) -> Bool {
        windowIds.contains(windowId)
    }
}

// MARK: - LayoutSlot

/// A deterministic target rectangle for a window
struct LayoutSlot: Equatable {
    let index: Int
    let rect: CGRect
}
