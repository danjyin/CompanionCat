import SwiftUI

struct MemoryView: View {
    @EnvironmentObject var vm: MemoryViewModel
    @State private var showClearAllConfirm = false

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: CatTheme.Spacing.lg) {
                    if vm.milestones.isEmpty && vm.profileMemories.isEmpty && vm.episodicMemories.isEmpty {
                        emptyState
                    } else {
                        if !vm.milestones.isEmpty {
                            milestonesSection
                        }
                        if !vm.profileMemories.isEmpty {
                            profileSection
                        }
                        if !vm.episodicMemories.isEmpty {
                            episodicSection
                        }
                    }
                }
                .padding(.horizontal, CatTheme.Spacing.md)
                .padding(.bottom, CatTheme.Spacing.xl)
            }
            .navigationTitle("Memory")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Clear All") { showClearAllConfirm = true }
                        .font(CatTheme.Fonts.caption())
                        .foregroundColor(.red.opacity(0.7))
                }
            }
            .background(CatTheme.Colors.backgroundFallback.ignoresSafeArea())
            .onAppear { vm.onAppear() }
            .confirmationDialog(
                "Clear all memories?",
                isPresented: $showClearAllConfirm,
                titleVisibility: .visible
            ) {
                Button("Clear Everything", role: .destructive) { vm.clearAllMemories() }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will delete all stored memories. Your cat will forget everything it knows about you.")
            }
            .alert("Delete this memory?", isPresented: $vm.showDeleteConfirm) {
                Button("Delete", role: .destructive) { vm.deleteMemory() }
                Button("Cancel", role: .cancel) {}
            }
        }
    }

    // MARK: - Sections

    private var emptyState: some View {
        VStack(spacing: CatTheme.Spacing.md) {
            Text("✨")
                .font(.system(size: 48))
            Text("No memories yet")
                .font(CatTheme.Fonts.headline())
                .foregroundColor(CatTheme.Colors.textPrimaryFallback)
            Text("Chat with your cat and spend time together. Memories will form naturally.")
                .font(CatTheme.Fonts.body())
                .foregroundColor(CatTheme.Colors.textSecondaryFallback)
                .multilineTextAlignment(.center)
        }
        .padding(CatTheme.Spacing.xxl)
    }

    private var milestonesSection: some View {
        memorySection(
            title: "Milestones",
            icon: "star.fill",
            color: .yellow,
            memories: vm.milestones
        )
    }

    private var profileSection: some View {
        memorySection(
            title: "About You",
            icon: "person.fill",
            color: CatTheme.Colors.accentFallback,
            memories: vm.profileMemories
        )
    }

    private var episodicSection: some View {
        memorySection(
            title: "Moments",
            icon: "clock.fill",
            color: CatTheme.Colors.attentionColor,
            memories: vm.episodicMemories
        )
    }

    private func memorySection(title: String, icon: String, color: Color, memories: [MemoryItem]) -> some View {
        VStack(alignment: .leading, spacing: CatTheme.Spacing.sm) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(color)
                Text(title)
                    .font(CatTheme.Fonts.headline())
                    .foregroundColor(CatTheme.Colors.textPrimaryFallback)
            }

            VStack(spacing: CatTheme.Spacing.xs) {
                ForEach(memories, id: \.id) { memory in
                    MemoryRowView(memory: memory, accentColor: color) {
                        vm.togglePin(memory)
                    } onDelete: {
                        vm.confirmDelete(memory)
                    }
                }
            }
        }
    }
}

// MARK: - Memory Row

struct MemoryRowView: View {
    let memory: MemoryItem
    let accentColor: Color
    let onPin: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: CatTheme.Spacing.sm) {
            VStack(alignment: .leading, spacing: 4) {
                Text(memory.content)
                    .font(CatTheme.Fonts.body())
                    .foregroundColor(CatTheme.Colors.textPrimaryFallback)
                    .lineLimit(3)

                HStack(spacing: 6) {
                    Text(dateString(memory.createdAt))
                        .font(CatTheme.Fonts.caption(11))
                        .foregroundColor(CatTheme.Colors.textTertiaryFallback)

                    if !memory.tags.isEmpty {
                        Text(memory.tags.prefix(2).joined(separator: " · "))
                            .font(CatTheme.Fonts.caption(11))
                            .foregroundColor(accentColor.opacity(0.7))
                    }
                }
            }

            Spacer()

            VStack(spacing: 8) {
                Button { onPin() } label: {
                    Image(systemName: memory.isPinned ? "pin.fill" : "pin")
                        .font(.system(size: 12))
                        .foregroundColor(memory.isPinned ? accentColor : CatTheme.Colors.textTertiaryFallback)
                }

                Button { onDelete() } label: {
                    Image(systemName: "trash")
                        .font(.system(size: 12))
                        .foregroundColor(.red.opacity(0.6))
                }
            }
        }
        .padding(CatTheme.Spacing.md)
        .cardStyle()
    }

    private func dateString(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
}

#Preview {
    MemoryView()
        .environmentObject(MemoryViewModel())
}
