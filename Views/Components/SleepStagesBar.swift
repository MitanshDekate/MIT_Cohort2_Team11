import SwiftUI
import Combine
import Charts

// One bar split by sleep stage (Swift Charts) + legend underneath
struct SleepStagesBar: View {
    let stages: [SleepStage]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Chart(stages) { stage in
                BarMark(x: .value("Minutes", stage.minutes))
                    .foregroundStyle(by: .value("Stage", stage.name))
            }
            .chartForegroundStyleScale(domain: stages.map(\.name), range: stages.map(\.color))
            .chartXScale(domain: 0...stages.reduce(0) { $0 + $1.minutes })
            .chartXAxis(.hidden)
            .chartYAxis(.hidden)
            .chartLegend(.hidden)
            .chartPlotStyle { $0.frame(height: 10) }
            .frame(height: 10)
            .clipShape(Capsule())

            // Legend: first three on one row, the rest below
            HStack(spacing: 14) {
                ForEach(stages.prefix(3)) { legendItem($0) }
            }
            HStack(spacing: 14) {
                ForEach(stages.dropFirst(3)) { legendItem($0) }
            }
        }
    }

    private func legendItem(_ stage: SleepStage) -> some View {
        HStack(spacing: 6) {
            Circle().fill(stage.color).frame(width: 10, height: 10)
            Text("\(stage.name) \(stage.durationText)")
                .font(.footnote)
                .foregroundColor(.primaryText)
        }
    }
}
