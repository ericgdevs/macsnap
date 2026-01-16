import AppKit
import SwiftUI

/// Transparent overlay window that shows snap preview without stealing focus
class OverlayPreviewWindow: NSWindow {
    private var overlayView: OverlayView?
    
    convenience init(screen: NSScreen) {
        self.init(
            contentRect: screen.frame,
            styleMask: .borderless,
            backing: .buffered,
            defer: false,
            screen: screen
        )
        
        setupWindow()
    }
    
    private func setupWindow() {
        // Transparent, non-interactive overlay
        isOpaque = false
        backgroundColor = .clear
        level = .floating
        collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
        ignoresMouseEvents = true
        
        // Create overlay view
        overlayView = OverlayView()
        if let overlayView = overlayView {
            contentView = NSHostingView(rootView: overlayView)
        }
    }
    
    /// Show preview for target rect
    func showPreview(for targetRect: CGRect) {
        overlayView?.targetRect = targetRect
        overlayView?.isVisible = true
        orderFrontRegardless()
    }
    
    /// Hide preview
    func hidePreview() {
        overlayView?.isVisible = false
        orderOut(nil)
    }
}

/// SwiftUI view for rendering the overlay
struct OverlayView: View {
    @State var targetRect: CGRect = .zero
    @State var isVisible: Bool = false
    
    var body: some View {
        ZStack {
            if isVisible {
                GeometryReader { geometry in
                    Rectangle()
                        .fill(Color.blue.opacity(0.2))
                        .border(Color.blue.opacity(0.6), width: 3)
                        .frame(
                            width: targetRect.width,
                            height: targetRect.height
                        )
                        .position(
                            x: targetRect.origin.x + targetRect.width / 2,
                            y: geometry.size.height - (targetRect.origin.y + targetRect.height / 2)
                        )
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .allowsHitTesting(false)
    }
}
