import SwiftUI
import Combine

enum AppTab: Int, CaseIterable {
    case home, chat, care, memory, settings
}

@MainActor
final class AppRouter: ObservableObject {
    @Published var selectedTab: AppTab = .home
    @Published var presentedSheet: AppSheet?

    enum AppSheet: Identifiable {
        case onboarding
        case memoryDetail(MemoryItem)
        case privacyInfo

        var id: String {
            switch self {
            case .onboarding: return "onboarding"
            case .memoryDetail(let m): return "memory-\(m.id)"
            case .privacyInfo: return "privacy"
            }
        }
    }

    func navigate(to tab: AppTab) {
        selectedTab = tab
    }

    func openChat() {
        selectedTab = .chat
    }

    func openCare() {
        selectedTab = .care
    }
}
