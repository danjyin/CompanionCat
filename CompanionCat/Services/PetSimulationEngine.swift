import Foundation
import Combine

/// Core simulation engine. Handles time-based decay, action effects, and mood derivation.
@MainActor
final class PetSimulationEngine: ObservableObject {
    static let shared = PetSimulationEngine()

    @Published private(set) var petState: PetState = PetState()
    @Published private(set) var currentMood: PetMood = .content

    // Decay rates per hour (points lost)
    private let hungerDecayPerHour: Double   = 4.0
    private let hygieneDecayPerHour: Double  = 2.0
    private let attentionDecayPerHour: Double = 5.0
    private let energyFluxPerHour: Double    = 3.0

    private init() {}

    // MARK: - State Refresh

    func refreshState(now: Date) async {
        var state = PersistenceService.shared.fetchOrCreatePetState()
        let elapsed = now.timeIntervalSince(state.updatedAt)
        let hoursElapsed = elapsed / 3600.0

        if hoursElapsed > 0 {
            applyDecay(to: &state, hoursElapsed: hoursElapsed)
        }

        state.currentMood = deriveMood(from: state).rawValue
        PersistenceService.shared.savePetState(state)

        self.petState = state
        self.currentMood = state.mood
    }

    // MARK: - Decay

    private func applyDecay(to state: inout PetState, hoursElapsed: Double) {
        let hungerLoss   = Int(hungerDecayPerHour   * hoursElapsed)
        let hygieneLoss  = Int(hygieneDecayPerHour  * hoursElapsed)
        let attentionLoss = Int(attentionDecayPerHour * hoursElapsed)

        state.hunger    = max(0, state.hunger    - hungerLoss)
        state.hygiene   = max(0, state.hygiene   - hygieneLoss)
        state.attention = max(0, state.attention - attentionLoss)

        // Energy: decreases during day, recovers at night (simplified: just decay)
        let energyLoss = Int(energyFluxPerHour * hoursElapsed * 0.5)
        state.energy = max(10, state.energy - energyLoss)

        // Gentle bond decay on neglect (max 5 points per day)
        let bondDecay = Int(min(5.0, hoursElapsed / 24.0 * 5.0))
        if state.overallWellbeing < 0.4 {
            state.bondScore = max(0, state.bondScore - bondDecay)
        }
    }

    // MARK: - Mood Derivation

    func deriveMood(from state: PetState) -> PetMood {
        // Energy governs sleepiness first
        if state.energy < 25 {
            return .sleepy
        }
        // Hunger is the loudest signal
        if state.hunger < 20 {
            return .hungry
        }
        // Attention / loneliness
        if state.attention < 20 {
            return .lonely
        }
        // Hygiene issues → grumpy
        if state.hygiene < 20 {
            return .grumpy
        }
        // High bond + good care → affectionate
        if state.bondScore > 600 && state.overallWellbeing > 0.75 {
            return .affectionate
        }
        // Good energy + good attention → playful
        if state.energy > 70 && state.attention > 60 {
            return .playful
        }
        // Anxiety from generally poor state
        if state.overallWellbeing < 0.35 {
            return .anxious
        }
        return .content
    }

    // MARK: - Actions

    func applyAction(_ action: PetAction) async {
        var state = petState
        applyActionEffects(action, to: &state)
        state.currentMood = deriveMood(from: state).rawValue
        state.lastInteractionAt = Date()
        PersistenceService.shared.savePetState(state)
        PersistenceService.shared.logEvent(action.eventType)
        self.petState = state
        self.currentMood = state.mood
    }

    private func applyActionEffects(_ action: PetAction, to state: inout PetState) {
        switch action {
        case .feedMeal:
            state.hunger = min(100, state.hunger + 40)
            state.attention = min(100, state.attention + 10)
            state.lastFedAt = Date()
            increaseBond(&state, by: 8)

        case .feedTreat:
            state.hunger = min(100, state.hunger + 15)
            state.attention = min(100, state.attention + 15)
            state.lastFedAt = Date()
            increaseBond(&state, by: 5)

        case .playShort:
            state.attention = min(100, state.attention + 20)
            state.energy = max(0, state.energy - 10)
            state.lastPlayedAt = Date()
            increaseBond(&state, by: 10)

        case .playLong:
            state.attention = min(100, state.attention + 35)
            state.energy = max(0, state.energy - 25)
            state.lastPlayedAt = Date()
            increaseBond(&state, by: 18)

        case .brush:
            state.hygiene = min(100, state.hygiene + 20)
            state.attention = min(100, state.attention + 10)
            state.lastGroomedAt = Date()
            increaseBond(&state, by: 8)

        case .trimNails:
            state.hygiene = min(100, state.hygiene + 15)
            state.attention = min(100, state.attention + 5)
            state.lastGroomedAt = Date()
            increaseBond(&state, by: 5)

        case .cleanLitter:
            state.hygiene = min(100, state.hygiene + 30)
            state.lastLitterCleanedAt = Date()
            increaseBond(&state, by: 6)

        case .pet:
            state.attention = min(100, state.attention + 12)
            increaseBond(&state, by: 4)

        case .chat:
            state.attention = min(100, state.attention + 15)
            increaseBond(&state, by: 12)

        case .sleep:
            state.energy = min(100, state.energy + 40)
        }
    }

    private func increaseBond(_ state: inout PetState, by amount: Int) {
        let oldLevel = state.bondLevel
        state.bondScore = min(1000, state.bondScore + amount)
        if state.bondLevel != oldLevel {
            PersistenceService.shared.logEvent(.bondLevelUp, metadata: [
                "newLevel": state.bondLevel.rawValue
            ])
            PersistenceService.shared.saveMemory(MemoryItem(
                type: .milestone,
                content: "Our bond grew to \(state.bondLevel.rawValue).",
                tags: ["milestone", "bond"],
                importance: 0.9
            ))
        }
    }
}

// MARK: - PetAction

enum PetAction: CaseIterable {
    case feedMeal
    case feedTreat
    case playShort
    case playLong
    case brush
    case trimNails
    case cleanLitter
    case pet
    case chat
    case sleep

    var displayName: String {
        switch self {
        case .feedMeal:    return "Feed Meal"
        case .feedTreat:   return "Give Treat"
        case .playShort:   return "Quick Play"
        case .playLong:    return "Long Play"
        case .brush:       return "Brush Fur"
        case .trimNails:   return "Trim Nails"
        case .cleanLitter: return "Clean Litter"
        case .pet:         return "Pet"
        case .chat:        return "Chat"
        case .sleep:       return "Rest"
        }
    }

    var icon: String {
        switch self {
        case .feedMeal:    return "fork.knife"
        case .feedTreat:   return "fish"
        case .playShort:   return "hare.fill"
        case .playLong:    return "figure.play"
        case .brush:       return "sparkles"
        case .trimNails:   return "scissors"
        case .cleanLitter: return "leaf.fill"
        case .pet:         return "hand.raised.fill"
        case .chat:        return "bubble.left.fill"
        case .sleep:       return "moon.fill"
        }
    }

    var eventType: EventLog.EventType {
        switch self {
        case .feedMeal, .feedTreat: return .feed
        case .playShort, .playLong: return .play
        case .brush, .trimNails:    return .groom
        case .cleanLitter:          return .litter
        case .pet:                  return .pet
        case .chat:                 return .chat
        case .sleep:                return .play
        }
    }
}
