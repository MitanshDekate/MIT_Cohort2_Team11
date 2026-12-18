import SwiftUI
import Combine

struct Ripple: Identifiable {
    let id = UUID()
    let point: CGPoint
    let delay: Double
}

// A soft ring of water that spreads out and fades
struct RippleView: View {
    let ripple: Ripple
    let onGone: () -> Void
    @State private var spread = false

    var body: some View {
        Ellipse()
            .fill(.white.opacity(0.3))
            .frame(width: spread ? 300 : 24, height: spread ? 186 : 15)
            .opacity(spread ? 0 : 1)
            .position(ripple.point)
            .allowsHitTesting(false)
            .onAppear { withAnimation(.easeOut(duration: 3).delay(ripple.delay)) { spread = true } }
            .task {
                try? await Task.sleep(for: .seconds(4.2))
                onGone()
            }
    }
}

struct RipplePondView: View {
    let onFinish: (SessionResult) -> Void
    @State private var ripples: [Ripple] = []
    @State private var count = 0
    @State private var startTime = Date()
    @AppStorage("stressHaptics") private var haptics = true

    var body: some View {
        ZStack(alignment: .top) {
            pond.ignoresSafeArea()
            GameHint(text: "Tap the water")
        }
        .gameScreen("Ripple pond") {
            onFinish(SessionResult(activity: "Ripple pond", detailTitle: "Ripples", detailValue: "\(count)",
                                   minutes: minutesSince(startTime), hub: .games, next: .breathe))
        }
        .sensoryFeedback(trigger: count) { _, _ in haptics ? .impact : nil }
    }

    private var pond: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: 0xBFE9EE), Color(hex: 0x57ADC6)], startPoint: .top, endPoint: .bottom)
            ForEach(ripples) { ripple in
                RippleView(ripple: ripple) { ripples.removeAll { $0.id == ripple.id } }
            }
            // Fish, leaves and flowers
            GameScene(name: "pond-scene")
        }
        .contentShape(Rectangle())
        .gesture(SpatialTapGesture().onEnded { addRipples(at: $0.location) })
    }

    private func addRipples(at point: CGPoint) {
        // Only a few at a time, so the water stays calm
        if ripples.count >= 9 { ripples.removeFirst(3) }
        ripples += (0..<3).map { Ripple(point: point, delay: Double($0) * 0.5) }
        count += 1
    }
}

// A full-screen picture that lets taps through
struct GameScene: View {
    let name: String

    var body: some View {
        Color.clear
            .overlay { Image(name).resizable().scaledToFill() }
            .clipped()
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}
