import SwiftUI
import Combine

struct SleepHomeView: View {
    @State private var showCalendar = false
    @State private var pickedDate: Date?      // chosen in the calendar sheet
    @State private var selectedNight: Date?   // night being shown

    var body: some View {
        let night = SleepSampleData.night(for: Date())

        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Sync status
                HStack(spacing: 10) {
                    Image(systemName: "applewatch").foregroundColor(.primaryPurple)
                    VStack(alignment: .leading) {
                        Text("Synced from Apple Watch").foregroundColor(.primaryText)
                        Text("2 min ago").font(.subheadline).foregroundColor(.secondaryText)
                    }
                }

                lastNightCard(night)
                trendsCard
                insightsSection
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .background(Color.appBackground.ignoresSafeArea())
        .navigationTitle("Sleep")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                CalendarButton { showCalendar = true }
            }
        }
        // Open the night after the calendar sheet has closed
        .sheet(isPresented: $showCalendar, onDismiss: {
            if let pickedDate { selectedNight = pickedDate }
            pickedDate = nil
        }) {
            SleepCalendarSheet { pickedDate = $0 }
        }
        .navigationDestination(item: $selectedNight) { NightDetailView(date: $0) }
    }

    private func lastNightCard(_ night: SleepNight) -> some View {
        NavigationLink(destination: NightDetailView(date: Date())) {
            VStack(alignment: .leading, spacing: 12) {
                CardTitleRow(title: "Last Night")
                Text(night.totalText).font(.title.bold()).foregroundColor(.primaryText)
                SleepStagesBar(stages: night.stages)
            }
            .cardStyle()
        }
        .buttonStyle(.plain)
        .overlay(alignment: .topTrailing) {
            // Sits just to the left of the chevron
            StageInfoButton().padding(.top, 10).padding(.trailing, 52)
        }
    }

    private var trendsCard: some View {
        NavigationLink(destination: SleepTrendsView()) {
            VStack(alignment: .leading, spacing: 8) {
                CardTitleRow(title: "Sleep Trends")
                Text(SleepSampleData.weekAverage)
                    .font(.title2.bold()).foregroundColor(.primaryText)
                Text("Average sleep duration this week")
                    .font(.caption).foregroundColor(.secondaryText)
                SleepBarChart(days: SleepSampleData.week)
                    .padding(.top, 8)
            }
            .cardStyle()
        }
        .buttonStyle(.plain)
    }

    private var insightsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Insights").font(.headline).foregroundColor(.primaryText)
                Spacer()
                NavigationLink(destination: SleepInsightsView()) {
                    Text("View All >").font(.subheadline).foregroundColor(.primaryPurple)
                }
            }
            InsightRow(insight: SleepSampleData.insights[0])
        }
    }
}

// Card title with a glass chevron on the right
struct CardTitleRow: View {
    let title: String

    var body: some View {
        HStack {
            Text(title).font(.headline).foregroundColor(.primaryText)
            Spacer()
            GlassChevron(size: 32)
        }
    }
}
