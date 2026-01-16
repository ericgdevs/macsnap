import Foundation
import AppKit
import CoreGraphics

/// Monitors window dragging lifecycle using event taps
class DragMonitor {
    private var eventMonitor: Any?
    private var isDragging = false
    private var draggedWindow: WindowRef?
    private let windowManager = WindowManager.shared
    private let displayManager = DisplayManager.shared
    
    var onDragStart: ((WindowRef) -> Void)?
    var onDragUpdate: ((WindowRef, CGRect) -> Void)?
    var onDragEnd: ((WindowRef, CGRect) -> Void)?
    
    /// Start monitoring drag events
    func startMonitoring() {
        guard eventMonitor == nil else { return }
        
        // Monitor mouse events for drag detection
        eventMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDragged, .leftMouseUp]) { [weak self] event in
            self?.handleEvent(event)
        }
        
        // Also monitor local events
        NSEvent.addLocalMonitorForEvents(matching: [.leftMouseDragged, .leftMouseUp]) { [weak self] event in
            self?.handleEvent(event)
            return event
        }
        
        Log.info("DragMonitor: Started monitoring")
    }
    
    /// Stop monitoring drag events
    func stopMonitoring() {
        if let monitor = eventMonitor {
            NSEvent.removeMonitor(monitor)
            eventMonitor = nil
        }
        Log.info("DragMonitor: Stopped monitoring")
    }
    
    private func handleEvent(_ event: NSEvent) {
        switch event.type {
        case .leftMouseDragged:
            handleDrag(event)
            
        case .leftMouseUp:
            handleDragEnd(event)
            
        default:
            break
        }
    }
    
    private func handleDrag(_ event: NSEvent) {
        // Get focused window if not already dragging
        if !isDragging {
            guard let focusedWindow = windowManager.getFocusedWindow() else { return }
            
            isDragging = true
            draggedWindow = focusedWindow
            
            Log.debug("DragMonitor: Drag started for window \(focusedWindow.windowId)")
            onDragStart?(focusedWindow)
        }
        
        // Update drag position
        if let window = draggedWindow,
           let frame = windowManager.getWindowFrame(window) {
            onDragUpdate?(window, frame)
        }
    }
    
    private func handleDragEnd(_ event: NSEvent) {
        guard isDragging, let window = draggedWindow else { return }
        
        if let frame = windowManager.getWindowFrame(window) {
            Log.debug("DragMonitor: Drag ended for window \(window.windowId)")
            onDragEnd?(window, frame)
        }
        
        isDragging = false
        draggedWindow = nil
    }
}
