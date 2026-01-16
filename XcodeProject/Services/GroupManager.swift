import Foundation
import CoreGraphics

/// Manages per-display layout groups (max 4 windows each)
class GroupManager {
    static let shared = GroupManager()
    
    private var groups: [DisplayId: LayoutGroup] = [:]
    private let settings = Settings.shared
    
    private init() {}
    
    /// Propose adding a window to a display's group
    /// - Parameters:
    ///   - windowId: The window to add
    ///   - displayId: The target display
    ///   - intent: The snap intent (affects ordering)
    /// - Returns: true if added, false if group is full (strict no-op)
    func proposeJoin(windowId: CGWindowID, displayId: DisplayId, intent: SnapIntent) -> Bool {
        // Get or create group for this display
        var group = groups[displayId] ?? LayoutGroup(displayId: displayId)
        
        // Try to add window
        let added = group.add(windowId, intent: intent)
        
        if added {
            groups[displayId] = group
            Log.info("GroupManager: Added window \(windowId) to display \(displayId) group (count: \(group.count))")
            return true
        } else {
            Log.warning("GroupManager: Cannot add window \(windowId) to display \(displayId) - group is full (strict no-op)")
            
            // Notify user if enabled
            if settings.notifyOnRefusal {
                NotificationService.shared.notifySnapRefused()
            }
            
            return false
        }
    }
    
    /// Remove a window from its group
    func remove(windowId: CGWindowID, fromDisplay displayId: DisplayId) {
        guard var group = groups[displayId] else { return }
        
        group.remove(windowId)
        
        if group.count == 0 {
            groups.removeValue(forKey: displayId)
        } else {
            groups[displayId] = group
        }
        
        Log.debug("GroupManager: Removed window \(windowId) from display \(displayId)")
    }
    
    /// Get current group for a display
    func getGroup(for displayId: DisplayId) -> LayoutGroup? {
        return groups[displayId]
    }
    
    /// Handle maximize: optionally remove from group
    func handleMaximize(windowId: CGWindowID, displayId: DisplayId) {
        if settings.maximizeRemovesFromGroup {
            remove(windowId: windowId, fromDisplay: displayId)
            Log.debug("GroupManager: Removed window \(windowId) from group after maximize")
        }
    }
    
    /// Remove window from old display when it moves to a new display
    func handleDisplayChange(windowId: CGWindowID, oldDisplayId: DisplayId, newDisplayId: DisplayId) {
        remove(windowId: windowId, fromDisplay: oldDisplayId)
        Log.debug("GroupManager: Removed window \(windowId) from old display \(oldDisplayId)")
    }
}
