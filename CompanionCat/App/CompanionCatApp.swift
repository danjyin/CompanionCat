import SwiftUI
import SwiftData
import UserNotifications

@main
struct CompanionCatApp: App {
    @StateObject private var appRouter = AppRouter()

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            UserProfile.self,
            PetState.self,
            MemoryItem.self,
            ChatMessage.self,
            EventLog.self,
            ReminderPreference.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appRouter)
                .modelContainer(sharedModelContainer)
                .onAppear {
                    NotificationService.shared.requestAuthorization()
                }
        }
    }
}

struct ContentView: View {
    @EnvironmentObject var appRouter: AppRouter
    @Environment(\.modelContext) private var modelContext
    @StateObject private var homeVM = HomeViewModel()
    @StateObject private var chatVM = ChatViewModel()
    @StateObject private var careVM = CareViewModel()
    @StateObject private var memoryVM = MemoryViewModel()
    @StateObject private var settingsVM = SettingsViewModel()

    var body: some View {
        TabView(selection: $appRouter.selectedTab) {
            HomeView()
                .environmentObject(homeVM)
                .tabItem { Label("Home", systemImage: "house.fill") }
                .tag(AppTab.home)

            ChatView()
                .environmentObject(chatVM)
                .tabItem { Label("Chat", systemImage: "bubble.left.fill") }
                .tag(AppTab.chat)

            CareView()
                .environmentObject(careVM)
                .tabItem { Label("Care", systemImage: "heart.fill") }
                .tag(AppTab.care)

            MemoryView()
                .environmentObject(memoryVM)
                .tabItem { Label("Memory", systemImage: "sparkles") }
                .tag(AppTab.memory)

            SettingsView()
                .environmentObject(settingsVM)
                .tabItem { Label("Settings", systemImage: "gearshape.fill") }
                .tag(AppTab.settings)
        }
        .tint(CatTheme.Colors.accent)
        .onAppear {
            setupServices()
        }
    }

    private func setupServices() {
        PersistenceService.shared.configure(modelContext: modelContext)
        Task {
            await PetSimulationEngine.shared.refreshState(now: Date())
            homeVM.onAppear()
        }
    }
}
