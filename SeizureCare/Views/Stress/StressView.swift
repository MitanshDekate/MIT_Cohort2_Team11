import SwiftUI
import Combine

// Stress tab: home list of activities, and the screens they lead to
struct StressView: View {
    @EnvironmentObject var store: StressStore
    @State private var path: [StressRoute] = []

    var body: some View {
        NavigationStack(path: $path) {
            StressHomeView()
                .navigationDestination(for: StressRoute.self) { destination($0) }
        }
    }

    @ViewBuilder
    private func destination(_ route: StressRoute) -> some View {
        switch route {
        case .hub(.breathe):
            BreatheView()
        case .hub(.yoga):
            YogaView()
        case .hub(.games):
            GamesView()
        case .breathe(let name, let minutes):
            BreatheSessionView(pattern: BreathePattern.named(name), minutes: minutes, onFinish: finish)
        case .yogaFlow(let indices):
            YogaSessionView(poseIndices: indices, onFinish: finish, onClose: { path = [.hub(.yoga)] })
        case .game(let game):
            switch game {
            case .bubbles: BubblesGameView(onFinish: finish)
            case .colorByNumber: ColorByNumberView(onFinish: finish)
            case .ripplePond: RipplePondView(onFinish: finish)
            case .zenSand: ZenSandView(onFinish: finish)
            }
        case .complete(let result):
            SessionCompleteView(result: result) { path = [.hub($0)] }
        }
    }

    // Every activity ends here: count the session, then show Session Complete
    private func finish(_ result: SessionResult) {
        store.record(minutes: result.minutes)
        path = [.complete(result)]
    }
}

struct StressHomeView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                NavigationLink(value: StressRoute.hub(.yoga)) { yogaCard }
                    .buttonStyle(.plain)

                HStack(alignment: .top, spacing: 12) {
                    NavigationLink(value: StressRoute.hub(.breathe)) {
                        PictureCard(image: "stress-breathe", title: "Breathe", text: "Guided breaths\n2 min")
                    }
                    .buttonStyle(.plain)

                    NavigationLink(value: StressRoute.hub(.games)) {
                        PictureCard(image: "game-bubbles", title: "Calming games", text: "Nothing to win\nAny time")
                    }
                    .buttonStyle(.plain)
                }

                Text("These help you relax. They don\u{2019}t replace your medicine or your doctor\u{2019}s advice.")
                    .font(.footnote)
                    .foregroundColor(.secondaryText)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 12)
                    .padding(.top, 4)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
        .background(Color.appBackground.ignoresSafeArea())
        .navigationTitle("Stress")
        .navigationSubtitle("Take a few minutes for yourself")
    }

    // Big card at the top
    private var yogaCard: some View {
        VStack(spacing: 0) {
            StressPicture(name: "yoga-twist", height: 196)
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Yoga").font(.title3.weight(.semibold)).foregroundColor(.primaryText)
                    Text("Six easy poses, 3 min").font(.subheadline).foregroundColor(.secondaryText)
                }
                Spacer()
                Text("Start")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.horizontal, 22)
                    .frame(minHeight: 44)
                    .background(Color.primaryPurple)
                    .clipShape(Capsule())
            }
            .padding(.leading, 20)
            .padding(.trailing, 16)
            .padding(.vertical, 16)
        }
        .background(Color.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 40, style: .continuous))
        .contentShape(Rectangle())
    }
}

// A picture that fills its width at a fixed height
struct StressPicture: View {
    let name: String
    let height: CGFloat

    var body: some View {
        Color.clear
            .frame(height: height)
            .overlay { Image(name).resizable().scaledToFill() }
            .clipped()
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

// Small card with a picture on top, used on the Stress and Calming games screens
struct PictureCard: View {
    let image: String
    let title: String
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            StressPicture(name: image, height: 134)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.headline).foregroundColor(.primaryText)
                Text(text)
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
}
