import Foundation

/// Abstraction layer over the LLM API.
/// Swap the underlying provider by changing `activeProvider`.
final class CompanionAIService {
    static let shared = CompanionAIService()
    private init() {}

    // MARK: - Provider

    enum Provider {
        case anthropic(apiKey: String)
        case openAI(apiKey: String)
        case mock  // for development / testing
    }

    private var provider: Provider = .mock

    func configure(with provider: Provider) {
        self.provider = provider
    }

    // MARK: - Public API

    func sendMessage(_ prompt: String) async throws -> String {
        switch provider {
        case .anthropic(let key):
            return try await callAnthropic(prompt: prompt, apiKey: key)
        case .openAI(let key):
            return try await callOpenAI(prompt: prompt, apiKey: key)
        case .mock:
            return mockResponse(for: prompt)
        }
    }

    func generateGreeting(petState: PetState, profile: UserProfile) async throws -> String {
        let memories = MemoryService.shared.retrieveRelevantMemories()
        let recentMessages = PersistenceService.shared.fetchRecentMessages(limit: 5)
        let prompt = PromptBuilder.shared.buildGreetingPrompt(
            petState: petState,
            profile: profile,
            memories: memories,
            recentMessages: recentMessages
        )
        let raw = try await sendMessage(prompt)
        return SafetyFilter.shared.process(raw)
    }

    func generateChatReply(userMessage: String, petState: PetState, profile: UserProfile) async throws -> String {
        let memories = MemoryService.shared.retrieveRelevantMemories(context: userMessage)
        let recentMessages = PersistenceService.shared.fetchRecentMessages(limit: 14)
        let prompt = PromptBuilder.shared.buildChatPrompt(
            userMessage: userMessage,
            petState: petState,
            profile: profile,
            memories: memories,
            recentMessages: recentMessages
        )
        let raw = try await sendMessage(prompt)
        return SafetyFilter.shared.process(raw)
    }

    func generateCareReaction(action: PetAction, petState: PetState, profile: UserProfile) async throws -> String {
        let prompt = PromptBuilder.shared.buildCareReactionPrompt(action: action, petState: petState, profile: profile)
        let raw = try await sendMessage(prompt)
        return SafetyFilter.shared.process(raw)
    }

    func generateReminderCopy(needType: NeedType, petState: PetState, profile: UserProfile) async throws -> String {
        let prompt = PromptBuilder.shared.buildReminderPrompt(needType: needType, petState: petState, profile: profile)
        let raw = try await sendMessage(prompt)
        return SafetyFilter.shared.process(raw, maxLength: 80)
    }

    // MARK: - Anthropic API

    private func callAnthropic(prompt: String, apiKey: String) async throws -> String {
        let url = URL(string: "https://api.anthropic.com/v1/messages")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body: [String: Any] = [
            "model": "claude-haiku-4-5-20251001",
            "max_tokens": 200,
            "messages": [
                ["role": "user", "content": prompt]
            ]
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw AIError.apiError("Non-200 response")
        }
        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let content = json["content"] as? [[String: Any]],
              let text = content.first?["text"] as? String else {
            throw AIError.parseError
        }
        return text
    }

    // MARK: - OpenAI API

    private func callOpenAI(prompt: String, apiKey: String) async throws -> String {
        let url = URL(string: "https://api.openai.com/v1/chat/completions")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body: [String: Any] = [
            "model": "gpt-4o-mini",
            "max_tokens": 200,
            "messages": [
                ["role": "system", "content": "You are a cat companion app assistant."],
                ["role": "user", "content": prompt]
            ]
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, _) = try await URLSession.shared.data(for: request)
        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let choices = json["choices"] as? [[String: Any]],
              let message = choices.first?["message"] as? [String: Any],
              let content = message["content"] as? String else {
            throw AIError.parseError
        }
        return content
    }

    // MARK: - Mock

    private func mockResponse(for prompt: String) -> String {
        let responses = [
            "*curls up closer* You came back.",
            "*blinks slowly* I was waiting by the window.",
            "*flicks tail* Tell me more.",
            "*purrs softly* That sounds hard. I'm here.",
            "*stretches and yawns* I missed you while you were gone.",
            "*nudges your hand* I'm glad you're here.",
            "*tilts head curiously* What's on your mind?",
            "*kneads your lap* This is nice.",
        ]
        return responses.randomElement() ?? "*purrs*"
    }
}

// MARK: - Safety Filter

final class SafetyFilter {
    static let shared = SafetyFilter()
    private init() {}

    private let maxDefaultLength = 300
    private let bannedPhrases = [
        "as an ai", "i am an artificial intelligence", "i don't have feelings",
        "you should consult a doctor", "please seek professional help",
        "i don't actually", "i'm just a program",
    ]

    func process(_ text: String, maxLength: Int? = nil) -> String {
        var result = text.trimmingCharacters(in: .whitespacesAndNewlines)

        // Remove banned phrases (case-insensitive)
        for phrase in bannedPhrases {
            let lower = result.lowercased()
            if let range = lower.range(of: phrase) {
                result = String(result[..<range.lowerBound]).trimmingCharacters(in: .whitespaces)
            }
        }

        // Enforce length
        let limit = maxLength ?? maxDefaultLength
        if result.count > limit {
            // Try to cut at sentence boundary
            let truncated = String(result.prefix(limit))
            if let lastPeriod = truncated.lastIndex(of: ".") {
                result = String(truncated[...lastPeriod])
            } else {
                result = truncated + "..."
            }
        }

        return result.isEmpty ? "*purrs softly*" : result
    }
}

// MARK: - Errors

enum AIError: Error, LocalizedError {
    case apiError(String)
    case parseError
    case notConfigured

    var errorDescription: String? {
        switch self {
        case .apiError(let msg): return "API Error: \(msg)"
        case .parseError:        return "Failed to parse response"
        case .notConfigured:     return "AI service not configured"
        }
    }
}
