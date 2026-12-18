import SwiftUI
import Combine

enum BreathePhase {
    case breatheIn(Int), hold(Int), breatheOut(Int)

    var name: String {
        switch self {
        case .breatheIn: return "Breathe in"
        case .hold: return "Hold"
        case .breatheOut: return "Breathe out"
        }
    }

    var seconds: Int {
        switch self {
        case .breatheIn(let seconds), .hold(let seconds), .breatheOut(let seconds): return seconds
        }
    }
}

enum BreatheArt {
    case flower, sun, circle, box
}

struct BreathePattern: Identifiable {
    let name: String
    let detail: String
    let art: BreatheArt
    let phases: [BreathePhase]
    var id: String { name }

    // Seconds of one full breath
    var cycle: Int { phases.reduce(0) { $0 + $1.seconds } }

    static let all = [
        BreathePattern(name: "Easy breath", detail: "In 3, out 3\nGood if you\u{2019}re new", art: .flower,
                       phases: [.breatheIn(3), .breatheOut(3)]),
        BreathePattern(name: "Even breath", detail: "In 4, out 4\nSlow and steady", art: .sun,
                       phases: [.breatheIn(4), .breatheOut(4)]),
        BreathePattern(name: "Long breath out", detail: "In 4, out 6\nTo wind down", art: .circle,
                       phases: [.breatheIn(4), .breatheOut(6)]),
        BreathePattern(name: "Box breathing", detail: "4 each, with holds\nAsk your doctor first", art: .box,
                       phases: [.breatheIn(4), .hold(4), .breatheOut(4), .hold(4)])
    ]

    static func named(_ name: String) -> BreathePattern {
        all.first { $0.name == name } ?? all[0]
    }

    // Where the breath is after `time` seconds
    func moment(at time: Double) -> BreatheMoment {
        let inCycle = time.truncatingRemainder(dividingBy: Double(cycle))
        var start = 0.0
        var open = 0.0   // 0 = breathed out, 1 = breathed in

        for (index, phase) in phases.enumerated() {
            let length = Double(phase.seconds)
            if inCycle < start + length || index == phases.count - 1 {
                let part = min(max((inCycle - start) / length, 0), 1)
                let smooth = part * part * (3 - 2 * part)   // starts and ends softly
                switch phase {
                case .breatheIn: open = smooth
                case .breatheOut: open = 1 - smooth
                case .hold: break
                }
                return BreatheMoment(phase: index, open: open, cyclePart: inCycle / Double(cycle))
            }
            switch phase {
            case .breatheIn: open = 1
            case .breatheOut: open = 0
            case .hold: break
            }
            start += length
        }
        return BreatheMoment(phase: 0, open: 0, cyclePart: 0)
    }
}

struct BreatheMoment {
    let phase: Int          // index in the pattern's phases
    let open: Double        // 0 = breathed out, 1 = breathed in
    let cyclePart: Double   // 0 to 1 through one full breath
}

// MARK: - Choose a breath

struct BreatheView: View {
    @State private var minutes = 2
    private let columns = [GridItem(.flexible(), spacing: 12, alignment: .top), GridItem(.flexible(), alignment: .top)]

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(BreathePattern.all) { pattern in
                        NavigationLink(value: StressRoute.breathe(pattern.name, minutes)) {
                            card(pattern)
                        }
                        .buttonStyle(.plain)
                    }
                }

                Picker("Length", selection: $minutes) {
                    ForEach([1, 2, 5], id: \.self) { Text("\($0) min").tag($0) }
                }
                .pickerStyle(.segmented)
                .controlSize(.large)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
        .background(Color.appBackground.ignoresSafeArea())
        .navigationTitle("Breathe")
        .navigationSubtitle("Keep it soft. Stop if you feel dizzy.")
    }

    private func card(_ pattern: BreathePattern) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            cardPicture(pattern.art)
                .frame(maxWidth: .infinity)
                .frame(height: 128)
                .clipped()
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(pattern.name).font(.headline).foregroundColor(.primaryText)
                Text(pattern.detail)
                    .font(.subheadline)
                    .foregroundColor(.secondaryText)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 16)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 36, style: .continuous))
        .contentShape(Rectangle())
    }

    @ViewBuilder
    private func cardPicture(_ art: BreatheArt) -> some View {
        switch art {
        case .flower: smallArt(art, top: 0xFFEAE6, bottom: 0xFFD9D2)
        case .sun: SunScene(open: 1)
        case .circle: smallArt(art, top: 0xE9E3FF, bottom: 0xD5C9FF)
        case .box: smallArt(art, top: 0xD8F3EA, bottom: 0xB5E5D5)
        }
    }

    private func smallArt(_ art: BreatheArt, top: UInt, bottom: UInt) -> some View {
        LinearGradient(colors: [Color(hex: top), Color(hex: bottom)], startPoint: .top, endPoint: .bottom)
            .overlay {
                BreatheArtView(art: art, open: 1, cyclePart: 0.25)
                    .scaleEffect(0.4)
                    .frame(width: 108, height: 108)
            }
    }
}

