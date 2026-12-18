import SwiftUI
import Combine
import AVFoundation
import UIKit

// One pose at a time with a video and a countdown. Moves on by itself, or with the Next button.
struct YogaSessionView: View {
    let onFinish: (SessionResult) -> Void
    let onClose: () -> Void

    @State private var index: Int
    @State private var secondsLeft: Int
    @State private var paused = false
    @State private var posesDone = 0
    @State private var finished = false
    @State private var startTime = Date()
    @AppStorage("stressHaptics") private var haptics = true
    @AppStorage("stressAnimations") private var animations = true
    @Environment(\.accessibilityReduceMotion) private var systemReduceMotion

    private let poses: [YogaPose]
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    // `poseIndices` are the poses to play, in order (they point into YogaData.poses)
    init(poseIndices: [Int], onFinish: @escaping (SessionResult) -> Void, onClose: @escaping () -> Void) {
        let selected = poseIndices.map { YogaData.poses[$0] }
        self.poses = selected
        self.onFinish = onFinish
        self.onClose = onClose
        _index = State(initialValue: 0)
        _secondsLeft = State(initialValue: selected[0].seconds)
    }

    private var animate: Bool { animations && !systemReduceMotion }
    private var isLast: Bool { index == poses.count - 1 }
    private var timeText: String { String(format: "%d:%02d", max(secondsLeft, 0) / 60, max(secondsLeft, 0) % 60) }

