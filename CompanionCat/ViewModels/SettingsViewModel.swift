import Foundation

@MainActor
final class SettingsViewModel: ObservableObject {
    @Published var profile: UserProfile = UserProfile()
    @Published var reminderPref: ReminderPreference = ReminderPreference()
    @Published var showClearHistoryConfirm: Bool = false
    @Published var showClearMemoryConfirm: Bool = false
    @Published var apiKey: String = ""
    @Published var aiProviderIndex: Int = 0  // 0=mock, 1=anthropic, 2=openai

    let aiProviders = ["Mock (Dev)", "Anthropic Claude", "OpenAI GPT"]

    func onAppear() {
        profile = PersistenceService.shared.fetchOrCreateProfile()
        reminderPref = PersistenceService.shared.fetchOrCreateReminderPreference()
        apiKey = UserDefaults.standard.string(forKey: "aiApiKey") ?? ""
        aiProviderIndex = UserDefaults.standard.integer(forKey: "aiProviderIndex")
    }

    func saveProfile() {
        PersistenceService.shared.saveProfile(profile)
    }

    func saveReminderPref() {
        PersistenceService.shared.saveReminderPreference(reminderPref)
        if reminderPref.notificationsEnabled {
            NotificationService.shared.scheduleDailyCheck()
        } else {
            NotificationService.shared.cancelAll()
        }
    }

    func saveAPIKey() {
        UserDefaults.standard.set(apiKey, forKey: "aiApiKey")
        UserDefaults.standard.set(aiProviderIndex, forKey: "aiProviderIndex")
        configureAIService()
    }

    func clearChatHistory() {
        PersistenceService.shared.clearChatHistory()
        showClearHistoryConfirm = false
    }

    func clearAllMemory() {
        PersistenceService.shared.clearAllMemories()
        showClearMemoryConfirm = false
    }

    private func configureAIService() {
        switch aiProviderIndex {
        case 1:
            CompanionAIService.shared.configure(with: .anthropic(apiKey: apiKey))
        case 2:
            CompanionAIService.shared.configure(with: .openAI(apiKey: apiKey))
        default:
            CompanionAIService.shared.configure(with: .mock)
        }
    }
}
