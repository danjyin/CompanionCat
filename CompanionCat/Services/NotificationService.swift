import Foundation
import UserNotifications

final class NotificationService {
    static let shared = NotificationService()
    private init() {}

    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            if granted {
                self.scheduleDailyCheck()
            }
        }
    }

    // MARK: - Scheduling

    func scheduleDailyCheck() {
        let pref = PersistenceService.shared.fetchOrCreateReminderPreference()
        guard pref.notificationsEnabled else { return }

        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()

        let state = PersistenceService.shared.fetchOrCreatePetState()
        scheduleNeedReminder(for: state, pref: pref)
    }

    private func scheduleNeedReminder(for state: PetState, pref: ReminderPreference) {
        let need = state.lowestNeed
        let needValue: Int
        switch need {
        case .hunger:    needValue = state.hunger
        case .hygiene:   needValue = state.hygiene
        case .attention: needValue = state.attention
        case .energy:    needValue = state.energy
        }

        guard needValue < 35 else { return }  // Only notify if actually low

        let messages = reminderMessages(for: need)
        guard let body = messages.randomElement() else { return }

        let content = UNMutableNotificationContent()
        content.title = "Luna"
        content.body = body
        content.sound = .default
        content.userInfo = ["needType": need.rawValue]

        // Schedule 2 hours from now, respecting quiet hours
        var triggerDate = Date().addingTimeInterval(2 * 3600)
        triggerDate = adjustForQuietHours(triggerDate, pref: pref)

        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: triggerDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)

        let request = UNNotificationRequest(
            identifier: "need-reminder-\(need.rawValue)",
            content: content,
            trigger: trigger
        )
        UNUserNotificationCenter.current().add(request)
    }

    private func adjustForQuietHours(_ date: Date, pref: ReminderPreference) -> Date {
        let cal = Calendar.current
        let hour = cal.component(.hour, from: date)
        let quietStart = pref.quietHoursStart
        let quietEnd = pref.quietHoursEnd

        // Simple check: if in quiet window, push to quietEnd
        let inQuiet: Bool
        if quietStart > quietEnd {
            inQuiet = hour >= quietStart || hour < quietEnd
        } else {
            inQuiet = hour >= quietStart && hour < quietEnd
        }

        if inQuiet {
            var components = cal.dateComponents([.year, .month, .day], from: date)
            components.hour = quietEnd
            components.minute = 0
            if quietStart > quietEnd && hour >= quietStart {
                // Push to next day
                let nextDay = cal.date(byAdding: .day, value: 1, to: date) ?? date
                var nc = cal.dateComponents([.year, .month, .day], from: nextDay)
                nc.hour = quietEnd
                nc.minute = 0
                return cal.date(from: nc) ?? date
            }
            return cal.date(from: components) ?? date
        }
        return date
    }

    func cancelAll() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }

    // MARK: - Message Banks

    private func reminderMessages(for need: NeedType) -> [String] {
        switch need {
        case .hunger:
            return [
                "I'm a little hungry.",
                "A snack would be wonderful.",
                "My bowl looks empty...",
                "I can smell something delicious from here.",
            ]
        case .hygiene:
            return [
                "My litter box needs help.",
                "A quick brush would feel nice.",
                "Things are getting a little messy in here.",
            ]
        case .attention:
            return [
                "Can we sit together for a minute?",
                "You've been away a while.",
                "I'm waiting by the window.",
                "I missed you.",
            ]
        case .energy:
            return [
                "I could use some quiet time.",
                "I'm a little tired today.",
                "Maybe we can just rest together.",
            ]
        }
    }
}