    var body: some View {
        GeometryReader { geo in
            VStack(spacing: 0) {
                PoseMedia(pose: poses[index], showsVideo: animate, isPlaying: !paused && !finished)
                    .frame(width: geo.size.width, height: min(geo.size.width, geo.size.height * 0.48))

                sheet
                    .background(Color.appBackground)
                    .clipShape(UnevenRoundedRectangle(topLeadingRadius: 36, topTrailingRadius: 36, style: .continuous))
                    .padding(.top, -36)
            }
        }
        .ignoresSafeArea(edges: .top)
        .background(Color.appBackground.ignoresSafeArea())
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .tabBar)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button { onClose() } label: { Image(systemName: "chevron.left") }
                    .accessibilityLabel("Back")
            }
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button("Previous pose", systemImage: "backward.fill") { go(-1) }
                        .disabled(index == 0)
                    Toggle("Play videos", isOn: $animations)
                    Toggle("Haptics", isOn: $haptics)
                } label: {
                    Image(systemName: "ellipsis")
                }
                .accessibilityLabel("More")
            }
        }
        .sensoryFeedback(trigger: index) { _, _ in haptics ? .impact : nil }
        .onReceive(timer) { _ in tick() }
        .keepsScreenOn()
    }

    // White area under the video
    private var sheet: some View {
        let pose = poses[index]

        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                progressBars
                    .padding(.bottom, 18)

                Text("Pose \(index + 1) of \(poses.count)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.primaryPurple)
                Text(pose.name)
                    .font(.title.bold())
                    .foregroundColor(.primaryText)
                    .padding(.top, 2)
                    .accessibilityAddTraits(.isHeader)
                Text(pose.sanskrit)
                    .font(.footnote)
                    .foregroundColor(.secondaryText)
                Text(pose.instruction)
                    .font(.body)
                    .foregroundColor(.primaryText)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 6)

                VStack(spacing: 0) {
                    Text(timeText)
                        .font(.system(size: 50, weight: .bold))
                        .monospacedDigit()
                        .foregroundColor(.primaryText)
                    Text("left").font(.footnote).foregroundColor(.secondaryText)
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .combine)
                .padding(.vertical, 16)

                HStack(spacing: 10) {
                    Button(paused ? "Resume" : "Pause") { paused.toggle() }
                        .buttonStyle(SessionButtonStyle(look: .strong))
                    Button(isLast ? "Finish" : "Next") { go(1) }
                        .buttonStyle(SessionButtonStyle(look: .plain))
                        .frame(width: 124)
                }

                Text("Go slowly. Stop if you feel dizzy or it hurts.")
                    .font(.footnote)
                    .foregroundColor(.secondaryText)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 18)
            }
            .padding(.horizontal, 20)
            .padding(.top, 24)
            .padding(.bottom, 16)
        }
        .scrollBounceBehavior(.basedOnSize)
    }

    // One bar for each pose
    private var progressBars: some View {
        HStack(spacing: 8) {
            ForEach(poses.indices, id: \.self) { position in
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.softLavender)
                        Capsule().fill(Color.primaryPurple)
                            .frame(width: geo.size.width * progress(position))
                    }
                }
                .frame(height: 7)
            }
        }
        .animation(.linear(duration: 1), value: secondsLeft)
        .accessibilityHidden(true)
    }

    // How much of a pose is done, from 0 to 1
    private func progress(_ position: Int) -> CGFloat {
        if position < index { return 1 }
        if position > index { return 0 }
        return 1 - CGFloat(max(secondsLeft, 0)) / CGFloat(poses[position].seconds)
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

// The video of a pose. Shows the drawn picture when there is no video, or when motion is off.
struct PoseMedia: View {
    let pose: YogaPose
    let showsVideo: Bool
    let isPlaying: Bool
    @Environment(\.scenePhase) private var scenePhase

    private var videoURL: URL? { Bundle.main.url(forResource: pose.image, withExtension: "mp4") }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {
                Color(hex: 0xDEDAD3)
                if showsVideo, let videoURL {
                    LoopingVideo(url: videoURL, isPlaying: isPlaying && scenePhase == .active)
                        .frame(width: geo.size.width, height: geo.size.width)
                        .id(pose.id)   // a new pose starts its own video
                } else {
                    Image(pose.image + "-large")
                        .resizable()
                        .frame(width: geo.size.width, height: geo.size.width)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .bottom)
            .clipped()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(pose.name) guide")
        .accessibilityAddTraits(.isImage)
    }
}

// Plays a video again and again, without sound
struct LoopingVideo: UIViewRepresentable {
    let url: URL
    let isPlaying: Bool

    func makeUIView(context: Context) -> LoopingVideoView {
        LoopingVideoView(url: url)
    }

    func updateUIView(_ view: LoopingVideoView, context: Context) {
        if isPlaying { view.player.play() } else { view.player.pause() }
    }

    static func dismantleUIView(_ view: LoopingVideoView, coordinator: ()) {
        view.player.pause()
    }
}

final class LoopingVideoView: UIView {
    let player = AVQueuePlayer()
    private var looper: AVPlayerLooper?

    override class var layerClass: AnyClass { AVPlayerLayer.self }

    init(url: URL) {
        super.init(frame: .zero)
        isUserInteractionEnabled = false
        player.isMuted = true
        looper = AVPlayerLooper(player: player, templateItem: AVPlayerItem(url: url))
        if let playerLayer = layer as? AVPlayerLayer {
            playerLayer.player = player
            playerLayer.videoGravity = .resizeAspectFill
        }
    }

    required init?(coder: NSCoder) { nil }
}

// Big rounded buttons of the yoga and breathing sessions
struct SessionButtonStyle: ButtonStyle {
    enum Look { case strong, soft, plain }
    let look: Look

    private var fill: Color {
        switch look {
        case .strong: return .primaryPurple
        case .soft: return .softLavender
        case .plain: return .cardBackground
        }
    }

    private var textColor: Color {
        switch look {
        case .strong: return .white
        case .soft: return .primaryPurple
        case .plain: return .primaryText
        }
    }

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundColor(textColor)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(fill)
            .clipShape(Capsule())
            .contentShape(Capsule())
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

extension View {
    // The phone does not lock while a guided session is open
    func keepsScreenOn() -> some View {
        self
            .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
            .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
    }
}
