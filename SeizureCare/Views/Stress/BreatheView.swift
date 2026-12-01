import SwiftUI
import Combine

struct BreathePhase {
    let name: String
    let seconds: Int
}

struct BreathePattern {
    let name: String
    let phases: [BreathePhase]

    static let all = [
        BreathePattern(name: "Box", phases: [BreathePhase(name: "Inhale", seconds: 4), BreathePhase(name: "Hold", seconds: 4),
                                             BreathePhase(name: "Exhale", seconds: 4), BreathePhase(name: "Hold", seconds: 4)]),
        BreathePattern(name: "4-7-8", phases: [BreathePhase(name: "Inhale", seconds: 4), BreathePhase(name: "Hold", seconds: 7),
                                               BreathePhase(name: "Exhale", seconds: 8)]),
        BreathePattern(name: "Calm", phases: [BreathePhase(name: "Inhale", seconds: 5), BreathePhase(name: "Exhale", seconds: 5)])
    ]
}

struct BreatheView: View {
    let onFinish: (SessionResult) -> Void

    @State private var patternName = "Box"
    @State private var running = false
    @State private var phase = "Ready"
    @State private var scale: CGFloat = 1
    @State private var breaths = 0
    @State private var startTime = Date()
    @State private var task: Task<Void, Never>?
    @AppStorage("stressHaptics") private var haptics = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var pattern: BreathePattern {
        BreathePattern.all.first { $0.name == patternName } ?? BreathePattern.all[0]
    }

    var body: some View {
        VStack(spacing: 16) {
            Text("Follow the circle. Breathe in as it grows.")
                .font(.subheadline).foregroundColor(.secondaryText)
                .frame(maxWidth: .infinity, alignment: .leading)

            Picker("Pattern", selection: $patternName) {
                ForEach(BreathePattern.all, id: \.name) { Text($0.name).tag($0.name) }
            }
            .pickerStyle(.menu)
            .frame(maxWidth: .infinity, alignment: .leading)
            .disabled(running)

            ZStack {
                RoundedRectangle(cornerRadius: 24).fill(Color.lavenderTint)
                Circle().stroke(Color.primaryPurple.opacity(0.35), lineWidth: 1.5).frame(width: 220, height: 220)
                Circle()
                    .fill(RadialGradient(colors: [.white, .lightPurple, .primaryPurple],
                                         center: UnitPoint(x: 0.35, y: 0.3), startRadius: 4, endRadius: 80))
                    .frame(width: 120, height: 120)
                    .scaleEffect(scale)
                    .shadow(color: Color.primaryPurple.opacity(0.4), radius: 30)
                Text(phase)
                    .font(.title3.weight(.semibold))
                    .foregroundColor(.primaryText)
                    .frame(maxHeight: .infinity, alignment: .bottom)
                    .padding(.bottom, 20)
            }
            .frame(height: 320)

            Text("\(breaths) \(breaths == 1 ? "breath" : "breaths")")
                .font(.subheadline).foregroundColor(.secondaryText)

            Button(action: toggle) {
                Text(running ? "Finish" : "Start").frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            Spacer()
        }
        .padding(.horizontal, 20)
        .background(Color.appBackground.ignoresSafeArea())
        .navigationTitle("Breathe")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .sensoryFeedback(trigger: phase) { _, _ in haptics && running ? .impact : nil }
        .onDisappear { task?.cancel() }
    }

    private func toggle() {
        if running {
            running = false
            task?.cancel()
            onFinish(SessionResult(activity: "Breathing", detailTitle: "Breaths", detailValue: "\(breaths)",
                                   minutes: minutesSince(startTime), hub: .breathe, next: .yoga))
        } else {
            running = true
            startTime = Date()
            task = Task { await runBreathing() }
        }
    }

    // Goes through the phases of the chosen pattern until the user finishes
    private func runBreathing() async {
        var step = 0
        while !Task.isCancelled {
            let phases = pattern.phases
            let current = phases[step % phases.count]
            phase = current.name
            if current.name != "Hold" {
                let target: CGFloat = current.name == "Inhale" ? 1.9 : 1
                if reduceMotion {
                    scale = target
                } else {
                    withAnimation(.easeInOut(duration: Double(current.seconds))) { scale = target }
                }
            }
            if step % phases.count == phases.count - 1 { breaths += 1 }
            try? await Task.sleep(for: .seconds(current.seconds))
            step += 1
        }
    }
}
