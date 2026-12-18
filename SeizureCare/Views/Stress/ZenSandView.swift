import SwiftUI
import Combine

struct ZenSandView: View {
    let onFinish: (SessionResult) -> Void
    @State private var strokes: [[CGPoint]] = []
    @State private var isDrawing = false
    @State private var rakePoint: CGPoint?
    @State private var patterns = 0
    @State private var startTime = Date()
    @AppStorage("stressHaptics") private var haptics = true

    var body: some View {
        ZStack(alignment: .top) {
            sand.ignoresSafeArea()
            GameHint(text: "Drag your finger to draw")

            Button { strokes = [] } label: {
                Text("Smooth the sand").font(.headline).frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .buttonBorderShape(.capsule)
            .controlSize(.large)
            .padding(.horizontal, 16)
            .padding(.bottom, 12)
            .frame(maxHeight: .infinity, alignment: .bottom)
        }
        .gameScreen("Zen sand") {
            onFinish(SessionResult(activity: "Zen sand", detailTitle: "Patterns", detailValue: "\(patterns)",
                                   minutes: minutesSince(startTime), hub: .games, next: .breathe))
        }
        .sensoryFeedback(trigger: strokes.isEmpty) { _, _ in haptics ? .impact : nil }
    }

    private var sand: some View {
        GeometryReader { geo in
            let rake = rakePoint ?? CGPoint(x: geo.size.width * 0.66, y: geo.size.height * 0.72)

            ZStack {
                LinearGradient(colors: [Color(hex: 0xFCEBD0), Color(hex: 0xF1CF9D)], startPoint: .top, endPoint: .bottom)
                GameScene(name: "sand-waves")

                Canvas { context, _ in
                    for stroke in strokes {
                        var path = Path()
                        path.addLines(stroke)
                        context.stroke(path, with: .color(Color(hex: 0xDCAE70)),
                                       style: StrokeStyle(lineWidth: 15, lineCap: .round, lineJoin: .round))
                    }
                }

                GameScene(name: "sand-stones")

                // The rake follows the finger
                Image("sand-rake")
                    .resizable()
                    .frame(width: 135, height: 180)
                    .position(x: rake.x + 31, y: rake.y - 50)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0)
                .onChanged { value in
                    if isDrawing && !strokes.isEmpty {
                        strokes[strokes.count - 1].append(value.location)
                    } else {
                        strokes.append([value.location])
                        isDrawing = true
                    }
                    rakePoint = value.location
                }
                .onEnded { _ in
                    isDrawing = false
                    patterns += 1
                })
        }
    }
}
