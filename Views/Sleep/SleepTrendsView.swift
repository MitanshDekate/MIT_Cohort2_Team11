import SwiftUI
import Combine

struct SleepTrendsView: View {
    @State private var selectedRange = 7   // 7 or 30 days

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.appBackground.ignoresSafeArea()
            BottomWave()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    rangePicker
                    averageCard
                    TrendStatCard(icon: "bed.double", title: "Bedtime Consistency",
                                  value: "68%", unit: "on target",
                                  change: "12%", isUp: false)
                    TrendStatCard(icon: "moon.zzz", title: "Sleep Quality",
                                  value: "72%", unit: "core and deep sleep",
                                  change: "7%", isUp: true)
                }
                .padding(.horizontal, 20)
            }
        }
        .navigationTitle("Sleep Trends")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
    }

    // 7 days / 30 days toggle
    private var rangePicker: some View {
        HStack(spacing: 0) {
            ForEach([7, 30], id: \.self) { days in
                Button { selectedRange = days } label: {
                    Text("\(days) days")
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(.primaryText)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(selectedRange == days ? Color.white : Color.clear)
                        .clipShape(Capsule())
                }
            }
        }
        .padding(3)
        .background(Color.softLavender.opacity(0.6))
        .clipShape(Capsule())
    }

    private var averageCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Average Sleep", systemImage: "moon.zzz")
                .font(.headline).foregroundColor(.primaryText)
            Text(selectedRange == 7 ? SleepSampleData.weekAverage : SleepSampleData.monthAverage)
                .font(.title2.bold()).foregroundColor(.primaryText)
            SleepBarChart(days: selectedRange == 7 ? SleepSampleData.week : SleepSampleData.month,
                          chartHeight: 120)
                .padding(.top, 8)
        }
        .cardStyle()
    }
}

// Card with a big value and an up/down change badge
struct TrendStatCard: View {
    let icon: String
    let title: String
    let value: String
    let unit: String
    let change: String
    let isUp: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: icon)
                .font(.headline).foregroundColor(.primaryText)
            HStack(alignment: .bottom) {
                Text(value).font(.title.bold()).foregroundColor(.primaryText)
                Text(unit).font(.subheadline).foregroundColor(.secondaryText)
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Label(change, systemImage: isUp ? "arrow.up" : "arrow.down")
                        .font(.caption.bold())
                        .foregroundColor(isUp ? .green : .warningRed)
                        .padding(.horizontal, 10).padding(.vertical, 4)
                        .background(isUp ? Color.green.opacity(0.12) : Color.warningBackground)
                        .clipShape(Capsule())
                    Text("vs. last week").font(.caption2).foregroundColor(.secondaryText)
                }
            }
        }
        .cardStyle()
    }
}
