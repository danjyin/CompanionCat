import SwiftUI

enum CatAnimationState: String, CaseIterable {
    case idleSit    = "idle_sit"
    case idleBlink  = "idle_blink"
    case walk       = "walk"
    case curlSleep  = "curl_sleep"
    case excited    = "excited"
    case sad        = "sad"
    case grooming   = "grooming"
    case eating     = "eating"
    case playful    = "playful"
}

/// A SwiftUI-native animated cat character using shapes and emoji composition.
/// Replace the body with a Rive/Lottie/SpriteKit view when real assets are ready.
struct CatAnimationView: View {
    let state: CatAnimationState
    let mood: PetMood
    var size: CGFloat = 180

    @State private var blinkOpacity: Double = 1.0
    @State private var bodyOffset: CGFloat = 0
    @State private var tailAngle: Double = 0
    @State private var earTwitch: Double = 0

    var body: some View {
        ZStack {
            catBody
        }
        .frame(width: size, height: size)
        .onAppear { startAnimations() }
        .onChange(of: state) { _, _ in startAnimations() }
    }

    // MARK: - Cat Body

    private var catBody: some View {
        ZStack {
            // Shadow
            Ellipse()
                .fill(Color.black.opacity(0.08))
                .frame(width: size * 0.65, height: size * 0.12)
                .offset(y: size * 0.42)

            // Body
            ZStack {
                // Main body oval
                Ellipse()
                    .fill(catBodyGradient)
                    .frame(width: size * 0.55, height: size * 0.50)
                    .offset(y: size * 0.15)

                // Tail
                tail

                // Head
                head

                // Paws
                paws
            }
            .offset(y: bodyOffset)
        }
    }

    private var catBodyGradient: LinearGradient {
        LinearGradient(
            colors: [moodColor.opacity(0.7), moodColor.opacity(0.5)],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    private var head: some View {
        ZStack {
            // Head circle
            Circle()
                .fill(moodColor.opacity(0.8))
                .frame(width: size * 0.48, height: size * 0.48)
                .offset(y: -size * 0.08)

            // Ears
            ears

            // Face
            face
        }
    }

    private var ears: some View {
        HStack(spacing: size * 0.28) {
            earShape.rotationEffect(.degrees(-earTwitch))
            earShape.rotationEffect(.degrees(earTwitch))
        }
        .offset(y: -size * 0.28)
    }

    private var earShape: some View {
        Triangle()
            .fill(moodColor)
            .frame(width: size * 0.16, height: size * 0.20)
            .overlay(
                Triangle()
                    .fill(Color.pink.opacity(0.4))
                    .frame(width: size * 0.09, height: size * 0.12)
                    .offset(y: size * 0.02)
            )
    }

    private var face: some View {
        VStack(spacing: size * 0.03) {
            // Eyes
            HStack(spacing: size * 0.14) {
                eyeView(isLeft: true)
                eyeView(isLeft: false)
            }
            .offset(y: -size * 0.06)

            // Nose
            Text("▾")
                .font(.system(size: size * 0.07))
                .foregroundColor(.pink.opacity(0.8))
                .offset(y: -size * 0.02)

            // Whiskers + mouth area
            whiskers
        }
        .offset(y: -size * 0.06)
    }

    private func eyeView(isLeft: Bool) -> some View {
        ZStack {
            Ellipse()
                .fill(eyeColor)
                .frame(width: size * 0.10, height: size * 0.12 * blinkOpacity)

            if state != .curlSleep {
                Circle()
                    .fill(Color.black)
                    .frame(width: size * 0.05, height: size * 0.05 * blinkOpacity)
            }
        }
    }

    private var whiskers: some View {
        HStack(spacing: size * 0.05) {
            VStack(spacing: size * 0.015) {
                whiskLine.rotationEffect(.degrees(10))
                whiskLine
                whiskLine.rotationEffect(.degrees(-10))
            }
            Spacer().frame(width: size * 0.02)
            VStack(spacing: size * 0.015) {
                whiskLine.rotationEffect(.degrees(-10))
                whiskLine
                whiskLine.rotationEffect(.degrees(10))
            }
        }
        .frame(width: size * 0.45)
    }

    private var whiskLine: some View {
        Rectangle()
            .fill(Color.white.opacity(0.6))
            .frame(width: size * 0.18, height: 1)
    }

    private var tail: some View {
        TailShape()
            .stroke(moodColor.opacity(0.6), lineWidth: size * 0.06)
            .frame(width: size * 0.25, height: size * 0.3)
            .rotationEffect(.degrees(tailAngle), anchor: .bottom)
            .offset(x: size * 0.3, y: size * 0.22)
    }

    private var paws: some View {
        HStack(spacing: size * 0.12) {
            pawView
            pawView
        }
        .offset(y: size * 0.36)
    }

    private var pawView: some View {
        Capsule()
            .fill(moodColor.opacity(0.7))
            .frame(width: size * 0.13, height: size * 0.09)
    }

    // MARK: - Colors

    private var moodColor: Color {
        CatTheme.Colors.moodColor(for: mood)
    }

    private var eyeColor: Color {
        switch mood {
        case .sleepy:  return Color.gray.opacity(0.6)
        case .playful: return Color.green.opacity(0.8)
        case .hungry:  return Color.orange.opacity(0.8)
        default:       return Color(red: 0.3, green: 0.6, blue: 0.4)
        }
    }

    // MARK: - Animations

    private func startAnimations() {
        stopAnimations()
        switch state {
        case .idleSit:
            animateIdle()
        case .curlSleep:
            animateSleep()
        case .excited, .affectionate:
            animateExcited()
        case .playful:
            animatePlayful()
        default:
            animateIdle()
        }
    }

    private func animateIdle() {
        // Gentle breathing
        withAnimation(.easeInOut(duration: 3.0).repeatForever(autoreverses: true)) {
            bodyOffset = -4
        }
        // Tail sway
        withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
            tailAngle = 15
        }
        // Occasional blink
        scheduleBlink()
    }

    private func animateSleep() {
        withAnimation(.easeInOut(duration: 4.0).repeatForever(autoreverses: true)) {
            bodyOffset = -2
            blinkOpacity = 0.05
        }
        withAnimation(.easeInOut(duration: 3.0).repeatForever(autoreverses: true)) {
            tailAngle = 5
        }
    }

    private func animateExcited() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.5).repeatForever(autoreverses: true)) {
            bodyOffset = -8
        }
        withAnimation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true)) {
            tailAngle = 30
            earTwitch = 8
        }
    }

    private func animatePlayful() {
        withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
            bodyOffset = -6
        }
        withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) {
            tailAngle = 25
        }
    }

    private func stopAnimations() {
        bodyOffset = 0
        tailAngle = 0
        earTwitch = 0
        blinkOpacity = 1.0
    }

    private func scheduleBlink() {
        let delay = Double.random(in: 2...6)
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            withAnimation(.easeInOut(duration: 0.1)) { blinkOpacity = 0.05 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                withAnimation(.easeInOut(duration: 0.1)) { blinkOpacity = 1.0 }
                scheduleBlink()
            }
        }
    }
}

// Extension to use mood-driven state in convenience init
extension CatAnimationView {
    init(mood: PetMood, size: CGFloat = 180) {
        self.init(state: mood.animationState, mood: mood, size: size)
    }
}

// MARK: - Custom Shapes

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

struct TailShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY),
            control: CGPoint(x: rect.minX, y: rect.midY)
        )
        return path
    }
}
