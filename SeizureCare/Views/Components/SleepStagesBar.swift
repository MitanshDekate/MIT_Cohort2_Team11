import SwiftUI
import Combine
import Charts

// One stacked bar split by sleep stage. The legend is the chart's own legend.
struct SleepStagesBar: View {
    let stages: [SleepStage]

    // "REM 1h 35m": the legend shows the name and the time
    private func label(_ stage: SleepStage) -> String { "\(stage.name) \(stage.durationText)" }

    var body: some View {
        Chart(stages) { stage in
            BarMark(x: .value("Minutes", stage.minutes))
                .foregroundStyle(by: .value("Stage", label(stage)))
        }
        .chartForegroundStyleScale(domain: stages.map(label), range: stages.map(\.color))
        .chartXScale(domain: 0...stages.reduce(0) { $0 + $1.minutes })
        .chartXAxis(.hidden)
        .chartYAxis(.hidden)
        .chartLegend(position: .bottom, alignment: .leading, spacing: 12)
        .chartPlotStyle { $0.frame(height: 14) }
        .frame(height: 80)
    }
}
