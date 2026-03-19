import Foundation
import WidgetKit

/// Syncs pet state to shared App Group storage so widgets can read it.
final class WidgetSyncService {
    static let shared = WidgetSyncService()

    // Use your actual App Group ID from Xcode signing
    private let appGroupID = "group.com.yourcompany.companioncat"

    private var sharedDefaults: UserDefaults? {
        UserDefaults(suiteName: appGroupID)
    }

    private init() {}

    struct WidgetSnapshot: Codable {
        let catName: String
        let mood: String
        let moodEmoji: String
        let hunger: Int
        let hygiene: Int
        let attention: Int
        let energy: Int
        let bondLevel: String
        let widgetLine: String
        let updatedAt: Date
    }

    func sync(petState: PetState, profile: UserProfile) {
        let snapshot = WidgetSnapshot(
            catName: profile.preferredCatName,
            mood: petState.mood.displayName,
            moodEmoji: petState.mood.emoji,
            hunger: petState.hunger,
            hygiene: petState.hygiene,
            attention: petState.attention,
            energy: petState.energy,
            bondLevel: petState.bondLevel.rawValue,
            widgetLine: widgetLine(for: petState, catName: profile.preferredCatName),
            updatedAt: Date()
        )

        if let data = try? JSONEncoder().encode(snapshot) {
            sharedDefaults?.set(data, forKey: "widgetSnapshot")
        }

        // Tell WidgetKit to reload
        WidgetCenter.shared.reloadAllTimelines()
    }

    func readSnapshot() -> WidgetSnapshot? {
        guard let data = sharedDefaults?.data(forKey: "widgetSnapshot") else { return nil }
        return try? JSONDecoder().decode(WidgetSnapshot.self, from: data)
    }

    private func widgetLine(for state: PetState, catName: String) -> String {
        switch state.mood {
        case .hungry:       return "A snack would make me very happy."
        case .lonely:       return "I'm waiting by the window."
        case .sleepy:       return "Just napping. Come back soon."
        case .playful:      return "I'm in the mood to play!"
        case .affectionate: return "I've been thinking about you."
        case .grumpy:       return "Things could be better in here."
        case .anxious:      return "Everything okay out there?"
        case .content:      return "All is well. Just purring."
        }
    }
}
