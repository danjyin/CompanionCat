import SwiftUI

struct CareView: View {
    @EnvironmentObject var vm: CareViewModel

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: CatTheme.Spacing.lg) {
                    if vm.showReaction {
                        reactionBanner
                            .transition(.opacity.combined(with: .move(edge: .top)))
                    }

                    catMiniView
                    needsSection
                    feedSection
                    playSection
                    groomSection
                    cleanSection
                    bondCard
                }
                .padding(.horizontal, CatTheme.Spacing.md)
                .padding(.bottom, CatTheme.Spacing.xl)
                .animation(.spring(response: 0.4), value: vm.showReaction)
            }
            .navigationTitle("Care")
            .navigationBarTitleDisplayMode(.large)
            .background(CatTheme.Colors.backgroundFallback.ignoresSafeArea())
            .onAppear { vm.onAppear() }
        }
    }

    // MARK: - Reaction

    private var reactionBanner: some View {
        HStack(spacing: CatTheme.Spacing.sm) {
            Text(vm.petState.mood.emoji)
                .font(.system(size: 24))
            Text(vm.reaction)
                .font(CatTheme.Fonts.body())
                .foregroundColor(CatTheme.Colors.textPrimaryFallback)
                .italic()
            Spacer()
        }
        .padding(CatTheme.Spacing.md)
        .background(CatTheme.Colors.moodColor(for: vm.petState.mood).opacity(0.12))
        .cardStyle()
    }

    // MARK: - Mini Cat

    private var catMiniView: some View {
        HStack(spacing: CatTheme.Spacing.md) {
            CatAnimationView(mood: vm.petState.mood, size: 80)

            VStack(alignment: .leading, spacing: 4) {
                MoodBadgeView(mood: vm.petState.mood)
                Text("Wellbeing: \(Int(vm.petState.overallWellbeing * 100))%")
                    .font(CatTheme.Fonts.caption())
                    .foregroundColor(CatTheme.Colors.textSecondaryFallback)
            }
            Spacer()
        }
        .padding(CatTheme.Spacing.md)
        .cardStyle()
    }

    // MARK: - Needs Section

    private var needsSection: some View {
        VStack(alignment: .leading, spacing: CatTheme.Spacing.sm) {
            sectionHeader("Needs Status")
            NeedsBarsView(petState: vm.petState)
        }
    }

    // MARK: - Feed Section

    private var feedSection: some View {
        VStack(alignment: .leading, spacing: CatTheme.Spacing.sm) {
            sectionHeader("Feed")
            HStack(spacing: CatTheme.Spacing.sm) {
                careActionButton(
                    action: .feedMeal,
                    subtitle: "Hunger +40",
                    color: CatTheme.Colors.hungerColor
                )
                careActionButton(
                    action: .feedTreat,
                    subtitle: "Hunger +15",
                    color: CatTheme.Colors.hungerColor
                )
            }
        }
    }

    // MARK: - Play Section

    private var playSection: some View {
        VStack(alignment: .leading, spacing: CatTheme.Spacing.sm) {
            sectionHeader("Play")
            HStack(spacing: CatTheme.Spacing.sm) {
                careActionButton(
                    action: .playShort,
                    subtitle: "Attention +20",
                    color: CatTheme.Colors.attentionColor
                )
                careActionButton(
                    action: .playLong,
                    subtitle: "Attention +35",
                    color: CatTheme.Colors.attentionColor
                )
            }
        }
    }

    // MARK: - Groom Section

    private var groomSection: some View {
        VStack(alignment: .leading, spacing: CatTheme.Spacing.sm) {
            sectionHeader("Groom")
            HStack(spacing: CatTheme.Spacing.sm) {
                careActionButton(
                    action: .brush,
                    subtitle: "Hygiene +20",
                    color: CatTheme.Colors.hygieneColor
                )
                careActionButton(
                    action: .trimNails,
                    subtitle: "Hygiene +15",
                    color: CatTheme.Colors.hygieneColor
                )
            }
        }
    }

    // MARK: - Clean Section

    private var cleanSection: some View {
        VStack(alignment: .leading, spacing: CatTheme.Spacing.sm) {
            sectionHeader("Clean")
            careActionButton(
                action: .cleanLitter,
                subtitle: "Hygiene +30",
                color: CatTheme.Colors.hygieneColor
            )
            .frame(maxWidth: .infinity)
        }
    }

    // MARK: - Bond Card

    private var bondCard: some View {
        VStack(alignment: .leading, spacing: CatTheme.Spacing.sm) {
            sectionHeader("Bond")
            VStack(spacing: CatTheme.Spacing.sm) {
                BondProgressView(bondScore: vm.petState.bondScore, bondLevel: vm.petState.bondLevel)
                HStack {
                    Text("Score: \(vm.petState.bondScore) / 1000")
                        .font(CatTheme.Fonts.caption())
                        .foregroundColor(CatTheme.Colors.textSecondaryFallback)
                    Spacer()
                    Text(vm.petState.bondLevel.rawValue)
                        .font(CatTheme.Fonts.caption())
                        .foregroundColor(CatTheme.Colors.accentFallback)
                }
            }
            .padding(CatTheme.Spacing.md)
            .cardStyle()
        }
    }

    // MARK: - Helpers

    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(CatTheme.Fonts.headline())
            .foregroundColor(CatTheme.Colors.textPrimaryFallback)
    }

    private func careActionButton(action: PetAction, subtitle: String, color: Color) -> some View {
        Button {
            Task { await vm.performAction(action) }
        } label: {
            VStack(spacing: 8) {
                Image(systemName: action.icon)
                    .font(.system(size: 22, weight: .medium))
                    .foregroundColor(color)
                    .frame(width: 48, height: 48)
                    .background(color.opacity(0.15))
                    .clipShape(Circle())

                Text(action.displayName)
                    .font(CatTheme.Fonts.caption(13))
                    .foregroundColor(CatTheme.Colors.textPrimaryFallback)

                Text(subtitle)
                    .font(CatTheme.Fonts.caption(11))
                    .foregroundColor(CatTheme.Colors.textSecondaryFallback)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, CatTheme.Spacing.md)
            .cardStyle()
        }
        .disabled(vm.isPerformingAction)
        .opacity(vm.isPerformingAction ? 0.6 : 1.0)
    }
}

#Preview {
    CareView()
        .environmentObject(CareViewModel())
}
