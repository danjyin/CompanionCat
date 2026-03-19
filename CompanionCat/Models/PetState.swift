import Foundation
import SwiftData

@Model
final class PetState {
    @Attribute(.unique) var id: UUID
    var hunger: Int          // 0–100, 100 = full
    var hygiene: Int         // 0–100, 100 = clean
    var attention: Int       // 0–100, 100 = engaged
    var energy: Int          // 0–100, 100 = rested
    var bondScore: Int       // 0–1000
    var currentMood: String  // PetMood rawValue
    var moodIntensity: Double
    var lastFedAt: Date
    var lastPlayedAt: Date
    var lastGroomedAt: Date
    var lastLitterCleanedAt: Date
    var lastInteractionAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        hunger: Int = 80,
        hygiene: Int = 90,
        attention: Int = 70,
        energy: Int = 80,
        bondScore: Int = 0,
        currentMood: String = PetMood.content.rawValue,
        moodIntensity: Double = 0.5,
        lastFedAt: Date = Date(),
        lastPlayedAt: Date = Date(),
        lastGroomedAt: Date = Date(),
        lastLitterCleanedAt: Date = Date(),
        lastInteractionAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.hunger = hunger
        self.hygiene = hygiene
        self.attention = attention
        self.energy = energy
        self.bondScore = bondScore
        self.currentMood = currentMood
        self.moodIntensity = moodIntensity
        self.lastFedAt = lastFedAt
        self.lastPlayedAt = lastPlayedAt
        self.lastGroomedAt = lastGroomedAt
        self.lastLitterCleanedAt = lastLitterCleanedAt
        self.lastInteractionAt = lastInteractionAt
        self.updatedAt = updatedAt
    }

    var mood: PetMood {
        PetMood(rawValue: currentMood) ?? .content
    }

    var bondLevel: BondLevel {
        switch bondScore {
        case 0..<100:   return .stranger
        case 100..<300: return .familiar
        case 300..<600: return .attached
        case 600..<850: return .bonded
        default:        return .deeplyBonded
        }
    }

    var overallWellbeing: Double {
        let values = [hunger, hygiene, attention, energy].map { Double($0) }
        return values.reduce(0, +) / 400.0
    }

    var lowestNeed: NeedType {
        let needs: [(NeedType, Int)] = [
            (.hunger, hunger),
            (.hygiene, hygiene),
            (.attention, attention),
            (.energy, energy)
        ]
        return needs.min(by: { $0.1 < $1.1 })?.0 ?? .attention
    }
}

enum PetMood: String, CaseIterable, Codable {
    case content    = "content"
    case sleepy     = "sleepy"
    case playful    = "playful"
    case lonely     = "lonely"
    case hungry     = "hungry"
    case grumpy     = "grumpy"
    case affectionate = "affectionate"
    case anxious    = "anxious"

    var displayName: String {
        switch self {
        case .content:      return "Content"
        case .sleepy:       return "Sleepy"
        case .playful:      return "Playful"
        case .lonely:       return "Lonely"
        case .hungry:       return "Hungry"
        case .grumpy:       return "Grumpy"
        case .affectionate: return "Affectionate"
        case .anxious:      return "Anxious"
        }
    }

    var emoji: String {
        switch self {
        case .content:      return "😌"
        case .sleepy:       return "😴"
        case .playful:      return "😸"
        case .lonely:       return "😿"
        case .hungry:       return "🍽️"
        case .grumpy:       return "😾"
        case .affectionate: return "🥰"
        case .anxious:      return "😰"
        }
    }

    var animationState: CatAnimationState {
        switch self {
        case .content:      return .idleSit
        case .sleepy:       return .curlSleep
        case .playful:      return .playful
        case .lonely:       return .sad
        case .hungry:       return .idleSit
        case .grumpy:       return .sad
        case .affectionate: return .excited
        case .anxious:      return .idleSit
        }
    }
}

enum BondLevel: String, CaseIterable {
    case stranger     = "Stranger"
    case familiar     = "Familiar"
    case attached     = "Attached"
    case bonded       = "Bonded"
    case deeplyBonded = "Deeply Bonded"

    var scoreRange: ClosedRange<Int> {
        switch self {
        case .stranger:     return 0...99
        case .familiar:     return 100...299
        case .attached:     return 300...599
        case .bonded:       return 600...849
        case .deeplyBonded: return 850...1000
        }
    }

    var maxScore: Int {
        switch self {
        case .stranger:     return 100
        case .familiar:     return 300
        case .attached:     return 600
        case .bonded:       return 850
        case .deeplyBonded: return 1000
        }
    }
}

enum NeedType: String, CaseIterable {
    case hunger    = "Hunger"
    case hygiene   = "Hygiene"
    case attention = "Attention"
    case energy    = "Energy"

    var icon: String {
        switch self {
        case .hunger:    return "fork.knife"
        case .hygiene:   return "sparkles"
        case .attention: return "heart"
        case .energy:    return "bolt.fill"
        }
    }

    var lowMessage: String {
        switch self {
        case .hunger:    return "I'm a little hungry."
        case .hygiene:   return "My litter box needs help."
        case .attention: return "Can we sit together for a minute?"
        case .energy:    return "I could use some rest."
        }
    }
}
