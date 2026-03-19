import Foundation
import SwiftData

@Model
final class ChatMessage {
    @Attribute(.unique) var id: UUID
    var role: MessageRole
    var text: String
    var timestamp: Date
    var derivedEmotion: String?
    var linkedMemoryIDs: [UUID]

    init(
        id: UUID = UUID(),
        role: MessageRole,
        text: String,
        timestamp: Date = Date(),
        derivedEmotion: String? = nil,
        linkedMemoryIDs: [UUID] = []
    ) {
        self.id = id
        self.role = role
        self.text = text
        self.timestamp = timestamp
        self.derivedEmotion = derivedEmotion
        self.linkedMemoryIDs = linkedMemoryIDs
    }

    enum MessageRole: String, Codable {
        case user   = "user"
        case pet    = "pet"
        case system = "system"
    }
}
