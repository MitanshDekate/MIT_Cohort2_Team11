import SwiftUI
import Combine

struct Bubble: Identifiable {
    let id = UUID()
    let x: CGFloat
    let size: CGFloat
    let duration: Double
}

// A bubble that floats from the bottom of the stage to the top
struct BubbleView: View {
    let bubble: Bubble
    let stageHeight: CGFloat
    let onPop: () -> Void
    let onGone: () -> Void
    @State private var floating = false

    var body: some View {
        Button(action: onPop) {
            Circle()
                .fill(RadialGradient(colors: [.white.opacity(0.95), Color.lightPurple.opacity(0.5)],
                                     center: .topLeading, startRadius: 2, endRadius: bubble.size))
                .frame(width: bubble.size, height: bubble.size)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Bubble")
        .offset(x: bubble.x, y: floating ? -bubble.size : stageHeight)
        .onAppear { withAnimation(.linear(duration: bubble.duration)) { floating = true } }
        .task {
            try? await Task.sleep(for: .seconds(bubble.duration))
            onGone()
        }
    }
}

struct BubblesGameView: View {
    let onFinish: (SessionResult) -> Void
    @State private var bubbles: [Bubble] = []
    @State private var released = 0
    @State private var startTime = Date()
    @AppStorage("stressHaptics") private var haptics = true
    private let spawnTimer = Timer.publish(every: 0.8, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 14) {
            Text("Tap a bubble to let a worry go.")
                .font(.subheadline).foregroundColor(.secondaryText)
                .frame(maxWidth: .infinity, alignment: .leading)

            GeometryReader { geo in
                ZStack(alignment: .topLeading) {
                    RoundedRectangle(cornerRadius: 24).fill(Color.lavenderTint)
                    ForEach(bubbles) { bubble in
                        BubbleView(bubble: bubble, stageHeight: geo.size.height,
                                   onPop: { pop(bubble) },
                                   onGone: { bubbles.removeAll { $0.id == bubble.id } })
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 24))
                .onReceive(spawnTimer) { _ in addBubble(width: geo.size.width) }
            }

            Text("\(released) released").font(.subheadline).foregroundColor(.secondaryText)

            Button {
                onFinish(SessionResult(activity: "Pop bubbles", detailTitle: "Bubbles", detailValue: "\(released)",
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
        .navigationTitle("Pop bubbles")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .sensoryFeedback(trigger: released) { _, _ in haptics ? .impact : nil }
    }

    private func addBubble(width: CGFloat) {
        let size = CGFloat.random(in: 44...88)
        bubbles.append(Bubble(x: .random(in: 0...max(1, width - size)), size: size,
                              duration: .random(in: 6...11)))
    }

    private func pop(_ bubble: Bubble) {
        withAnimation { bubbles.removeAll { $0.id == bubble.id } }
        released += 1
    }
}
