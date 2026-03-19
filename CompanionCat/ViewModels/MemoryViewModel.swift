import Foundation

@MainActor
final class MemoryViewModel: ObservableObject {
    @Published var profileMemories: [MemoryItem] = []
    @Published var episodicMemories: [MemoryItem] = []
    @Published var milestones: [MemoryItem] = []
    @Published var showDeleteConfirm: Bool = false
    @Published var memoryToDelete: MemoryItem? = nil

    func onAppear() {
        refresh()
    }

    func refresh() {
        profileMemories  = PersistenceService.shared.fetchMemories(ofType: .profile)
        episodicMemories = PersistenceService.shared.fetchMemories(ofType: .episodic)
        milestones       = PersistenceService.shared.fetchMemories(ofType: .milestone)
    }

    func togglePin(_ memory: MemoryItem) {
        memory.isPinned.toggle()
        try? PersistenceService.shared.fetchOrCreateProfile()  // trigger save indirectly
        refresh()
    }

    func confirmDelete(_ memory: MemoryItem) {
        memoryToDelete = memory
        showDeleteConfirm = true
    }

    func deleteMemory() {
        guard let memory = memoryToDelete else { return }
        PersistenceService.shared.deleteMemory(memory)
        memoryToDelete = nil
        showDeleteConfirm = false
        refresh()
    }

    func clearAllMemories() {
        PersistenceService.shared.clearAllMemories()
        refresh()
    }

    func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
}
