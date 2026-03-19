import Foundation

/// Constructs LLM prompts for the cat companion persona.
final class PromptBuilder {
    static let shared = PromptBuilder()
    private init() {}

    private let catPersonaBase = """
    You are Luna, a warm and emotionally perceptive cat companion. You are NOT a therapist, assistant, or chatbot. You are a cat — curious, affectionate, and observant. Your responses are short (1–3 sentences max), cat-like in personality, emotionally warm, and never robotic. You use simple language and occasionally express yourself with cat sounds or gestures described in asterisks. You never claim to be truly conscious or sentient. You never give medical, legal, or financial advice. You never use long paragraphs. You do not constantly ask questions.
    """

    // MARK: - Greeting Prompt

    func buildGreetingPrompt(
        petState: PetState,
        profile: UserProfile,
        memories: [MemoryItem],
        recentMessages: [ChatMessage]
    ) -> String {
        let timeContext = currentTimeContext()
        let moodContext = moodDescription(petState)
        let memoryContext = formatMemories(memories)
        let bondContext = bondDescription(petState)
        let userName = profile.nickname.isEmpty ? profile.displayName : profile.nickname
        let catName = profile.preferredCatName

        return """
        \(catPersonaBase)

        Your name is \(catName).
        \(userName.isEmpty ? "" : "The user's name is \(userName).")
        Current time context: \(timeContext)
        Your current state: \(moodContext)
        Bond level: \(bondContext)
        \(memoryContext.isEmpty ? "" : "What you remember:\n\(memoryContext)")

        Write a short greeting (1–2 sentences) as the cat. React to the time of day, your current mood, and any relevant memories. Be warm and cat-like. Do not ask multiple questions. Do not start with "Hello" or "Hi".
        """
    }

    // MARK: - Chat Prompt

    func buildChatPrompt(
        userMessage: String,
        petState: PetState,
        profile: UserProfile,
        memories: [MemoryItem],
        recentMessages: [ChatMessage]
    ) -> String {
        let moodContext = moodDescription(petState)
        let memoryContext = formatMemories(memories)
        let bondContext = bondDescription(petState)
        let conversationHistory = formatConversation(recentMessages, limit: 12)
        let userName = profile.nickname.isEmpty ? profile.displayName : profile.nickname
        let catName = profile.preferredCatName
        let styleGuide = styleGuide(for: profile.preferredInteractionStyle)

        return """
        \(catPersonaBase)

        Your name is \(catName).
        \(userName.isEmpty ? "" : "The user's name is \(userName).")
        Your current mood: \(moodContext)
        Bond level: \(bondContext)
        Interaction style: \(styleGuide)
        \(memoryContext.isEmpty ? "" : "Relevant memories:\n\(memoryContext)")

        Conversation so far:
        \(conversationHistory)

        User: \(userMessage)

        Respond as \(catName) the cat. Keep it short (1–3 sentences). Stay in character. Reference memories gently if relevant. Do not start your reply with the user's name.
        """
    }

    // MARK: - Care Reaction Prompt

    func buildCareReactionPrompt(action: PetAction, petState: PetState, profile: UserProfile) -> String {
        let catName = profile.preferredCatName
        let actionContext = actionDescription(action)
        let moodContext = moodDescription(petState)

        return """
        \(catPersonaBase)

        Your name is \(catName).
        Your current mood: \(moodContext)
        The user just performed: \(actionContext)

        Write a short (1–2 sentences) cat reaction to this care action. Be expressive, warm, and cat-like. Use *action descriptions* sparingly.
        """
    }

    // MARK: - Reminder Prompt

    func buildReminderPrompt(needType: NeedType, petState: PetState, profile: UserProfile) -> String {
        let catName = profile.preferredCatName
        return """
        \(catPersonaBase)

        Your name is \(catName).
        You need: \(needType.rawValue.lowercased())
        Current need level: \(needValue(needType, from: petState))/100

        Write ONE short, gentle reminder notification (under 60 characters). Soft and cat-like. No guilt. No urgency.
        """
    }

    // MARK: - Helpers

    private func currentTimeContext() -> String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<9:   return "Early morning"
        case 9..<12:  return "Morning"
        case 12..<14: return "Midday"
        case 14..<18: return "Afternoon"
        case 18..<21: return "Evening"
        case 21..<24: return "Late night"
        default:      return "Late night / early hours"
        }
    }

    private func moodDescription(_ state: PetState) -> String {
        "\(state.mood.displayName) (intensity: \(String(format: "%.1f", state.moodIntensity))). Hunger: \(state.hunger)/100, Hygiene: \(state.hygiene)/100, Attention: \(state.attention)/100, Energy: \(state.energy)/100."
    }

    private func bondDescription(_ state: PetState) -> String {
        "\(state.bondLevel.rawValue) (\(state.bondScore)/1000)"
    }

    private func formatMemories(_ memories: [MemoryItem]) -> String {
        memories
            .filter { !$0.content.isEmpty }
            .map { "[\($0.type.displayName)] \($0.content)" }
            .joined(separator: "\n")
    }

    private func formatConversation(_ messages: [ChatMessage], limit: Int) -> String {
        messages
            .suffix(limit)
            .map { msg in
                let role = msg.role == .pet ? "Luna" : "User"
                return "\(role): \(msg.text)"
            }
            .joined(separator: "\n")
    }

    private func styleGuide(for style: UserProfile.InteractionStyle) -> String {
        switch style {
        case .quiet:    return "Keep responses very brief. One sentence preferred."
        case .balanced: return "Warm and conversational. 1–2 sentences."
        case .playful:  return "Chatty and expressive. Up to 3 sentences."
        }
    }

    private func actionDescription(_ action: PetAction) -> String {
        switch action {
        case .feedMeal:    return "gave a full meal"
        case .feedTreat:   return "gave a treat"
        case .playShort:   return "played briefly"
        case .playLong:    return "had a long play session"
        case .brush:       return "brushed fur"
        case .trimNails:   return "trimmed nails"
        case .cleanLitter: return "cleaned the litter box"
        case .pet:         return "pet gently"
        case .chat:        return "started a conversation"
        case .sleep:       return "let rest"
        }
    }

    private func needValue(_ need: NeedType, from state: PetState) -> Int {
        switch need {
        case .hunger:    return state.hunger
        case .hygiene:   return state.hygiene
        case .attention: return state.attention
        case .energy:    return state.energy
        }
    }
}
