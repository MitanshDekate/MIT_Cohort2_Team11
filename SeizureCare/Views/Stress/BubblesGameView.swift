import SwiftUI
import Combine

struct Bubble: Identifiable {
    let id = UUID()
    let x: CGFloat         // 0 = left edge, 1 = right edge
    let size: CGFloat
    let duration: Double   // seconds from the bottom to the top
    let color: Color
    let start: Date

    static let colors = [Color(hex: 0xA98BF5), Color(hex: 0xFF9FB0), Color(hex: 0x7FC8F2),
                         Color(hex: 0xFFC46B), Color(hex: 0x7FD6BD)]

    // `age` is how long ago the bubble started to float
    static func random(age: Double = 0) -> Bubble {
        Bubble(x: .random(in: 0...1), size: .random(in: 48...130), duration: .random(in: 12...18),
               color: colors.randomElement() ?? .lightPurple, start: Date().addingTimeInterval(-age))
    }

    func isGone(at date: Date) -> Bool { date.timeIntervalSince(start) >= duration }

    // Center of the bubble at a moment in time
    func center(at date: Date, in stage: CGSize) -> CGPoint {
        let progress = date.timeIntervalSince(start) / duration
        return CGPoint(x: size / 2 + x * max(0, stage.width - size),
                       y: stage.height + size / 2 - progress * (stage.height + size))
    }
}

struct BubbleView: View {
    let bubble: Bubble

    var body: some View {
        ZStack {
            Circle().fill(bubble.color.opacity(0.5))
            Circle().strokeBorder(.white.opacity(0.9), lineWidth: 2.5)
            // Shine
            Circle()
                .trim(from: 0.54, to: 0.70)
                .stroke(.white, style: StrokeStyle(lineWidth: max(3, bubble.size * 0.05), lineCap: .round))
                .padding(bubble.size * 0.18)
        }
        .frame(width: bubble.size, height: bubble.size)
        .contentShape(Circle())
    }
}

struct BubblePop: Identifiable {
    let id = UUID()
    let point: CGPoint
}

// Soft lines that spread once and fade after a pop
struct BubblePopView: View {
    let pop: BubblePop
    let onGone: () -> Void
    @State private var spread = false

    var body: some View {
        ZStack {
            ForEach(0..<8, id: \.self) { line in
                Capsule()
                    .fill(Color.lightPurple)
                    .frame(width: 5, height: 17)
                    .offset(y: spread ? -50 : -26)
                    .rotationEffect(.degrees(Double(line) * 45))
            }
        }
        .opacity(spread ? 0 : 0.7)
        .position(pop.point)
        .allowsHitTesting(false)
        .onAppear { withAnimation(.easeOut(duration: 0.8)) { spread = true } }
        .task {
            try? await Task.sleep(for: .seconds(0.9))
            onGone()
        }
    }
}

struct BubblesGameView: View {
    let onFinish: (SessionResult) -> Void
    @State private var bubbles: [Bubble] = (0..<8).map { Bubble.random(age: Double($0) * 1.4) }
    @State private var pops: [BubblePop] = []
    @State private var released = 0
    @State private var startTime = Date()
    @AppStorage("stressHaptics") private var haptics = true
    private let spawnTimer = Timer.publish(every: 1.5, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack(alignment: .top) {
            stage.ignoresSafeArea()
            GameHint(text: "Tap a bubble to pop it")
        }
        .gameScreen("Pop bubbles") {
            onFinish(SessionResult(activity: "Pop bubbles", detailTitle: "Bubbles", detailValue: "\(released)",
                                   minutes: minutesSince(startTime), hub: .games, next: .breathe))
        }
        .onReceive(spawnTimer) { _ in addBubble() }
        .sensoryFeedback(trigger: released) { _, _ in haptics ? .impact : nil }
    }

    private var stage: some View {
        GeometryReader { geo in
            ZStack {
                LinearGradient(colors: [Color(hex: 0xCFE6FF), Color(hex: 0xEADCFF)], startPoint: .top, endPoint: .bottom)
                GameHill(top: 0.84).fill(Color(hex: 0xCDBBF8))
                GameHill(top: 0.91).fill(Color(hex: 0xB39CF2))

                // Moves the bubbles on every frame, so a tap always lands where the bubble is
                TimelineView(.animation) { timeline in
                    ZStack {
                        ForEach(bubbles) { bubble in
                            Button { pop(bubble, in: geo.size) } label: { BubbleView(bubble: bubble) }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Bubble")
                                .position(bubble.center(at: timeline.date, in: geo.size))
                        }
                    }
                }

                ForEach(pops) { pop in
                    BubblePopView(pop: pop) { pops.removeAll { $0.id == pop.id } }
                }
            }
        }
    }

    private func addBubble() {
        bubbles.removeAll { $0.isGone(at: Date()) }
        bubbles.append(.random())
    }

    private func pop(_ bubble: Bubble, in stage: CGSize) {
        pops.append(BubblePop(point: bubble.center(at: Date(), in: stage)))
        bubbles.removeAll { $0.id == bubble.id }
        released += 1
    }
}

// Soft hill at the bottom of the screen. `top` is where it starts, as a part of the height.
struct GameHill: Shape {
    let top: CGFloat

    func path(in rect: CGRect) -> Path {
        let y = rect.height * top
        var path = Path()
        path.move(to: CGPoint(x: 0, y: y))
        path.addCurve(to: CGPoint(x: rect.width, y: y - 26),
                      control1: CGPoint(x: rect.width * 0.3, y: y - 44),
                      control2: CGPoint(x: rect.width * 0.6, y: y + 26))
        path.addLine(to: CGPoint(x: rect.width, y: rect.height))
        path.addLine(to: CGPoint(x: 0, y: rect.height))
        path.closeSubpath()
        return path
    }
}
