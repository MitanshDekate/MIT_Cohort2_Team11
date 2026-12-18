import SwiftUI
import Combine

// Where the tappable cards on the Today screen lead
enum TodayRoute: Hashable {
    case medication, sleep
    case article(String)
}

struct TodayView: View {
    @EnvironmentObject var profile: ProfileStore
    @State private var path: [TodayRoute] = []
    @State private var showCalendar = false
    private var userName: String { profile.profile.firstName }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 { return "Good morning" }
        if hour < 17 { return "Good afternoon" }
        return "Good evening"
    }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(userName.isEmpty ? greeting : "\(greeting), \(userName)")
                        .font(.title.bold())
                        .foregroundColor(.primaryText)

                    MedicationSummaryCard { path.append(.medication) }

                    SelfCheckInCard()

                    HStack(alignment: .top, spacing: 12) {
                        NavigationLink(value: TodayRoute.sleep) { SleepStatCard() }
                            .buttonStyle(.plain)
                        QuickLogSeizureCard()
                    }
                    .fixedSize(horizontal: false, vertical: true)

                    InsightsSection()
                        .padding(.top, 8)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .background(Color.appBackground.ignoresSafeArea())
            .navigationTitle("Today")
            .navigationSubtitle(Date().text("EEEE, d MMMM"))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showCalendar = true } label: { Image(systemName: "calendar") }
                        .accessibilityLabel("Calendar")
                }
            }
            .sheet(isPresented: $showCalendar) { DayCalendarSheet() }
            .navigationDestination(for: TodayRoute.self) { route in
                switch route {
                case .medication: MedicationInsightsView()
                case .sleep: SleepView()
                case .article(let id): ArticleDetailView(articleID: id)
                }
            }
        }
    }
}
