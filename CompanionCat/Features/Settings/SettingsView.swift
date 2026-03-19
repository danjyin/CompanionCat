import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var vm: SettingsViewModel

    var body: some View {
        NavigationStack {
            Form {
                catProfileSection
                personalitySection
                notificationsSection
                aiSection
                privacySection
                aboutSection
            }
            .navigationTitle("Settings")
            .background(CatTheme.Colors.backgroundFallback.ignoresSafeArea())
            .onAppear { vm.onAppear() }
        }
    }

    // MARK: - Cat Profile

    private var catProfileSection: some View {
        Section {
            HStack {
                Label("Cat Name", systemImage: "pawprint.fill")
                Spacer()
                TextField("Luna", text: $vm.profile.preferredCatName)
                    .multilineTextAlignment(.trailing)
                    .foregroundColor(CatTheme.Colors.textSecondaryFallback)
                    .onSubmit { vm.saveProfile() }
            }

            HStack {
                Label("Your Name", systemImage: "person.fill")
                Spacer()
                TextField("Name", text: $vm.profile.displayName)
                    .multilineTextAlignment(.trailing)
                    .foregroundColor(CatTheme.Colors.textSecondaryFallback)
                    .onSubmit { vm.saveProfile() }
            }

            HStack {
                Label("Nickname", systemImage: "heart.fill")
                Spacer()
                TextField("Optional", text: $vm.profile.nickname)
                    .multilineTextAlignment(.trailing)
                    .foregroundColor(CatTheme.Colors.textSecondaryFallback)
                    .onSubmit { vm.saveProfile() }
            }
        } header: {
            Text("Companion")
        }
    }

    // MARK: - Personality

    private var personalitySection: some View {
        Section {
            Picker("Interaction Style", selection: $vm.profile.preferredInteractionStyle) {
                ForEach(UserProfile.InteractionStyle.allCases, id: \.self) { style in
                    VStack(alignment: .leading) {
                        Text(style.displayName)
                        Text(style.description)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .tag(style)
                }
            }
            .onChange(of: vm.profile.preferredInteractionStyle) { _, _ in vm.saveProfile() }
        } header: {
            Text("Personality")
        } footer: {
            Text("Controls how chatty and expressive your cat feels.")
        }
    }

    // MARK: - Notifications

    private var notificationsSection: some View {
        Section {
            Toggle(isOn: $vm.reminderPref.notificationsEnabled) {
                Label("Notifications", systemImage: "bell.fill")
            }
            .onChange(of: vm.reminderPref.notificationsEnabled) { _, _ in vm.saveReminderPref() }

            if vm.reminderPref.notificationsEnabled {
                Stepper(
                    value: $vm.reminderPref.maxPerDay,
                    in: 1...5
                ) {
                    HStack {
                        Label("Max per day", systemImage: "number")
                        Spacer()
                        Text("\(vm.reminderPref.maxPerDay)")
                            .foregroundColor(.secondary)
                    }
                }
                .onChange(of: vm.reminderPref.maxPerDay) { _, _ in vm.saveReminderPref() }

                Picker("Reminder Style", selection: $vm.reminderPref.reminderStyle) {
                    ForEach(ReminderPreference.ReminderStyle.allCases, id: \.self) { style in
                        Text(style.displayName).tag(style)
                    }
                }
                .onChange(of: vm.reminderPref.reminderStyle) { _, _ in vm.saveReminderPref() }
            }
        } header: {
            Text("Reminders")
        } footer: {
            Text("Reminders are always soft and gentle.")
        }
    }

    // MARK: - AI Configuration

    private var aiSection: some View {
        Section {
            Picker("AI Provider", selection: $vm.aiProviderIndex) {
                ForEach(vm.aiProviders.indices, id: \.self) { i in
                    Text(vm.aiProviders[i]).tag(i)
                }
            }
            .onChange(of: vm.aiProviderIndex) { _, _ in vm.saveAPIKey() }

            if vm.aiProviderIndex > 0 {
                HStack {
                    Label("API Key", systemImage: "key.fill")
                    Spacer()
                    SecureField("Enter key...", text: $vm.apiKey)
                        .multilineTextAlignment(.trailing)
                        .foregroundColor(CatTheme.Colors.textSecondaryFallback)
                        .onSubmit { vm.saveAPIKey() }
                }
            }
        } header: {
            Text("AI Service")
        } footer: {
            Text("Your API key is stored locally on device only.")
        }
    }

    // MARK: - Privacy

    private var privacySection: some View {
        Section {
            Button(role: .destructive) {
                vm.showClearHistoryConfirm = true
            } label: {
                Label("Clear Chat History", systemImage: "bubble.left.and.bubble.right")
                    .foregroundColor(.red)
            }
            .confirmationDialog(
                "Clear all chat history?",
                isPresented: $vm.showClearHistoryConfirm,
                titleVisibility: .visible
            ) {
                Button("Clear History", role: .destructive) { vm.clearChatHistory() }
                Button("Cancel", role: .cancel) {}
            }

            Button(role: .destructive) {
                vm.showClearMemoryConfirm = true
            } label: {
                Label("Clear All Memories", systemImage: "sparkles")
                    .foregroundColor(.red)
            }
            .confirmationDialog(
                "Clear all memories?",
                isPresented: $vm.showClearMemoryConfirm,
                titleVisibility: .visible
            ) {
                Button("Clear Memories", role: .destructive) { vm.clearAllMemory() }
                Button("Cancel", role: .cancel) {}
            }
        } header: {
            Text("Privacy & Data")
        } footer: {
            Text("All data is stored locally on your device. Clearing memories means your cat will start fresh.")
        }
    }

    // MARK: - About

    private var aboutSection: some View {
        Section {
            HStack {
                Label("Version", systemImage: "info.circle")
                Spacer()
                Text("1.0.0")
                    .foregroundColor(.secondary)
            }
            HStack {
                Label("Built with", systemImage: "heart.fill")
                    .foregroundColor(CatTheme.Colors.accentFallback)
                Spacer()
                Text("SwiftUI + love")
                    .foregroundColor(.secondary)
            }
        } header: {
            Text("About")
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(SettingsViewModel())
}
