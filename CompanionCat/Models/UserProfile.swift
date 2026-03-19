import Foundation
import SwiftData

@Model
final class UserProfile {
    @Attribute(.unique) var id: UUID
    var displayName: String
    var nickname: String
    var preferredCatName: String
    var preferredInteractionStyle: InteractionStyle
    var timezone: String
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        displayName: String = "",
        nickname: String = "",
        preferredCatName: String = "Luna",
        preferredInteractionStyle: InteractionStyle = .balanced,
        timezone: String = TimeZone.current.identifier,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.displayName = displayName
        self.nickname = nickname
        self.preferredCatName = preferredCatName
        self.preferredInteractionStyle = preferredInteractionStyle
        self.timezone = timezone
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    enum InteractionStyle: String, Codable, CaseIterable {
        case quiet = "quiet"
        case balanced = "balanced"
        case playful = "playful"

        var displayName: String {
            switch self {
            case .quiet: return "Quiet"
            case .balanced: return "Balanced"
            case .playful: return "Playful"
            }
        }

        var description: String {
            switch self {
            case .quiet: return "Short, calm responses"
            case .balanced: return "Warm and conversational"
            case .playful: return "Chatty and expressive"
            }
        }
    }
}
