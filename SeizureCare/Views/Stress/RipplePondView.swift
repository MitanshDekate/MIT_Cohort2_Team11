import SwiftUI
import Combine

struct Ripple: Identifiable {
    let id = UUID()
    let point: CGPoint
    let delay: Double
}

// A ring that spreads out and fades
struct RippleView: View {
    let ripple: Ripple
    let onGone: () -> Void
    @State private var spread = false

    var body: some View {
        Circle()
            .stroke(Color.primaryPurple.opacity(0.5), lineWidth: 2)
            .frame(width: 20, height: 20)
            .scaleEffect(spread ? 11 : 1)
            .opacity(spread ? 0 : 0.9)
            .position(ripple.point)
            .allowsHitTesting(false)
            .onAppear { withAnimation(.easeOut(duration: 2.4).delay(ripple.delay)) { spread = true } }
            .task {
                try? await Task.sleep(for: .seconds(3.2))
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
        VStack(spacing: 14) {
            Text("Tap the water.")
                .font(.subheadline).foregroundColor(.secondaryText)
                .frame(maxWidth: .infinity, alignment: .leading)

            ZStack {
                RoundedRectangle(cornerRadius: 24).fill(Color.lavenderTint)
                ForEach(ripples) { ripple in
                    RippleView(ripple: ripple) { ripples.removeAll { $0.id == ripple.id } }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .contentShape(Rectangle())
            .gesture(SpatialTapGesture().onEnded { tap in
                ripples += (0..<3).map { Ripple(point: tap.location, delay: Double($0) * 0.35) }
                count += 1
            })

            Text("\(count) \(count == 1 ? "ripple" : "ripples")").font(.subheadline).foregroundColor(.secondaryText)

            Button {
                onFinish(SessionResult(activity: "Ripple pond", detailTitle: "Ripples", detailValue: "\(count)",
                                       minutes: minutesSince(startTime), hub: .games, next: .breathe))
            } label: {
                Text("Finish").frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 8)
        .background(Color.appBackground.ignoresSafeArea())
        .navigationTitle("Ripple pond")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .sensoryFeedback(trigger: count) { _, _ in haptics ? .impact : nil }
    }
}
