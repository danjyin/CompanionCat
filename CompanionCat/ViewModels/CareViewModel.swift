import Foundation

@MainActor
final class CareViewModel: ObservableObject {
    @Published var petState: PetState = PetState()
    @Published var reaction: String = ""
    @Published var showReaction: Bool = false
    @Published var isPerformingAction: Bool = false

    private let engine = PetSimulationEngine.shared

    init() {
        engine.$petState
            .receive(on: DispatchQueue.main)
            .assign(to: &$petState)
    }

    func onAppear() {
        petState = engine.petState
    }

    func performAction(_ action: PetAction) async {
        guard !isPerformingAction else { return }
        isPerformingAction = true

        await engine.applyAction(action)

        let profile = PersistenceService.shared.fetchOrCreateProfile()
        do {
            reaction = try await CompanionAIService.shared.generateCareReaction(
                action: action,
                petState: petState,
                profile: profile
            )
        } catch {
            reaction = careReaction(for: action)
        }
        showReaction = true
        isPerformingAction = false

        WidgetSyncService.shared.sync(petState: petState, profile: profile)

        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            self.showReaction = false
        }
    }

    private func careReaction(for action: PetAction) -> String {
        switch action {
        case .feedMeal:    return "*eats happily*"
        case .feedTreat:   return "*crunches treat delightedly*"
        case .playShort:   return "*leaps at the toy!*"
        case .playLong:    return "*runs in excited circles*"
        case .brush:       return "*leans in and purrs*"
        case .trimNails:   return "*holds very still*"
        case .cleanLitter: return "*sniffs and approves*"
        case .pet:         return "*purrs deeply*"
        case .chat:        return "*listens attentively*"
        case .sleep:       return "*curls up cozily*"
        }
    }
}
