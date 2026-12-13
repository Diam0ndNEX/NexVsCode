import SwiftUI

/// Shown when the page failed to load (laptop unreachable, tunnel down, ...).
struct ErrorOverlay: View {
    let serverName: String
    let onRetry: () -> Void
    let onBack: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "wifi.exclamationmark")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text("Can't reach \(serverName). Is the laptop awake and online, and is the VS Code tunnel running?")
                .multilineTextAlignment(.center)
                .font(.body)
                .padding(.horizontal, 32)
            HStack(spacing: 16) {
                Button(action: onRetry) {
                    Label("Retry", systemImage: "arrow.clockwise")
                        .padding(8)
                }
                .buttonStyle(.borderedProminent)
                Button(action: onBack) {
                    Label("Back", systemImage: "chevron.left")
                        .padding(8)
                }
                .buttonStyle(.bordered)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.regularMaterial)
    }
}