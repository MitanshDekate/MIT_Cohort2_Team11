import SwiftUI
import Combine

struct ZenSandView: View {
    let onFinish: (SessionResult) -> Void
    @State private var strokes: [[CGPoint]] = []
    @State private var isDrawing = false
    @State private var patterns = 0
    @State private var startTime = Date()
    @AppStorage("stressHaptics") private var haptics = true

    var body: some View {
        VStack(spacing: 14) {
            Text("Drag a finger to rake the sand.")
                .font(.subheadline).foregroundColor(.secondaryText)
                .frame(maxWidth: .infinity, alignment: .leading)

            Canvas { context, _ in
                for stroke in strokes {
                    var path = Path()
                    path.addLines(stroke)
                    context.stroke(path, with: .color(Color.primaryPurple.opacity(0.35)),
                                   style: StrokeStyle(lineWidth: 7, lineCap: .round, lineJoin: .round))
                    context.stroke(path.offsetBy(dx: -1.5, dy: -1.5), with: .color(.white.opacity(0.75)),
                                   style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                }
            }
            .background(RoundedRectangle(cornerRadius: 24).fill(Color.lavenderTint))
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .gesture(DragGesture(minimumDistance: 0)
                .onChanged { value in
                    if isDrawing {
                        strokes[strokes.count - 1].append(value.location)
                    } else {
                        strokes.append([value.location])
                        isDrawing = true
                    }
                }
                .onEnded { _ in
                    isDrawing = false
                    patterns += 1
                })

            Button { strokes = [] } label: {
                Text("Smooth the sand").frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .controlSize(.large)

            Button {
                onFinish(SessionResult(activity: "Zen sand", detailTitle: "Patterns", detailValue: "\(patterns)",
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
        .navigationTitle("Zen sand")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .sensoryFeedback(trigger: strokes.isEmpty) { _, _ in haptics ? .impact : nil }
    }
}
