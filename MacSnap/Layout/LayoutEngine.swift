import Foundation
import CoreGraphics

/// Pure layout engine: maps (display, group, ordering) → window frames
enum LayoutEngine {
    
    /// Compute layout frames for a group of windows
    /// - Parameters:
    ///   - windowIds: Ordered list of window IDs (stable ordering from GroupManager)
    ///   - visibleFrame: The display's visible tiling area
    /// - Returns: Dictionary mapping windowId to target CGRect, or nil if >4 windows (strict no-op)
    static func computeLayout(windowIds: [CGWindowID], visibleFrame: CGRect) -> [CGWindowID: CGRect]? {
        // Strict no-op for >4 windows
        guard windowIds.count <= 4 else {
            Log.debug("Layout engine: >4 windows, returning nil (strict no-op)")
            return nil
        }
        
        guard windowIds.count > 0 else {
            return [:]
        }
        
        var layout: [CGWindowID: CGRect] = [:]
        
        switch windowIds.count {
        case 1:
            // Single window fills entire visible frame
            layout[windowIds[0]] = visibleFrame
            
        case 2:
            // 50/50 split (two equal columns)
            let columns = LayoutMath.splitColumns(rect: visibleFrame, count: 2)
            let adjusted = LayoutMath.ensureTiling(rects: columns, within: visibleFrame, axis: .horizontal)
            
            for (index, windowId) in windowIds.enumerated() {
                layout[windowId] = adjusted[index]
            }
            
        case 3:
            // Three equal columns
            let columns = LayoutMath.splitColumns(rect: visibleFrame, count: 3)
            let adjusted = LayoutMath.ensureTiling(rects: columns, within: visibleFrame, axis: .horizontal)
            
            for (index, windowId) in windowIds.enumerated() {
                layout[windowId] = adjusted[index]
            }
            
        case 4:
            // 2x2 grid of equal rectangles
            let grid = LayoutMath.grid2x2(rect: visibleFrame)
            
            for (index, windowId) in windowIds.enumerated() {
                layout[windowId] = grid[index]
            }
            
        default:
            // Should never reach here due to guard
            return nil
        }
        
        return layout
    }
    
    /// Verify layout invariants (for testing)
    static func verifyLayout(_ layout: [CGWindowID: CGRect], visibleFrame: CGRect) -> Bool {
        guard layout.count > 0 && layout.count <= 4 else {
            return false
        }
        
        let rects = Array(layout.values)
        
        // Check all rects are within visible frame
        for rect in rects {
            if !visibleFrame.contains(rect) {
                Log.warning("Layout verification failed: rect \(rect) not within \(visibleFrame)")
                return false
            }
        }
        
        // Check no overlaps (for count > 1)
        if rects.count > 1 {
            for i in 0..<rects.count {
                for j in (i+1)..<rects.count {
                    if rects[i].intersects(rects[j]) {
                        Log.warning("Layout verification failed: overlap between \(rects[i]) and \(rects[j])")
                        return false
                    }
                }
            }
        }
        
        return true
    }
}
