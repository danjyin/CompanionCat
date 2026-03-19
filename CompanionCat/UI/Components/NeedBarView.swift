import SwiftUI

struct NeedBarView: View {
    let need: NeedType
    let value: Int   // 0–100

    private var fraction: Double { Double(value) / 100.0 }

    private var color: Color {
        switch need {
        case .hunger:    return CatTheme.Colors.hungerColor
        case .hygiene:   return CatTheme.Colors.hygieneColor
        case .attention: return CatTheme.Colors.attentionColor
        case .energy:    return CatTheme.Colors.energyColor
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Image(systemName: need.icon)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(color)
                Text(need.rawValue)
                    .font(CatTheme.Fonts.caption())
                    .foregroundColor(CatTheme.Colors.textSecondaryFallback)
                Spacer()
                Text("\(value)")
                    .font(CatTheme.Fonts.caption())
                    .foregroundColor(value < 30 ? .orange : CatTheme.Colors.textTertiaryFallback)
                    .monospacedDigit()
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .fill(color.opacity(0.15))
                        .frame(height: 6)

                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .fill(value < 30 ? Color.orange : color)
                        .frame(width: geo.size.width * fraction, height: 6)
                        .animation(.spring(response: 0.5, dampingFraction: 0.7), value: value)
                }
            }
            .frame(height: 6)
        }
    }
}

struct NeedsBarsView: View {
    let petState: PetState

    var body: some View {
        VStack(spacing: 10) {
            NeedBarView(need: .hunger,    value: petState.hunger)
            NeedBarView(need: .hygiene,   value: petState.hygiene)
            NeedBarView(need: .attention, value: petState.attention)
            NeedBarView(need: .energy,    value: petState.energy)
        }
        .padding(CatTheme.Spacing.md)
        .cardStyle()
    }
}

#Preview {
    NeedsBarsView(petState: PetState())
        .padding()
}
