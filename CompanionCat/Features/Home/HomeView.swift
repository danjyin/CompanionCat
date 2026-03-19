import SwiftUI

struct HomeView: View {
    @EnvironmentObject var vm: HomeViewModel
    @EnvironmentObject var router: AppRouter

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: CatTheme.Spacing.lg) {
                headerBar
                catScene
                if vm.showActionReaction || vm.showTapReaction {
                    reactionCard
                } else {
                    greetingCard
                }
                needsBars
                quickActionsRow
            }
            .padding(.horizontal, CatTheme.Spacing.md)
            .padding(.bottom, CatTheme.Spacing.xl)
        }
        .background(CatTheme.Colors.backgroundFallback.ignoresSafeArea())
        .onAppear { vm.onAppear() }
    }

    // MARK: - Header

    private var headerBar: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(catNameDisplay)
                    .font(CatTheme.Fonts.title())
                    .foregroundColor(CatTheme.Colors.textPrimaryFallback)
                Text("Your companion")
                    .font(CatTheme.Fonts.caption())
                    .foregroundColor(CatTheme.Colors.textSecondaryFallback)
            }
            Spacer()
            MoodBadgeView(mood: vm.petState.mood)
        }
        .padding(.top, CatTheme.Spacing.sm)
    }

    private var catNameDisplay: String {
        let profile = PersistenceService.shared.fetchOrCreateProfile()
        return profile.preferredCatName
    }

    // MARK: - Cat Scene

    private var catScene: some View {
        ZStack {
            // Room background
            RoundedRectangle(cornerRadius: CatTheme.Radius.large, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            CatTheme.Colors.moodColor(for: vm.petState.mood).opacity(0.12),
                            CatTheme.Colors.accentSoftFallback
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(height: 260)

            // Window decoration
            VStack {
                HStack {
                    windowDecoration
                    Spacer()
                }
                .padding([.top, .leading], 20)
                Spacer()
            }

            // Cat character
            CatAnimationView(mood: vm.petState.mood, size: 170)
                .onTapGesture { vm.handleCatTap() }
                .scaleEffect(vm.showTapReaction ? 1.05 : 1.0)
                .animation(.spring(response: 0.3, dampingFraction: 0.5), value: vm.showTapReaction)
        }
    }

    private var windowDecoration: some View {
        RoundedRectangle(cornerRadius: 8, style: .continuous)
            .fill(Color.white.opacity(0.5))
            .frame(width: 50, height: 60)
            .overlay(
                VStack(spacing: 3) {
                    Rectangle().fill(Color.white.opacity(0.6)).frame(height: 1)
                    HStack(spacing: 3) {
                        Rectangle().fill(Color.white.opacity(0.6)).frame(width: 1)
                        Spacer()
                    }
                }
                .padding(6)
            )
    }

    // MARK: - Greeting

    private var greetingCard: some View {
        Group {
            if vm.isLoadingGreeting {
                HStack {
                    ProgressView()
                        .tint(CatTheme.Colors.accentFallback)
                    Text("...")
                        .font(CatTheme.Fonts.body())
                        .foregroundColor(CatTheme.Colors.textSecondaryFallback)
                }
                .padding(CatTheme.Spacing.md)
                .frame(maxWidth: .infinity, alignment: .leading)
                .cardStyle()
            } else if !vm.greeting.isEmpty {
                HStack(alignment: .top, spacing: CatTheme.Spacing.sm) {
                    Text(vm.petState.mood.emoji)
                        .font(.system(size: 22))
                    Text(vm.greeting)
                        .font(CatTheme.Fonts.body())
                        .foregroundColor(CatTheme.Colors.textPrimaryFallback)
                        .italic()
                    Spacer()
                }
                .padding(CatTheme.Spacing.md)
                .cardStyle()
            }
        }
    }

    private var reactionCard: some View {
        let text = vm.showTapReaction ? vm.tapReaction : vm.lastActionReaction
        return HStack(alignment: .top, spacing: CatTheme.Spacing.sm) {
            Text(vm.petState.mood.emoji)
                .font(.system(size: 22))
            Text(text)
                .font(CatTheme.Fonts.body())
                .foregroundColor(CatTheme.Colors.textPrimaryFallback)
                .italic()
            Spacer()
        }
        .padding(CatTheme.Spacing.md)
        .background(CatTheme.Colors.moodColor(for: vm.petState.mood).opacity(0.12))
        .cardStyle()
        .transition(.opacity.combined(with: .move(edge: .top)))
    }

    // MARK: - Needs

    private var needsBars: some View {
        VStack(alignment: .leading, spacing: CatTheme.Spacing.sm) {
            Text("Needs")
                .font(CatTheme.Fonts.caption())
                .foregroundColor(CatTheme.Colors.textSecondaryFallback)
                .padding(.leading, 4)
            NeedsBarsView(petState: vm.petState)
            BondProgressView(bondScore: vm.petState.bondScore, bondLevel: vm.petState.bondLevel)
                .padding(CatTheme.Spacing.md)
                .cardStyle()
        }
    }

    // MARK: - Quick Actions

    private var quickActionsRow: some View {
        VStack(alignment: .leading, spacing: CatTheme.Spacing.sm) {
            Text("Quick Actions")
                .font(CatTheme.Fonts.caption())
                .foregroundColor(CatTheme.Colors.textSecondaryFallback)
                .padding(.leading, 4)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                quickActionButton(.feedMeal)
                quickActionButton(.playShort)
                quickActionButton(.brush)
                quickActionButton(.cleanLitter)
                quickActionButton(.pet)
                Button {
                    router.navigate(to: .chat)
                } label: {
                    actionButtonContent(icon: "bubble.left.fill", label: "Chat")
                }
            }
        }
    }

    private func quickActionButton(_ action: PetAction) -> some View {
        Button {
            Task { await vm.performQuickAction(action) }
        } label: {
            actionButtonContent(icon: action.icon, label: shortLabel(action))
        }
        .disabled(false)
    }

    private func actionButtonContent(icon: String, label: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(CatTheme.Colors.accentFallback)
                .frame(width: 44, height: 44)
                .background(CatTheme.Colors.accentSoftFallback)
                .clipShape(Circle())

            Text(label)
                .font(CatTheme.Fonts.caption(11))
                .foregroundColor(CatTheme.Colors.textSecondaryFallback)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, CatTheme.Spacing.sm)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: CatTheme.Radius.small, style: .continuous))
        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 2)
    }

    private func shortLabel(_ action: PetAction) -> String {
        switch action {
        case .feedMeal:    return "Feed"
        case .feedTreat:   return "Treat"
        case .playShort:   return "Play"
        case .playLong:    return "Long Play"
        case .brush:       return "Brush"
        case .trimNails:   return "Nails"
        case .cleanLitter: return "Litter"
        case .pet:         return "Pet"
        case .chat:        return "Chat"
        case .sleep:       return "Rest"
        }
    }
}

#Preview {
    HomeView()
        .environmentObject(HomeViewModel())
        .environmentObject(AppRouter())
}
