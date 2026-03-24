import Foundation

struct WSMessage<T: Codable>: Codable {
    let type: String
    let session_id: String
    let payload: T?
}

struct SessionStartPayload: Codable {
    let text_prompt: String
    let voice: String
    let client: ClientInfo
}

struct ClientInfo: Codable {
    let name: String
    let version: String
}

struct AudioStartPayload: Codable {
    let codec: String
    let sample_rate: Int
    let channels: Int
    let frame_ms: Int
}

struct AgentStatePayload: Codable {
    let state: String
}

struct TranscriptPayload: Codable {
    let speaker: String
    let text: String
    let seq: Int?
}

struct AudioOutputStartPayload: Codable {
    let codec: String
    let sample_rate: Int
    let channels: Int
    let utterance_id: String
}

struct ErrorPayload: Codable {
    let message: String
}

struct EmptyPayload: Codable {}
