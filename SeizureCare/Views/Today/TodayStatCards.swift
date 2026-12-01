import SwiftUI
import Combine
import Charts

// Card with an icon, a big value, a caption and a chart
struct StatCard<Content: View>: View {
    let icon: String
    let title: String
    let value: String
    let caption: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Label {
                Text(title).foregroundColor(.secondaryText)
            } icon: {
                Image(systemName: icon).foregroundColor(.primaryPurple)
            }
            .font(.subheadline)

            Text(value).font(.title.bold()).foregroundColor(.primaryText)
            Text(caption).font(.caption).foregroundColor(.secondaryText)
            content.padding(.top, 8)
        }
        .cardStyle()
    }
}

// Share of doses taken in the last 7 days
struct MedicationStatCard: View {
    @EnvironmentObject var medicationStore: MedicationStore

    var body: some View {
        let days = medicationStore.adherence(lastDays: 7)
        let taken = days.reduce(0) { $0 + $1.taken }
        let total = days.reduce(0) { $0 + $1.total }

        StatCard(icon: "pills", title: "Medication",
                 value: total == 0 ? "–" : "\(taken * 100 / total)%",
                 caption: "Doses taken · 7 days") {
            Chart(days) { day in
                BarMark(x: .value("Day", day.name), yStart: .value("Start", 0), yEnd: .value("All", 1))
                    .foregroundStyle(Color.lavenderTint)
                    .cornerRadius(6)
                BarMark(x: .value("Day", day.name), yStart: .value("Start", 0), yEnd: .value("Taken", day.fraction))
                    .foregroundStyle(Color.primaryPurple)
                    .cornerRadius(6)
            }
            .chartYScale(domain: 0...1)
            .chartYAxis(.hidden)
            .chartXAxis {
                AxisMarks { value in
                    AxisValueLabel {
                        if let name = value.as(String.self) { Text(String(name.prefix(1))) }
                    }
                }
            }
            .frame(height: 110)
        }
    }
}

// Average sleep over the last 7 days
struct SleepStatCard: View {
    var body: some View {
        let days = SleepSampleData.recent(days: 7)
        let average = days.reduce(0) { $0 + $1.hours } / Double(days.count)

        StatCard(icon: "moon.zzz", title: "Sleep",
                 value: SleepSampleData.weekAverage,
                 caption: "Average · 7 days") {
            Chart {
                ForEach(days) { day in
                    BarMark(x: .value("Day", day.name), yStart: .value("Start", 0), yEnd: .value("Goal", 10))
                        .foregroundStyle(Color.lavenderTint)
                        .cornerRadius(6)
                    BarMark(x: .value("Day", day.name), yStart: .value("Start", 0), yEnd: .value("Hours", day.hours))
                        .foregroundStyle(Color.gradientPurple)
                        .cornerRadius(6)
                }
                RuleMark(y: .value("Average", average))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [3]))
                    .foregroundStyle(Color.secondaryText)
            }
            .chartYScale(domain: 0...10)
            .chartYAxis(.hidden)
            .chartXAxis {
                AxisMarks { value in
                    AxisValueLabel {
                        if let name = value.as(String.self) { Text(String(name.prefix(1))) }
                    }
                }
            }
            .frame(height: 110)
        }
    }
}
