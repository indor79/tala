import Foundation
import SwiftUI

@MainActor
final class AppState: ObservableObject {
    @Published var conversationState: ConversationState = .disconnected
    @Published var transcriptItems: [TranscriptItem] = []
    @Published var isSessionActive: Bool = false
    @Published var backendURL: String = "ws://127.0.0.1:8080/ws"
    @Published var selectedVoice: String = "NATF2"
    @Published var textPrompt: String = "You enjoy having a good conversation. You are a practical, calm work assistant helping the user think through technical work."

    func appendPartial(speaker: TranscriptSpeaker, text: String) {
        if let idx = transcriptItems.lastIndex(where: { $0.speaker == speaker && $0.isPartial }) {
            transcriptItems[idx].text = text
        } else {
            transcriptItems.append(.init(speaker: speaker, text: text, isPartial: true))
        }
    }

    func appendFinal(speaker: TranscriptSpeaker, text: String) {
        if let idx = transcriptItems.lastIndex(where: { $0.speaker == speaker && $0.isPartial }) {
            transcriptItems[idx].text = text
            transcriptItems[idx].isPartial = false
        } else {
            transcriptItems.append(.init(speaker: speaker, text: text, isPartial: false))
        }
    }

    func resetSession() {
        transcriptItems.removeAll()
        isSessionActive = false
        conversationState = .disconnected
    }
}
