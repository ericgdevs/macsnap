import SwiftUI

struct SettingsView: View {
    @State private var dragSnappingEnabled: Bool
    @State private var overlayPreviewEnabled: Bool
    @State private var snapSensitivity: Double
    @State private var maximizeRemovesFromGroup: Bool
    @State private var notifyOnRefusal: Bool
    
    private let settings = Settings.shared
    
    init() {
        _dragSnappingEnabled = State(initialValue: Settings.shared.dragSnappingEnabled)
        _overlayPreviewEnabled = State(initialValue: Settings.shared.overlayPreviewEnabled)
        _snapSensitivity = State(initialValue: Settings.shared.snapSensitivity)
        _maximizeRemovesFromGroup = State(initialValue: Settings.shared.maximizeRemovesFromGroup)
        _notifyOnRefusal = State(initialValue: Settings.shared.notifyOnRefusal)
    }
    
    var body: some View {
        Form {
            Section(header: Text("Snapping").font(.headline)) {
                Toggle("Enable drag snapping", isOn: $dragSnappingEnabled)
                    .onChange(of: dragSnappingEnabled) { _, newValue in
                        settings.dragSnappingEnabled = newValue
                    }
                
                Toggle("Show overlay preview", isOn: $overlayPreviewEnabled)
                    .onChange(of: overlayPreviewEnabled) { _, newValue in
                        settings.overlayPreviewEnabled = newValue
                    }
            }
            
            Section(header: Text("Sensitivity").font(.headline)) {
                VStack(alignment: .leading) {
                    Text("Edge snap sensitivity: \(Int(snapSensitivity)) points")
                        .font(.subheadline)
                    
                    Slider(value: $snapSensitivity, in: 20...100, step: 10)
                        .onChange(of: snapSensitivity) { _, newValue in
                            settings.snapSensitivity = newValue
                        }
                }
            }
            
            Section(header: Text("Behavior").font(.headline)) {
                Toggle("Maximize removes window from group", isOn: $maximizeRemovesFromGroup)
                    .onChange(of: maximizeRemovesFromGroup) { _, newValue in
                        settings.maximizeRemovesFromGroup = newValue
                    }
                
                Toggle("Notify when snap is refused (>4 windows)", isOn: $notifyOnRefusal)
                    .onChange(of: notifyOnRefusal) { _, newValue in
                        settings.notifyOnRefusal = newValue
                    }
            }
            
            Section(header: Text("About").font(.headline)) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("MacSnap v0.1.0")
                        .font(.subheadline)
                    
                    Text("Fast, predictable macOS window snapping & tiling")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text("Per-display groups: up to 4 windows")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .formStyle(.grouped)
        .frame(width: 450, height: 500)
        .padding()
    }
}

#Preview {
    SettingsView()
}

