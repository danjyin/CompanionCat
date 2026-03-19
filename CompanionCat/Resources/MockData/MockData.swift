import Foundation

enum MockData {
    static func seedInitialMemories() {
        let existing = PersistenceService.shared.fetchMemories()
        guard existing.isEmpty else { return }

        // Milestone
        PersistenceService.shared.saveMemory(MemoryItem(
            type: .milestone,
            content: "First day together.",
            tags: ["milestone", "first_day"],
            importance: 1.0
        ))

        // Profile fact
        PersistenceService.shared.saveMemory(MemoryItem(
            type: .profile,
            content: "User tends to visit late at night.",
            tags: ["schedule", "night"],
            importance: 0.7
        ))

        // Episodic
        PersistenceService.shared.saveMemory(MemoryItem(
            type: .episodic,
            content: "User seemed a little tired today.",
            tags: ["mood", "tired"],
            importance: 0.5,
            sentiment: -0.3
        ))
    }

    static var sampleMessages: [ChatMessage] {
        [
            ChatMessage(role: .pet,  text: "*looks up slowly* You came back."),
            ChatMessage(role: .user, text: "Hi Luna! I missed you."),
            ChatMessage(role: .pet,  text: "*slow blinks* I missed you too. Where did you go?"),
            ChatMessage(role: .user, text: "Just work. It was a long day."),
            ChatMessage(role: .pet,  text: "*pads over and settles beside you* You can tell me about it."),
        ]
    }

    static var samplePetState: PetState {
        PetState(
            hunger: 55,
            hygiene: 72,
            attention: 40,
            energy: 80,
            bondScore: 180,
            currentMood: PetMood.content.rawValue,
            moodIntensity: 0.6
        )
    }
}
