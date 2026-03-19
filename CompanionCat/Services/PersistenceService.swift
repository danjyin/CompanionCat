import Foundation
import SwiftData

@MainActor
final class PersistenceService {
    static let shared = PersistenceService()
    private var modelContext: ModelContext?

    private init() {}

    func configure(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    // MARK: - UserProfile

    func fetchOrCreateProfile() -> UserProfile {
        guard let context = modelContext else { return UserProfile() }
        let descriptor = FetchDescriptor<UserProfile>()
        if let existing = try? context.fetch(descriptor).first {
            return existing
        }
        let profile = UserProfile()
        context.insert(profile)
        try? context.save()
        return profile
    }

    func saveProfile(_ profile: UserProfile) {
        profile.updatedAt = Date()
        try? modelContext?.save()
    }

    // MARK: - PetState

    func fetchOrCreatePetState() -> PetState {
        guard let context = modelContext else { return PetState() }
        let descriptor = FetchDescriptor<PetState>()
        if let existing = try? context.fetch(descriptor).first {
            return existing
        }
        let state = PetState()
        context.insert(state)
        try? context.save()
        return state
    }

    func savePetState(_ state: PetState) {
        state.updatedAt = Date()
        try? modelContext?.save()
    }

    // MARK: - MemoryItem

    func saveMemory(_ memory: MemoryItem) {
        guard let context = modelContext else { return }
        context.insert(memory)
        try? context.save()
    }

    func fetchMemories(ofType type: MemoryItem.MemoryType? = nil, limit: Int = 50) -> [MemoryItem] {
        guard let context = modelContext else { return [] }
        var descriptor = FetchDescriptor<MemoryItem>(
            predicate: #Predicate { !$0.isDeleted },
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        descriptor.fetchLimit = limit
        let results = (try? context.fetch(descriptor)) ?? []
        if let type = type {
            return results.filter { $0.type == type }
        }
        return results
    }

    func deleteMemory(_ memory: MemoryItem) {
        memory.isDeleted = true
        try? modelContext?.save()
    }

    func clearAllMemories() {
        let memories = fetchMemories()
        memories.forEach { $0.isDeleted = true }
        try? modelContext?.save()
    }

    // MARK: - ChatMessage

    func saveMessage(_ message: ChatMessage) {
        guard let context = modelContext else { return }
        context.insert(message)
        try? context.save()
    }

    func fetchRecentMessages(limit: Int = 20) -> [ChatMessage] {
        guard let context = modelContext else { return [] }
        var descriptor = FetchDescriptor<ChatMessage>(
            sortBy: [SortDescriptor(\.timestamp, order: .reverse)]
        )
        descriptor.fetchLimit = limit
        let messages = (try? context.fetch(descriptor)) ?? []
        return messages.reversed()
    }

    func clearChatHistory() {
        guard let context = modelContext else { return }
        let descriptor = FetchDescriptor<ChatMessage>()
        let messages = (try? context.fetch(descriptor)) ?? []
        messages.forEach { context.delete($0) }
        try? context.save()
    }

    // MARK: - EventLog

    func logEvent(_ type: EventLog.EventType, metadata: [String: Any]? = nil) {
        guard let context = modelContext else { return }
        let log = EventLog(type: type, metadata: metadata)
        context.insert(log)
        try? context.save()
    }

    // MARK: - ReminderPreference

    func fetchOrCreateReminderPreference() -> ReminderPreference {
        guard let context = modelContext else { return ReminderPreference() }
        let descriptor = FetchDescriptor<ReminderPreference>()
        if let existing = try? context.fetch(descriptor).first {
            return existing
        }
        let pref = ReminderPreference()
        context.insert(pref)
        try? context.save()
        return pref
    }

    func saveReminderPreference(_ pref: ReminderPreference) {
        try? modelContext?.save()
    }
}
