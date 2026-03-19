import Foundation

/// Manages the three-layer memory system: profile, episodic, and summary.
final class MemoryService {
    static let shared = MemoryService()
    private init() {}

    // MARK: - Store

    func storeProfileFact(content: String, tags: [String] = [], importance: Double = 0.7) {
        let memory = MemoryItem(
            type: .profile,
            content: content,
            tags: tags,
            importance: importance,
            sentiment: nil
        )
        PersistenceService.shared.saveMemory(memory)
    }

    func storeEpisodicMemory(content: String, tags: [String] = [], importance: Double = 0.5, sentiment: Double? = nil) {
        let memory = MemoryItem(
            type: .episodic,
            content: content,
            tags: tags,
            importance: importance,
            sentiment: sentiment
        )
        PersistenceService.shared.saveMemory(memory)
    }

    func storeSummary(content: String) {
        // Keep only the most recent summary
        let existing = PersistenceService.shared.fetchMemories(ofType: .summary)
        existing.forEach { PersistenceService.shared.deleteMemory($0) }

        let memory = MemoryItem(
            type: .summary,
            content: content,
            tags: ["summary"],
            importance: 1.0
        )
        PersistenceService.shared.saveMemory(memory)
    }

    // MARK: - Retrieve

    /// Returns the top memories for prompt context.
    /// Strategy: profile (all) + top 3 episodic by importance + recency + 1 summary.
    func retrieveRelevantMemories(context: String = "") -> [MemoryItem] {
        var results: [MemoryItem] = []

        // Profile facts always included
        let profileMemories = PersistenceService.shared.fetchMemories(ofType: .profile, limit: 10)
        results.append(contentsOf: profileMemories)

        // Episodic: score by importance + recency + tag match
        let episodic = PersistenceService.shared.fetchMemories(ofType: .episodic, limit: 50)
        let contextWords = Set(context.lowercased().split(separator: " ").map(String.init))

        let scoredEpisodic = episodic.map { memory -> (MemoryItem, Double) in
            var score = memory.importance * 0.5

            // Recency bonus (within last 7 days = 0.3 max)
            let daysSince = Date().timeIntervalSince(memory.createdAt) / 86400
            score += max(0, (7 - daysSince) / 7.0) * 0.3

            // Tag relevance
            let memoryTagSet = Set(memory.tags.map { $0.lowercased() })
            let overlap = contextWords.intersection(memoryTagSet).count
            score += Double(overlap) * 0.1

            // Pinned items get a boost
            if memory.isPinned { score += 0.2 }

            return (memory, score)
        }
        .sorted { $0.1 > $1.1 }
        .prefix(3)
        .map { $0.0 }

        results.append(contentsOf: scoredEpisodic)

        // Summary
        if let summary = PersistenceService.shared.fetchMemories(ofType: .summary, limit: 1).first {
            results.append(summary)
        }

        return results
    }

    // MARK: - Extract Memories from Chat

    /// Analyzes a user message and stores relevant episodic memories.
    func extractAndStore(fromUserMessage message: String, petState: PetState) {
        let lower = message.lowercased()

        // Detect emotional content
        var sentiment: Double? = nil
        let positiveWords = ["happy", "great", "good", "love", "excited", "wonderful", "amazing", "yay"]
        let negativeWords = ["sad", "tired", "stressed", "anxious", "nervous", "scared", "bad", "awful", "exhausted"]
        if positiveWords.contains(where: { lower.contains($0) }) { sentiment = 0.7 }
        if negativeWords.contains(where: { lower.contains($0) }) { sentiment = -0.6 }

        // Store if emotionally significant
        if sentiment != nil {
            let truncated = String(message.prefix(200))
            storeEpisodicMemory(
                content: "User said: \"\(truncated)\"",
                tags: detectTags(from: lower),
                importance: 0.6,
                sentiment: sentiment
            )
        }

        // Detect name sharing
        if lower.contains("my name is") || lower.contains("i'm ") || lower.contains("call me ") {
            storeProfileFact(
                content: message,
                tags: ["name", "identity"],
                importance: 0.9
            )
        }

        // Detect important events
        let importantKeywords = ["interview", "birthday", "exam", "wedding", "moving", "vacation", "job", "promotion", "hospital"]
        for keyword in importantKeywords where lower.contains(keyword) {
            storeEpisodicMemory(
                content: message,
                tags: [keyword, "important_event"],
                importance: 0.8,
                sentiment: sentiment
            )
            break
        }
    }

    private func detectTags(from text: String) -> [String] {
        let tagKeywords: [String: [String]] = [
            "mood":      ["happy", "sad", "tired", "excited", "stressed", "anxious"],
            "food":      ["eat", "food", "hungry", "meal", "dinner", "lunch", "breakfast"],
            "work":      ["work", "job", "office", "meeting", "boss", "project"],
            "sleep":     ["sleep", "tired", "nap", "rest", "wake"],
            "social":    ["friend", "family", "mom", "dad", "partner", "date"],
            "health":    ["sick", "doctor", "hospital", "medicine", "pain", "headache"],
        ]
        var tags: [String] = []
        for (tag, keywords) in tagKeywords {
            if keywords.contains(where: { text.contains($0) }) {
                tags.append(tag)
            }
        }
        return tags
    }

    // MARK: - Prune

    func pruneLowValueMemories() {
        let episodic = PersistenceService.shared.fetchMemories(ofType: .episodic, limit: 100)
        let cutoffDate = Calendar.current.date(byAdding: .day, value: -30, to: Date()) ?? Date()

        for memory in episodic {
            if !memory.isPinned && memory.importance < 0.3 && memory.createdAt < cutoffDate {
                PersistenceService.shared.deleteMemory(memory)
            }
        }
    }
}
