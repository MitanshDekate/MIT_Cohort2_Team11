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
            BreatheView(onFinish: finish)
        case .hub(.yoga):
            YogaView()
        case .hub(.games):
            GamesView()
        case .yogaSession(let start):
            YogaSessionView(startIndex: start, onFinish: finish, onClose: { path = [.hub(.yoga)] })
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
    @EnvironmentObject var store: StressStore
    @EnvironmentObject var estimator: StressEstimator

    var body: some View {
        List {
            StressEstimateSection()

            Section {
                NavigationLink(value: StressRoute.hub(.breathe)) {
                    row("Breathe", "Guided breathing to slow your heart rate.", "wind", "2 min")
                }
                NavigationLink(value: StressRoute.hub(.games)) {
                    row("Calming games", "Gentle play with nothing to win.", "gamecontroller", "Any time")
                }
                NavigationLink(value: StressRoute.hub(.yoga)) {
                    row("Yoga", "Six easy poses, guided one at a time.", "figure.yoga", "3 min")
                }
            } header: {
                Text("Take a few minutes for yourself.")
            } footer: {
                Text(relaxationDisclaimer)
            }

            Section("Today") {
                LabeledContent("Calm time", value: "\(store.calmMinutes) min")
                LabeledContent("Sessions", value: "\(store.sessions)")
            }
        }
        .scrollContentBackground(.hidden)
        .background(Color.appBackground.ignoresSafeArea())
        .navigationTitle("Stress")
        // New stress estimate each time the tab opens, or on pull to refresh
        .task { await estimator.refresh() }
        .refreshable { await estimator.refresh() }
    }

    private func row(_ title: String, _ subtitle: String, _ symbol: String, _ tag: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .foregroundColor(.primaryPurple)
                .frame(width: 40, height: 40)
                .background(Color.lavenderTint)
                .clipShape(Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.headline).foregroundColor(.primaryText)
                Text(subtitle).font(.caption).foregroundColor(.secondaryText)
            }
            Spacer()
            Text(tag).font(.caption).foregroundColor(.secondaryText)
        }
        .padding(.vertical, 4)
    }
}
