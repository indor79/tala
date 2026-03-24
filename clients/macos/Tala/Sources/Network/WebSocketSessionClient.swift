import Foundation

final class WebSocketSessionClient {
    private var task: URLSessionWebSocketTask?
    private let session = URLSession(configuration: .default)
    private(set) var sessionId: String = UUID().uuidString

    var onTextMessage: ((String) -> Void)?
    var onBinaryMessage: ((Data) -> Void)?
    var onDisconnect: ((Error?) -> Void)?

    func connect(urlString: String) throws {
        guard let url = URL(string: urlString) else { throw URLError(.badURL) }
        task = session.webSocketTask(with: url)
        task?.resume()
        receiveLoop()
    }

    func disconnect() {
        task?.cancel(with: .goingAway, reason: nil)
        task = nil
    }

    func sendJSON<T: Codable>(_ message: T) async throws {
        let data = try JSONEncoder().encode(message)
        guard let text = String(data: data, encoding: .utf8) else { return }
        try await task?.send(.string(text))
    }

    func sendBinary(_ data: Data) async throws {
        try await task?.send(.data(data))
    }

    private func receiveLoop() {
        task?.receive { [weak self] result in
            guard let self else { return }
            switch result {
            case .failure(let error):
                self.onDisconnect?(error)
            case .success(let message):
                switch message {
                case .string(let text):
                    self.onTextMessage?(text)
                case .data(let data):
                    self.onBinaryMessage?(data)
                @unknown default:
                    break
                }
                self.receiveLoop()
            }
        }
    }
}
