import SwiftUI
import Combine
import Charts

// Sleep hours per day as a standard Swift Chart:
// bars, axes with grid lines, and a dashed average line. The last bar (today) is highlighted.
struct SleepBarChart: View {
    let days: [DaySleep]
    var chartHeight: CGFloat = 170

    private var average: Double {
        days.reduce(0) { $0 + $1.hours } / Double(max(days.count, 1))
    }

    private var averageText: String {
        let minutes = Int(average * 60)
        return "\(minutes / 60)h \(minutes % 60)m"
    }

    // Week: label every bar. Month: label one bar in seven.
    private var labelValues: [String] {
        if days.count <= 7 { return days.map(\.name) }
        return stride(from: 0, to: days.count, by: 7).map { days[$0].name }
    }

    var body: some View {
        Chart {
            ForEach(Array(days.enumerated()), id: \.offset) { index, day in
                BarMark(x: .value("Day", day.name), y: .value("Hours", day.hours))
                    .foregroundStyle(index == days.count - 1 ? Color.primaryPurple : Color.softLavender)
            }
            RuleMark(y: .value("Average", average))
                .lineStyle(StrokeStyle(lineWidth: 1, dash: [4]))
                .foregroundStyle(Color.secondaryText)
                .annotation(position: .top, alignment: .leading) {
                    Text("Avg \(averageText)").font(.caption2).foregroundStyle(Color.secondaryText)
                }
        }
        .chartYScale(domain: 0...10)
        .chartYAxis {
            AxisMarks(position: .leading, values: [0.0, 3.0, 6.0, 9.0]) { value in
                AxisGridLine()
                AxisValueLabel {
                    if let hours = value.as(Double.self) { Text("\(Int(hours))h") }
                }
            }
        }
        .chartXAxis { AxisMarks(values: labelValues) }
        .frame(height: chartHeight)
    }
}
