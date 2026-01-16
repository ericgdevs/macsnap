import AppKit
import UserNotifications

/// Non-blocking notification/toast service
class NotificationService {
    static let shared = NotificationService()
    
    private init() {
        requestNotificationPermission()
    }
    
    private func requestNotificationPermission() {
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound]) { granted, error in
            if let error = error {
                Log.warning("Notification permission error: \(error.localizedDescription)")
            }
            Log.debug("Notification permission granted: \(granted)")
        }
    }
    
    /// Show a non-blocking notification
    func notify(title: String, message: String, kind: NotificationKind = .info) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = message
        content.sound = kind == .error ? .default : nil
        
        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                Log.error("Failed to show notification", error: error)
            }
        }
    }
    
    /// Show permission required notification
    func notifyPermissionRequired() {
        notify(
            title: "Accessibility Permission Required",
            message: "MacSnap needs Accessibility permission to manage windows. Open System Settings > Privacy & Security > Accessibility.",
            kind: .warning
        )
    }
    
    /// Show snap refused notification (when >4 windows)
    func notifySnapRefused() {
        let settings = Settings.shared
        guard settings.notifyOnRefusal else { return }
        
        notify(
            title: "Snap Refused",
            message: "Cannot add more than 4 windows to the same display group.",
            kind: .info
        )
    }
}

enum NotificationKind {
    case info
    case warning
    case error
}
