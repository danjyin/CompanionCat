import Foundation
import SwiftData

@Model
final class MemoryItem {
    @Attribute(.unique) var id: UUID
    var type: MemoryType
    var content: String
    var tags: [String]
    var importance: Double    // 0.0–1.0
    var sentiment: Double?    // -1.0 to 1.0 (optional)
    var createdAt: Date
    var lastUsedAt: Date
    var isPinned: Bool
    var isDeleted: Bool

    init(
        id: UUID = UUID(),
        type: MemoryType,
        content: String,
        tags: [String] = [],
        importance: Double = 0.5,
        sentiment: Double? = nil,
        createdAt: Date = Date(),
        lastUsedAt: Date = Date(),
        isPinned: Bool = false,
        isDeleted: Bool = false
    ) {
        self.id = id
        self.type = type
        self.content = content
        self.tags = tags
        self.importance = importance
        self.sentiment = sentiment
        self.createdAt = createdAt
        self.lastUsedAt = lastUsedAt
        self.isPinned = isPinned
        self.isDeleted = isDeleted
    }

    enum MemoryType: String, Codable, CaseIterable {
        case profile   = "profile"
        case episodic  = "episodic"
        case summary   = "summary"
        case milestone = "milestone"

        var displayName: String {
            switch self {
            case .profile:   return "About You"
            case .episodic:  return "Moments"
            case .summary:   return "Summary"
            case .milestone: return "Milestone"
            }
        }

        var icon: String {
            switch self {
            case .profile:   return "person.fill"
            case .episodic:  return "clock.fill"
            case .summary:   return "doc.text.fill"
            case .milestone: return "star.fill"
            }
        }
    }
}
