import SwiftUI
import Combine
import Charts

// Sleep hours per day (Swift Charts). The last bar (today) is highlighted.
struct SleepBarChart: View {
    let days: [DaySleep]
    var chartHeight: CGFloat = 120

    var body: some View {
        Chart {
            ForEach(Array(days.enumerated()), id: \.offset) { index, day in
                BarMark(x: .value("Day", day.name), y: .value("Hours", day.hours))
                    .foregroundStyle(index == days.count - 1 ? Color.primaryPurple : Color.softLavender)
                    .cornerRadius(4)
            }
        }
        .chartYScale(domain: 0...9)
        .chartYAxis(.hidden)
        .chartXAxis {
            AxisMarks(values: labelValues) { value in
                AxisValueLabel {
                    if let name = value.as(String.self) {
                        Text(days.count <= 7 ? String(name.prefix(1)) : name)
                            .font(.caption)
                            .foregroundStyle(Color.secondaryText)
                    }
                }
            }
        }
        .frame(height: chartHeight + 24)
    }

    // Week: label every bar. Month: label one bar in seven.
    private var labelValues: [String] {
        if days.count <= 7 { return days.map(\.name) }
        return stride(from: 0, to: days.count, by: 7).map { days[$0].name }
    }
}