// MARK: - Breathing session

struct BreatheSessionView: View {
    let pattern: BreathePattern
    let minutes: Int
    let onFinish: (SessionResult) -> Void

    @State private var timeBefore = 0.0         // seconds done before the last pause
    @State private var runningSince: Date? = Date()
    @State private var isFinished = false
    @AppStorage("stressHaptics") private var haptics = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    // Ends on a full breath, so it can be a few seconds longer than the chosen minutes
    private var total: Double {
        let cycle = Double(pattern.cycle)
        return (Double(minutes * 60) / cycle).rounded(.up) * cycle
    }

    private func time(at date: Date) -> Double {
        let now = runningSince.map { max(0, date.timeIntervalSince($0)) } ?? 0
        return min(timeBefore + now, total)
    }

    var body: some View {
        VStack(spacing: 0) {
            TimelineView(.animation(minimumInterval: nil, paused: runningSince == nil)) { timeline in
                content(time: time(at: timeline.date))
            }

            Text("Keep it soft. Stop if you feel dizzy.")
                .font(.footnote)
                .foregroundColor(.secondaryText)
                .padding(.bottom, 16)

            HStack(spacing: 10) {
                Button(runningSince == nil ? "Resume" : "Pause", action: togglePause)
                    .buttonStyle(SessionButtonStyle(look: .soft))
                Button("Finish", action: finish)
                    .buttonStyle(SessionButtonStyle(look: .plain))
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { background.ignoresSafeArea() }
        .navigationTitle(pattern.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .keepsScreenOn()
        .task(id: runningSince) {
            // Ends by itself when the time is up
            guard runningSince != nil else { return }
            try? await Task.sleep(for: .seconds(total - timeBefore))
            if !Task.isCancelled { finish() }
        }
    }

    private func content(time: Double) -> some View {
        let moment = pattern.moment(at: time)
        let phase = pattern.phases[moment.phase]
        let left = Int((total - time).rounded(.up))

        return VStack(spacing: 0) {
            VStack(spacing: 0) {
                Text(String(format: "%d:%02d", left / 60, left % 60))
                    .font(.title.bold())
                    .monospacedDigit()
                    .foregroundColor(.primaryText)
                Text("left").font(.footnote).foregroundColor(.secondaryText)
            }
            .accessibilityElement(children: .combine)
            .padding(.top, 4)

            Spacer(minLength: 12)

            // With Reduce Motion on the picture stays still and the words guide the breath
            BreatheArtView(art: pattern.art, open: reduceMotion ? 1 : moment.open,
                           cyclePart: reduceMotion ? 0 : moment.cyclePart)
                .accessibilityHidden(true)

            Spacer(minLength: 12)

            Text(phase.name)
                .font(.title.bold())
                .foregroundColor(.primaryText)
            Text("\(phase.seconds) seconds")
                .font(.body)
                .foregroundColor(.secondaryText)
                .padding(.top, 2)

            Spacer(minLength: 12)
        }
        .sensoryFeedback(trigger: moment.phase) { _, _ in haptics ? .impact : nil }
        .onChange(of: moment.phase) {
            AccessibilityNotification.Announcement(phase.name).post()
        }
    }

    // Soft purple and pink at the top that fades into the app background
    private var background: some View {
        ZStack {
            Color.appBackground
            LinearGradient(colors: [Color(hex: 0xD2C6FF), Color(hex: 0xFFD2DE)], startPoint: .leading, endPoint: .trailing)
                .mask {
                    LinearGradient(stops: [.init(color: .black, location: 0), .init(color: .clear, location: 0.6)],
                                   startPoint: .top, endPoint: .bottom)
                }
        }
    }

    private func togglePause() {
        if runningSince == nil {
            runningSince = Date()
        } else {
            timeBefore = time(at: Date())
            runningSince = nil
        }
    }

    private func finish() {
        guard !isFinished else { return }
        isFinished = true
        let done = time(at: Date())
        let breaths = Int((done + 0.05) / Double(pattern.cycle))
        onFinish(SessionResult(activity: pattern.name, detailTitle: "Breaths", detailValue: "\(breaths)",
                               minutes: max(1, Int((done / 60).rounded())), hub: .breathe, next: .yoga))
    }
}

// MARK: - Pictures that breathe (270 x 270)

struct BreatheArtView: View {
    let art: BreatheArt
    let open: Double        // 0 = breathed out, 1 = breathed in
    let cyclePart: Double   // 0 to 1 through one full breath

    var body: some View {
        ZStack {
            switch art {
            case .flower: flower
            case .sun: SunScene(open: open).clipShape(Circle())
            case .circle: circle
            case .box: box
            }
        }
        .frame(width: 270, height: 270)
    }

    private var flower: some View {
        ZStack {
            Circle().fill(Color(hex: 0xFF8FA3).opacity(0.18))
            ZStack {
                petals(Color(hex: 0xF4849B), turn: 30)
                petals(Color(hex: 0xFFB0BF), turn: 0)
                Circle().fill(Color(hex: 0xFFC95C)).frame(width: 57, height: 57)
            }
            .scaleEffect(0.56 + 0.44 * open)
        }
    }

    private func petals(_ color: Color, turn: Double) -> some View {
        ForEach(0..<6, id: \.self) { index in
            Petal()
                .fill(color)
                .frame(width: 56, height: 117)
                .offset(y: -58.5)
                .rotationEffect(.degrees(Double(index) * 60 + turn))
        }
    }

    private var circle: some View {
        ZStack {
            Circle().fill(Color(hex: 0x7A5CF0).opacity(0.14))
            Circle().fill(Color(hex: 0x7A5CF0).opacity(0.22)).frame(width: 190 + 66 * open)
            Circle().fill(Color(hex: 0x6A4BE8)).frame(width: 126 + 98 * open)
        }
    }

    private var box: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color(hex: 0x4FB79A).opacity(0.4), lineWidth: 12)
                .frame(width: 196, height: 196)
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color(hex: 0x4FB79A))
                .frame(width: 84 + 54 * open, height: 84 + 54 * open)
            // Goes along one side in each part of the breath
            Circle()
                .fill(Color(hex: 0x1F8E6F))
                .stroke(.white, lineWidth: 4)
                .frame(width: 36, height: 36)
                .offset(dotOffset)
        }
    }

    private var dotOffset: CGSize {
        let side = min(max(cyclePart, 0), 0.9999) * 4
        let along = side.truncatingRemainder(dividingBy: 1) * 196
        switch Int(side) {
        case 0: return CGSize(width: -98 + along, height: -98)
        case 1: return CGSize(width: 98, height: -98 + along)
        case 2: return CGSize(width: 98 - along, height: 98)
        default: return CGSize(width: -98, height: 98 - along)
        }
    }
}

