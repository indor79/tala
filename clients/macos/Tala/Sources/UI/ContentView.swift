import SwiftUI

struct ContentView: View {
    @StateObject private var appState = AppState()
    @State private var coordinator: ConversationCoordinator?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ConversationOverlay(appState: appState)

            HStack {
                Button("Start") {
                    if coordinator == nil { coordinator = ConversationCoordinator(appState: appState) }
                    Task { await coordinator?.startConversation() }
                }
                Button("Interrupt") {
                    Task { await coordinator?.interrupt() }
                }
                Button("Stop") {
                    Task { await coordinator?.stopConversation() }
                }
            }
        }
        .padding()
        .frame(width: 420, height: 320)
    }
}
