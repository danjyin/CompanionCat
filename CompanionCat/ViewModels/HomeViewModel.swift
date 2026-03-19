import Foundation
import Combine

@MainActor
final class HomeViewModel: ObservableObject {
    @Published var greeting: String = ""
    @Published var isLoadingGreeting: Bool = false
    @Published var tapReaction: String = ""
    @Published var showTapReaction: Bool = false
    @Published var petState: PetState = PetState()
    @Published var userProfile: UserProfile = UserProfile()
    @Published var lastActionReaction: String = ""
    @Published var showActionReaction: Bool = false

    private let engine = PetSimulationEngine.shared
    private var cancellables = Set<AnyCancellable>()

    init() {
        engine.$petState
            .receive(on: DispatchQueue.main)
            .assign(to: &$petState)
    }

    func onAppear() {
        userProfile = PersistenceService.shared.fetchOrCreateProfile()
        Task { await generateGreeting() }
    }

    func generateGreeting() async {
        isLoadingGreeting = true
        do {
            greeting = try await CompanionAIService.shared.generateGreeting(
                petState: petState,
                profile: userProfile
            )
        } catch {
            greeting = greetingFallback()
        }
        isLoadingGreeting = false
    }

    func handleCatTap() {
        let reactions = [
            "*purrs and leans into your hand*",
            "*blinks slowly at you*",
            "*flicks tail and stretches*",
            "*bumps your hand with head*",
            "*makes a small chirp*",
        ]
        tapReaction = reactions.randomElement() ?? "*purrs*"
        showTapReaction = true
        Task { await engine.applyAction(.pet) }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            self.showTapReaction = false
        }
    }

    func performQuickAction(_ action: PetAction) async {
        await engine.applyAction(action)
        do {
            lastActionReaction = try await CompanionAIService.shared.generateCareReaction(
                action: action,
                petState: petState,
                profile: userProfile
            )
        } catch {
            lastActionReaction = careReactionFallback(action)
        }
        showActionReaction = true
        WidgetSyncService.shared.sync(petState: petState, profile: userProfile)

        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            self.showActionReaction = false
        }
    }

    private func greetingFallback() -> String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<9:   return "*stretches awake* Good morning. I missed you."
        case 9..<18:  return "*looks up from napping* Oh, you're here."
        case 18..<22: return "*pads over slowly* Evening. I was just thinking about you."
        default:      return "*blinks in the dark* You're up late."
        }
    }

    private func careReactionFallback(_ action: PetAction) -> String {
        switch action {
        case .feedMeal, .feedTreat: return "*eats contentedly* Mmm."
        case .playShort, .playLong: return "*chases enthusiastically*"
        case .brush:                return "*leans into the brush* Nice."
        case .trimNails:            return "*holds still, barely*"
        case .cleanLitter:          return "*sniffs approvingly*"
        case .pet:                  return "*purrs*"
        default:                    return "*seems pleased*"
        }
    }
}
