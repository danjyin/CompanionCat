import Foundation
import SwiftData

@Model
final class EventLog {
    @Attribute(.unique) var id: UUID
    var type: EventType
    var metadata: Data?    // JSON-encoded metadata
    var timestamp: Date

    init(
        id: UUID = UUID(),
        type: EventType,
        metadata: [String: Any]? = nil,
        timestamp: Date = Date()
    ) {
        self.id = id
        self.type = type
        self.timestamp = timestamp
        if let meta = metadata,
           let data = try? JSONSerialization.data(withJSONObject: meta) {
            self.metadata = data
        }
    }

    var metadataDict: [String: Any]? {
        guard let data = metadata else { return nil }
        return try? JSONSerialization.jsonObject(with: data) as? [String: Any]
    }

    enum EventType: String, Codable, CaseIterable {
        case feed            = "feed"
        case play            = "play"
        case groom           = "groom"
        case litter          = "litter"
        case chat            = "chat"
        case notificationOpen = "notification_open"
        case widgetOpen      = "widget_open"
        case pet             = "pet"
        case bondLevelUp     = "bond_level_up"
    }
}
