import Foundation

/// User preferences backed by UserDefaults
class Settings {
    static let shared = Settings()
    
    private let defaults = UserDefaults.standard
    
    // MARK: - Keys
    private enum Keys {
        static let dragSnappingEnabled = "dragSnappingEnabled"
        static let overlayPreviewEnabled = "overlayPreviewEnabled"
        static let snapSensitivity = "snapSensitivity"
        static let maximizeRemovesFromGroup = "maximizeRemovesFromGroup"
        static let notifyOnRefusal = "notifyOnRefusal"
    }
    
    // MARK: - Properties
    
    var dragSnappingEnabled: Bool {
        get { defaults.object(forKey: Keys.dragSnappingEnabled) as? Bool ?? true }
        set { defaults.set(newValue, forKey: Keys.dragSnappingEnabled) }
    }
    
    var overlayPreviewEnabled: Bool {
        get { defaults.object(forKey: Keys.overlayPreviewEnabled) as? Bool ?? true }
        set { defaults.set(newValue, forKey: Keys.overlayPreviewEnabled) }
    }
    
    /// Snap sensitivity in points (distance from edge to trigger snap zone)
    var snapSensitivity: Double {
        get { defaults.object(forKey: Keys.snapSensitivity) as? Double ?? 50.0 }
        set { defaults.set(newValue, forKey: Keys.snapSensitivity) }
    }
    
    var maximizeRemovesFromGroup: Bool {
        get { defaults.object(forKey: Keys.maximizeRemovesFromGroup) as? Bool ?? true }
        set { defaults.set(newValue, forKey: Keys.maximizeRemovesFromGroup) }
    }
    
    var notifyOnRefusal: Bool {
        get { defaults.object(forKey: Keys.notifyOnRefusal) as? Bool ?? true }
        set { defaults.set(newValue, forKey: Keys.notifyOnRefusal) }
    }
    
    private init() {
        // Register defaults
        defaults.register(defaults: [
            Keys.dragSnappingEnabled: true,
            Keys.overlayPreviewEnabled: true,
            Keys.snapSensitivity: 50.0,
            Keys.maximizeRemovesFromGroup: true,
            Keys.notifyOnRefusal: true
        ])
    }
}
