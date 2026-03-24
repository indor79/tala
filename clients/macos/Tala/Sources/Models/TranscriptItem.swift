import Foundation

enum TranscriptSpeaker: String, Codable {
    case user
    case assistant
}

struct TranscriptItem: Identifiable, Codable, Equatable {
    let id: UUID
    let speaker: TranscriptSpeaker
    var text: String
    var isPartial: Bool
    let timestamp: Date

    init(id: UUID = UUID(), speaker: TranscriptSpeaker, text: String, isPartial: Bool, timestamp: Date = .init()) {
        self.id = id
        self.speaker = speaker
        self.text = text
        self.isPartial = isPartial
        self.timestamp = timestamp
    }
}
