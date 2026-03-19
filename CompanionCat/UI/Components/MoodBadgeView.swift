import SwiftUI

struct MoodBadgeView: View {
    let mood: PetMood
    var compact: Bool = false

    var body: some View {
        HStack(spacing: 4) {
            Text(mood.emoji)
                .font(.system(size: compact ? 12 : 15))
            if !compact {
                Text(mood.displayName)
                    .font(CatTheme.Fonts.caption(12))
                    .foregroundColor(CatTheme.Colors.moodColor(for: mood))
            }
        }
        .padding(.horizontal, compact ? 8 : 10)
        .padding(.vertical, compact ? 4 : 5)
        .background(CatTheme.Colors.moodColor(for: mood).opacity(0.15))
        .clipShape(Capsule())
    }
}

struct BondProgressView: View {
    let bondScore: Int
    let bondLevel: BondLevel

    private var progress: Double {
        let levelMin: Int
        let levelMax: Int
        switch bondLevel {
        case .stranger:     levelMin = 0;   levelMax = 100
        case .familiar:     levelMin = 100; levelMax = 300
        case .attached:     levelMin = 300; levelMax = 600
        case .bonded:       levelMin = 600; levelMax = 850
        case .deeplyBonded: levelMin = 850; levelMax = 1000
        }
        return Double(bondScore - levelMin) / Double(levelMax - levelMin)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("Bond")
                    .font(CatTheme.Fonts.caption())
                    .foregroundColor(CatTheme.Colors.textSecondaryFallback)
                Spacer()
                Text(bondLevel.rawValue)
                    .font(CatTheme.Fonts.caption(12))
                    .foregroundColor(CatTheme.Colors.accentFallback)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .fill(CatTheme.Colors.accentFallback.opacity(0.15))
                        .frame(height: 6)

                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .fill(CatTheme.Colors.accentFallback)
                        .frame(width: geo.size.width * max(0, min(1, progress)), height: 6)
                        .animation(.spring(response: 0.5, dampingFraction: 0.7), value: bondScore)
                }
            }
            .frame(height: 6)
        }
    }
}
