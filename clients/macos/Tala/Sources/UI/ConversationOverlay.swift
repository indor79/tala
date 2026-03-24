import SwiftUI

struct ConversationOverlay: View {
    @ObservedObject var appState: AppState

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Tala")
                .font(.headline)
            Text(label(for: appState.conversationState))
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Divider()

            ForEach(appState.transcriptItems.suffix(4)) { item in
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.speaker.rawValue.capitalized)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(item.text)
                        .font(.body)
                        .foregroundStyle(item.isPartial ? .secondary : .primary)
                }
            }
        }
        .padding(14)
        .frame(width: 360)
    }

    private func label(for state: ConversationState) -> String {
        switch state {
        case .disconnected: return "Disconnected"
        case .connecting: return "Connecting"
        case .ready: return "Ready"
        case .listening: return "Listening"
        case .thinking: return "Thinking"
        case .speaking: return "Speaking"
        case .interrupted: return "Interrupted"
        case .error(let message): return "Error: \(message)"
        }
    }
}
