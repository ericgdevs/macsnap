import os.log

/// Centralized logging utility using os_log
enum Log {
    private static let subsystem = "com.macsnap.app"
    private static let logger = Logger(subsystem: subsystem, category: "general")
    
    /// Runtime debug toggle (could be backed by UserDefaults)
    static var isDebugEnabled: Bool {
        #if DEBUG
        return true
        #else
        return UserDefaults.standard.bool(forKey: "enableVerboseLogging")
        #endif
    }
    
    /// Log info-level message
    static func info(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
        logger.info("\(message, privacy: .public)")
    }
    
    /// Log debug message (only if debug is enabled)
    static func debug(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
        guard isDebugEnabled else { return }
        logger.debug("\(message, privacy: .public)")
    }
    
    /// Log warning
    static func warning(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
        logger.warning("\(message, privacy: .public)")
    }
    
    /// Log error
    static func error(_ message: String, error: Error? = nil, file: String = #file, function: String = #function, line: Int = #line) {
        if let error = error {
            logger.error("\(message, privacy: .public): \(String(describing: error), privacy: .public)")
        } else {
            logger.error("\(message, privacy: .public)")
        }
    }
    
    /// Log critical failure
    static func critical(_ message: String, error: Error? = nil, file: String = #file, function: String = #function, line: Int = #line) {
        if let error = error {
            logger.critical("\(message, privacy: .public): \(String(describing: error), privacy: .public)")
        } else {
            logger.critical("\(message, privacy: .public)")
        }
    }
}
