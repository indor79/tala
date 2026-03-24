import Foundation

@MainActor
final class ConversationCoordinator {
    private let appState: AppState
    private let socket = WebSocketSessionClient()
    private let audioIn = AudioInputManager()
    private let audioOut = AudioOutputManager()

    init(appState: AppState) {
        self.appState = appState
        bind()
    }

    private func bind() {
        audioIn.onPCMChunk = { [weak self] data in
            Task {
                try? await self?.socket.sendBinary(data)
            }
        }

        socket.onBinaryMessage = { [weak self] data in
            self?.audioOut.enqueuePCM(data)
        }

        socket.onTextMessage = { [weak self] text in
            Task { @MainActor in
                self?.handleTextMessage(text)
            }
        }

        socket.onDisconnect = { [weak self] error in
            Task { @MainActor in
                self?.appState.conversationState = .error(error?.localizedDescription ?? "Disconnected")
            }
        }
    }

    func startConversation() async {
        do {
            appState.conversationState = .connecting
            try socket.connect(urlString: appState.backendURL)

            let start = WSMessage(
                type: "session.start",
                session_id: socket.sessionId,
                payload: SessionStartPayload(
                    text_prompt: appState.textPrompt,
                    voice: appState.selectedVoice,
                    client: .init(name: "Tala", version: "0.1.0")
                )
            )
            try await socket.sendJSON(start)

            let audioStart = WSMessage(
                type: "audio.input.start",
                session_id: socket.sessionId,
                payload: AudioStartPayload(codec: "pcm_s16le", sample_rate: 24000, channels: 1, frame_ms: 20)
            )
            try await socket.sendJSON(audioStart)

            appState.isSessionActive = true
            appState.conversationState = .ready
        } catch {
            appState.conversationState = .error(error.localizedDescription)
        }
    }

    func interrupt() async {
        audioOut.stopImmediately()
        let msg = WSMessage<EmptyPayload>(type: "interrupt", session_id: socket.sessionId, payload: nil)
        try? await socket.sendJSON(msg)
        appState.conversationState = .interrupted
    }

    func stopConversation() async {
        audioIn.stop()
        audioOut.stopImmediately()
        let stop = WSMessage<EmptyPayload>(type: "session.stop", session_id: socket.sessionId, payload: nil)
        try? await socket.sendJSON(stop)
        socket.disconnect()
        appState.resetSession()
    }

    func startAudioCapture() {
        try? audioIn.start()
    }

    private func handleTextMessage(_ text: String) {
        guard let data = text.data(using: .utf8),
              let raw = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let type = raw["type"] as? String,
              let payload = raw["payload"] as? [String: Any] else {
            return
        }

        switch type {
        case "session.ready":
            appState.conversationState = .ready
        case "agent.state":
            if let state = payload["state"] as? String {
                switch state {
                case "ready": appState.conversationState = .ready
                case "listening": appState.conversationState = .listening
                case "thinking": appState.conversationState = .thinking
                case "speaking": appState.conversationState = .speaking
                case "interrupted": appState.conversationState = .interrupted
                default: break
                }
            }
        case "transcript.partial":
            if let speaker = payload["speaker"] as? String,
               let text = payload["text"] as? String,
               let ts = TranscriptSpeaker(rawValue: speaker) {
                appState.appendPartial(speaker: ts, text: text)
            }
        case "transcript.final":
            if let speaker = payload["speaker"] as? String,
               let text = payload["text"] as? String,
               let ts = TranscriptSpeaker(rawValue: speaker) {
                appState.appendFinal(speaker: ts, text: text)
            }
        case "error":
            appState.conversationState = .error((payload["message"] as? String) ?? "Unknown error")
        default:
            break
        }
    }
}