// One petal, with its base at the bottom
struct Petal: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addCurve(to: CGPoint(x: rect.midX, y: rect.minY),
                      control1: CGPoint(x: rect.minX - rect.width * 0.17, y: rect.height * 0.72),
                      control2: CGPoint(x: rect.minX - rect.width * 0.17, y: rect.height * 0.24))
        path.addCurve(to: CGPoint(x: rect.midX, y: rect.maxY),
                      control1: CGPoint(x: rect.maxX + rect.width * 0.17, y: rect.height * 0.24),
                      control2: CGPoint(x: rect.maxX + rect.width * 0.17, y: rect.height * 0.72))
        path.closeSubpath()
        return path
    }
}

// The sun comes up as you breathe in and goes down as you breathe out
struct SunScene: View {
    let open: Double

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let height = geo.size.height
            let sun = min(width, height) * 0.36

            ZStack {
                LinearGradient(colors: [Color(hex: 0xCDBFFF), Color(hex: 0xFFD6CF)], startPoint: .top, endPoint: .bottom)
                ZStack {
                    Circle().fill(.white.opacity(0.3)).frame(width: sun * 1.5, height: sun * 1.5)
                    Circle().fill(Color(hex: 0xFFBD59)).frame(width: sun, height: sun)
                }
                .position(x: width / 2, y: height * (0.72 - 0.37 * CGFloat(open)))
                GameHill(top: 0.66).fill(Color(hex: 0x9A86EE))
                GameHill(top: 0.82).fill(Color(hex: 0x7157DC))
            }
        }
    }
}
