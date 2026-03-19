import SwiftUI

enum CatTheme {

    enum Colors {
        static let background     = Color("Background")
        static let surface        = Color("Surface")
        static let surfaceElevated = Color("SurfaceElevated")
        static let accent          = Color("Accent")
        static let accentSoft      = Color("AccentSoft")
        static let textPrimary     = Color("TextPrimary")
        static let textSecondary   = Color("TextSecondary")
        static let textTertiary    = Color("TextTertiary")

        // Need colors
        static let hungerColor    = Color(red: 0.96, green: 0.72, blue: 0.42)
        static let hygieneColor   = Color(red: 0.56, green: 0.84, blue: 0.78)
        static let attentionColor = Color(red: 0.96, green: 0.60, blue: 0.70)
        static let energyColor    = Color(red: 0.72, green: 0.62, blue: 0.92)

        // Mood colors
        static func moodColor(for mood: PetMood) -> Color {
            switch mood {
            case .content:      return Color(red: 0.56, green: 0.84, blue: 0.78)
            case .sleepy:       return Color(red: 0.72, green: 0.62, blue: 0.92)
            case .playful:      return Color(red: 0.96, green: 0.78, blue: 0.40)
            case .lonely:       return Color(red: 0.60, green: 0.72, blue: 0.92)
            case .hungry:       return Color(red: 0.96, green: 0.72, blue: 0.42)
            case .grumpy:       return Color(red: 0.84, green: 0.60, blue: 0.56)
            case .affectionate: return Color(red: 0.96, green: 0.60, blue: 0.70)
            case .anxious:      return Color(red: 0.82, green: 0.76, blue: 0.58)
            }
        }

        // Fallbacks for when asset catalog colors aren't set up
        static let backgroundFallback      = Color(red: 0.97, green: 0.96, blue: 0.95)
        static let surfaceFallback         = Color.white
        static let surfaceElevatedFallback = Color(red: 0.98, green: 0.97, blue: 0.96)
        static let accentFallback          = Color(red: 0.60, green: 0.44, blue: 0.82)
        static let accentSoftFallback      = Color(red: 0.60, green: 0.44, blue: 0.82).opacity(0.15)
        static let textPrimaryFallback     = Color(red: 0.15, green: 0.12, blue: 0.18)
        static let textSecondaryFallback   = Color(red: 0.45, green: 0.42, blue: 0.48)
        static let textTertiaryFallback    = Color(red: 0.65, green: 0.62, blue: 0.68)
    }

    enum Fonts {
        static func title(_ size: CGFloat = 22) -> Font { .system(size: size, weight: .semibold, design: .rounded) }
        static func headline(_ size: CGFloat = 17) -> Font { .system(size: size, weight: .medium, design: .rounded) }
        static func body(_ size: CGFloat = 15) -> Font { .system(size: size, weight: .regular, design: .rounded) }
        static func caption(_ size: CGFloat = 13) -> Font { .system(size: size, weight: .regular, design: .rounded) }
        static func mono(_ size: CGFloat = 13) -> Font { .system(size: size, weight: .regular, design: .monospaced) }
    }

    enum Radius {
        static let small: CGFloat  = 10
        static let medium: CGFloat = 16
        static let large: CGFloat  = 24
        static let xl: CGFloat     = 32
    }

    enum Spacing {
        static let xs: CGFloat  = 4
        static let sm: CGFloat  = 8
        static let md: CGFloat  = 16
        static let lg: CGFloat  = 24
        static let xl: CGFloat  = 32
        static let xxl: CGFloat = 48
    }

    enum Shadow {
        static let soft = ShadowStyle(color: Color.black.opacity(0.06), radius: 12, x: 0, y: 4)
        static let medium = ShadowStyle(color: Color.black.opacity(0.10), radius: 20, x: 0, y: 8)
    }

    struct ShadowStyle {
        let color: Color
        let radius: CGFloat
        let x: CGFloat
        let y: CGFloat
    }
}

// MARK: - View Extensions

extension View {
    func cardStyle(cornerRadius: CGFloat = CatTheme.Radius.medium) -> some View {
        self
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .shadow(color: Color.black.opacity(0.06), radius: 12, x: 0, y: 4)
    }

    func accentCard(cornerRadius: CGFloat = CatTheme.Radius.medium) -> some View {
        self
            .background(CatTheme.Colors.accentSoftFallback)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }
}
