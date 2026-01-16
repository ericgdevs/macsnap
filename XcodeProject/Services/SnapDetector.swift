import Foundation
import CoreGraphics

/// Detects snap zones based on window frame proximity to screen edges
class SnapDetector {
    private let settings = Settings.shared
    
    /// Detect snap intent based on window frame position relative to display edges
    /// - Parameters:
    ///   - windowFrame: Current window frame in screen coordinates
    ///   - displayFrame: The display's full frame
    /// - Returns: SnapIntent if within snap zone, nil otherwise
    func detectSnapZone(windowFrame: CGRect, displayFrame: CGRect) -> SnapIntent? {
        let sensitivity = settings.snapSensitivity
        
        // Check left edge
        if windowFrame.origin.x - displayFrame.origin.x <= sensitivity {
            return .left
        }
        
        // Check right edge
        let windowRight = windowFrame.origin.x + windowFrame.width
        let displayRight = displayFrame.origin.x + displayFrame.width
        if displayRight - windowRight <= sensitivity {
            return .right
        }
        
        // Check top edge (maximize)
        if windowFrame.origin.y - displayFrame.origin.y <= sensitivity {
            return .topMaximize
        }
        
        return nil
    }
    
    /// Compute target preview frame for a given snap intent
    /// - Parameters:
    ///   - intent: The detected snap intent
    ///   - visibleFrame: The display's visible tiling area
    /// - Returns: Target frame to preview
    func computePreviewFrame(for intent: SnapIntent, visibleFrame: CGRect) -> CGRect {
        switch intent {
        case .left:
            // Left snap → left half of visible frame
            return CGRect(
                x: visibleFrame.origin.x,
                y: visibleFrame.origin.y,
                width: visibleFrame.width / 2,
                height: visibleFrame.height
            )
            
        case .right:
            // Right snap → right half of visible frame
            let halfWidth = visibleFrame.width / 2
            return CGRect(
                x: visibleFrame.origin.x + halfWidth,
                y: visibleFrame.origin.y,
                width: halfWidth,
                height: visibleFrame.height
            )
            
        case .topMaximize:
            // Maximize → full visible frame
            return visibleFrame
        }
    }
}
