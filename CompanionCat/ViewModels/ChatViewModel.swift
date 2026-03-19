import Foundation
import Combine

@MainActor
final class ChatViewModel: ObservableObject {
    @Published var messages: [ChatMessage] = []
    @Published var inputText: String = ""
    @Published var isTyping: Bool = false
    @Published var error: String? = nil

    private let engine = PetSimulationEngine.shared

    let quickChips = [
        "How are you?",
        "I'm tired",
        "Play with me",
        "What do you remember?",
        "Good morning",
        "I missed you",
    ]

    func onAppear() {
        messages = PersistenceService.shared.fetchRecentMessages(limit: 40)
        if messages.isEmpty {
            generateInitialGreeting()
        }
    }

    func sendMessage() async {
        let text = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        inputText = ""

        let userMessage = ChatMessage(role: .user, text: text)
        messages.append(userMessage)
        PersistenceService.shared.saveMessage(userMessage)

        // Extract and store memories from user's message
        MemoryService.shared.extractAndStore(fromUserMessage: text, petState: engine.petState)

        // Mark chat action
        Task { await engine.applyAction(.chat) }

        isTyping = true
        do {
            let profile = PersistenceService.shared.fetchOrCreateProfile()
            let reply = try await CompanionAIService.shared.generateChatReply(
                userMessage: text,
                petState: engine.petState,
                profile: profile
            )
            isTyping = false

            let catMessage = ChatMessage(role: .pet, text: reply)
            messages.append(catMessage)
            PersistenceService.shared.saveMessage(catMessage)
        } catch {
            isTyping = false
            let fallback = ChatMessage(role: .pet, text: "*purrs softly*")
            messages.append(fallback)
            PersistenceService.shared.saveMessage(fallback)
        }
    }

    func sendQuickChip(_ text: String) async {
        inputText = text
        await sendMessage()
    }

    func clearHistory() {
        PersistenceService.shared.clearChatHistory()
        messages = []
    }

    private func generateInitialGreeting() {
        Task {
            let profile = PersistenceService.shared.fetchOrCreateProfile()
            do {
                let greeting = try await CompanionAIService.shared.generateGreeting(
                    petState: engine.petState,
                    profile: profile
                )
                let msg = ChatMessage(role: .pet, text: greeting)
                messages.append(msg)
                PersistenceService.shared.saveMessage(msg)
            } catch {
                let msg = ChatMessage(role: .pet, text: "*looks up at you curiously*")
                messages.append(msg)
            }
        }
    }
}
