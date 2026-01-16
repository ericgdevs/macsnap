import SwiftUI

struct SettingsView: View {
    var body: some View {
        VStack {
            Text("MacSnap Settings")
                .font(.title)
                .padding()
            
            Text("Settings UI will be implemented in Phase 5 (US3)")
                .foregroundColor(.secondary)
                .padding()
            
            Spacer()
        }
        .frame(width: 400, height: 300)
    }
}
