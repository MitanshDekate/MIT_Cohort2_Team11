import SwiftUI
import Combine

// One pose at a time with a countdown. Moves on by itself, or with the arrow buttons.
struct YogaSessionView: View {
    let startIndex: Int
    let onFinish: (SessionResult) -> Void
    let onClose: () -> Void

    @State private var index: Int
    @State private var secondsLeft: Int
    @State private var paused = false
    @State private var posesDone = 0
    @State private var finished = false
    @State private var startTime = Date()
    @State private var breathing = false
    @AppStorage("stressHaptics") private var haptics = true
    @AppStorage("stressAnimations") private var animations = true
    @Environment(\.accessibilityReduceMotion) private var systemReduceMotion

    private let poses = YogaData.poses
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    init(startIndex: Int, onFinish: @escaping (SessionResult) -> Void, onClose: @escaping () -> Void) {
        self.startIndex = startIndex
        self.onFinish = onFinish
        self.onClose = onClose
        _index = State(initialValue: startIndex)
        _secondsLeft = State(initialValue: YogaData.poses[startIndex].seconds)
    }

    private var animate: Bool { animations && !systemReduceMotion }
    private var timeText: String { String(format: "%d:%02d", max(secondsLeft, 0) / 60, max(secondsLeft, 0) % 60) }

    var body: some View {
        let pose = poses[index]

        ScrollView {
            VStack(spacing: 14) {
                VStack(spacing: 2) {
                    Text(pose.name).font(.title.bold()).foregroundColor(.primaryText)
                    Text(pose.sanskrit).font(.subheadline).foregroundColor(.secondaryText)
                    Text("Pose \(index + 1) of \(poses.count)").font(.caption).foregroundColor(.secondaryText)
                }

                ZStack {
                    Circle().fill(Color.lavenderTint)
                    Circle().stroke(Color.softLavender, lineWidth: 2)
                    Image(systemName: pose.symbol)
                        .font(.system(size: 90))
                        .foregroundColor(.primaryPurple)
                }
                .frame(width: 220, height: 220)
                .scaleEffect(animate && breathing ? 1.05 : 1)
                .padding(.vertical, 8)

                Text(pose.instruction)
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.primaryText)

                Text(timeText)
                    .font(.system(size: 34, weight: .semibold))
                    .monospacedDigit()
                    .foregroundColor(.primaryText)

                HStack(spacing: 28) {
                    Button { go(-1) } label: {
                        Image(systemName: "backward.fill").font(.title2).frame(width: 52, height: 52)
                    }
                    .accessibilityLabel("Previous pose")

                    Button { paused.toggle() } label: {
                        Image(systemName: paused ? "play.fill" : "pause.fill")
                            .font(.title2)
                            .frame(width: 60, height: 60)
                            .background(Color.lavenderTint)
                            .clipShape(Circle())
                    }
                    .accessibilityLabel(paused ? "Resume" : "Pause")

                    Button { go(1) } label: {
                        Image(systemName: "forward.fill").font(.title2).frame(width: 52, height: 52)
                    }
                    .accessibilityLabel("Next pose")
                }

                Toggle("Animations", isOn: $animations)
                    .padding(.horizontal, 4)

                Text(animate ? "Gentle motion guide · Full motion" : "Static pose guide · Reduced motion")
                    .font(.caption).foregroundColor(.secondaryText)
                Text(relaxationDisclaimer)
                    .font(.caption).foregroundColor(.secondaryText)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 20)
        }
        .background(Color.appBackground.ignoresSafeArea())
        .navigationTitle("Yoga Session")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .tabBar)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button { onClose() } label: { Image(systemName: "xmark") }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Toggle(isOn: $haptics) {
                    Label("Haptics", systemImage: "iphone.radiowaves.left.and.right")
                }
                .toggleStyle(.button)
            }
        }
        .sensoryFeedback(trigger: index) { _, _ in haptics ? .impact : nil }
        .onReceive(timer) { _ in tick() }
        .onAppear {
            withAnimation(.easeInOut(duration: 4).repeatForever(autoreverses: true)) { breathing = true }
        }
    }

    private func tick() {
        guard !paused, !finished else { return }
        secondsLeft -= 1
        if secondsLeft <= 0 { go(1) }
    }

    private func go(_ step: Int) {
        guard !finished else { return }
        if step > 0 { posesDone += 1 }
        let next = max(0, index + step)
        if next >= poses.count {
            finished = true
            onFinish(SessionResult(activity: "Yoga flow", detailTitle: "Poses",
                                   detailValue: "\(min(posesDone, poses.count)) of \(poses.count)",
                                   minutes: minutesSince(startTime), hub: .yoga, next: .games))
        } else {
            index = next
            secondsLeft = poses[next].seconds
        }
    }
}
