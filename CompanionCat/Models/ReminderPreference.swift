import Foundation
import SwiftData

@Model
final class ReminderPreference {
    @Attribute(.unique) var id: UUID
    var notificationsEnabled: Bool
    var quietHoursStart: Int   // hour 0–23
    var quietHoursEnd: Int     // hour 0–23
    var reminderStyle: ReminderStyle
    var maxPerDay: Int

    init(
        id: UUID = UUID(),
        notificationsEnabled: Bool = true,
        quietHoursStart: Int = 22,
        quietHoursEnd: Int = 8,
        reminderStyle: ReminderStyle = .gentle,
        maxPerDay: Int = 2
    ) {
        self.id = id
        self.notificationsEnabled = notificationsEnabled
        self.quietHoursStart = quietHoursStart
        self.quietHoursEnd = quietHoursEnd
        self.reminderStyle = reminderStyle
        self.maxPerDay = maxPerDay
    }

    enum ReminderStyle: String, Codable, CaseIterable {
        case gentle    = "gentle"
        case standard  = "standard"
        case minimal   = "minimal"

        var displayName: String {
            switch self {
            case .gentle:   return "Gentle"
            case .standard: return "Standard"
            case .minimal:  return "Minimal"
            }
        }

        var description: String {
            switch self {
            case .gentle:   return "Soft, caring reminders"
            case .standard: return "Regular check-ins"
            case .minimal:  return "Only when really needed"
            }
        }
    }
}
