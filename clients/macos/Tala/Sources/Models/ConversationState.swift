import Foundation

enum ConversationState: Equatable {
    case disconnected
    case connecting
    case ready
    case listening
    case thinking
    case speaking
    case interrupted
    case error(String)
}
