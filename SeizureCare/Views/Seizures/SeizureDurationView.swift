import SwiftUI
import Combine

struct SeizureDurationView: View {
    @Binding var path: [LogStep]
    @EnvironmentObject var draft: SeizureDraft

    // Quick estimates: label and the seconds they set
    private let presets: [(label: String, seconds: Int)] = [
        ("<30s", 20), ("1–2m", 90), ("3–5m", 240), ("6–10m", 480), (">10m", 660)
    ]

    var body: some View {
        StepScaffold(step: 2, title: "Seizure Duration",
                     heading: "How long did it last?",
                     subtitle: "Drag the slider or choose an estimate",
                     onNext: { path.append(.during) }) {
            VStack(spacing: 40) {
                CircularSlider(seconds: $draft.durationSeconds)
                    .frame(width: 250, height: 250)
                    .padding(.top, 20)

                HStack(spacing: 8) {
                    ForEach(presets, id: \.label) { preset in
                        let isSelected = draft.durationSeconds == preset.seconds
                        Button { draft.durationSeconds = preset.seconds } label: {
                            Text(preset.label)
                                .font(.footnote)
                                .foregroundColor(isSelected ? .primaryPurple : .primaryText)
                                .frame(maxWidth: .infinity, minHeight: 44)   // touch target (HIG)
                                .background(isSelected ? Color.lavenderTint : Color.cardBackground)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                                .overlay(RoundedRectangle(cornerRadius: 8)
                                    .stroke(isSelected ? Color.primaryPurple : Color.softLavender,
                                            lineWidth: isSelected ? 1.5 : 1))
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity)
        }
    }
}

// Ring you can drag around. A full circle = 15 minutes.
struct CircularSlider: View {
    @Binding var seconds: Int
    private let maxSeconds = 900

    var body: some View {
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height)
            let progress = Double(seconds) / Double(maxSeconds)
            let angle = progress * 2 * .pi

            ZStack {
                Circle().stroke(Color.softLavender, lineWidth: 10)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(Color.primaryPurple, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .rotationEffect(.degrees(-90))

                // Knob
                Circle().fill(Color.white)
                    .overlay(Circle().stroke(Color.primaryPurple, lineWidth: 4))
                    .frame(width: 26, height: 26)
                    .offset(x: sin(angle) * size / 2, y: -cos(angle) * size / 2)

                VStack(spacing: 4) {
                    Text("DURATION").font(.caption).foregroundColor(.secondaryText)
                    Text(seconds.asDuration)
                        .font(.system(size: 34, weight: .semibold))
                        .foregroundColor(.primaryPurple)
                }
            }
            .frame(width: size, height: size)
            .contentShape(Circle())
            .gesture(DragGesture(minimumDistance: 0).onChanged { value in
                // Angle of the finger around the center, 0 at the top, clockwise
                let dx = value.location.x - size / 2
                let dy = value.location.y - size / 2
                var a = atan2(dx, -dy)
                if a < 0 { a += 2 * .pi }
                seconds = Int(a / (2 * .pi) * Double(maxSeconds)) / 5 * 5
            })
        }
    }
}
