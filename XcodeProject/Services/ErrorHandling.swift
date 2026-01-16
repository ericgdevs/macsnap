import Foundation

/// Error boundary helpers - catch, log, and notify for errors
enum ErrorHandler {
    /// Execute a throwing operation with error handling
    /// - Parameters:
    ///   - operation: The operation to execute
    ///   - context: Description of what was being attempted
    ///   - notifyUser: Whether to show a notification on failure
    /// - Returns: Result or nil on error
    static func handle<T>(_ operation: () throws -> T, context: String, notifyUser: Bool = false) -> T? {
        do {
            return try operation()
        } catch {
            Log.error("\(context) failed", error: error)
            
            if notifyUser {
                NotificationService.shared.notify(
                    title: "Operation Failed",
                    message: context,
                    kind: .error
                )
            }
            
            return nil
        }
    }
    
    /// Execute an async throwing operation with error handling
    static func handleAsync<T>(_ operation: () async throws -> T, context: String, notifyUser: Bool = false) async -> T? {
        do {
            return try await operation()
        } catch {
            Log.error("\(context) failed", error: error)
            
            if notifyUser {
                NotificationService.shared.notify(
                    title: "Operation Failed",
                    message: context,
                    kind: .error
                )
            }
            
            return nil
        }
    }
    
    /// Safe execution wrapper that never throws - logs and optionally notifies instead
    static func safely(_ operation: () throws -> Void, context: String, notifyUser: Bool = false) {
        do {
            try operation()
        } catch {
            Log.error("\(context) failed", error: error)
            
            if notifyUser {
                NotificationService.shared.notify(
                    title: "Error",
                    message: context,
                    kind: .error
                )
            }
        }
    }
}
