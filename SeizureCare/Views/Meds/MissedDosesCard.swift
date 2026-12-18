import SwiftUI
import Combine
import Charts

// Infographic: how many doses were taken, skipped or missed in a chosen time frame
struct MissedDosesCard: View {
    @EnvironmentObject var store: MedicationStore
    @State private var frame: TimeFrame = .month

    var body: some View {
        let stats = store.stats(for: frame)
        let points = store.chartPoints(for: frame)

        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(frame.title).font(.headline).foregroundColor(.primaryText)
                Text(frame.rangeText).font(.caption).foregroundColor(.secondaryText)
            }

            Picker("Time frame", selection: $frame) {
                ForEach(TimeFrame.allCases) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)

            if points.isEmpty {
                Text("No doses in this period yet.")
                    .font(.subheadline).foregroundColor(.secondaryText)
                    .frame(maxWidth: .infinity, minHeight: 120)
            } else {
                Chart(points) { point in
                    BarMark(x: .value("Period", point.label), y: .value("Doses", point.count))
                        .foregroundStyle(by: .value("Status", point.status))
                }
                .chartForegroundStyleScale(domain: ["Taken", "Skipped", "Missed"],
                                           range: [Color.primaryPurple, Color.orange, Color.warningRed])
                .chartLegend(.hidden)
                .frame(height: 150)
            }

            HStack {
                statTile("Taken", stats.taken, .primaryPurple)
                statTile("Skipped", stats.skipped, .orange)
                statTile("Missed", stats.missed, .warningRed)
            }

        }
        .cardStyle()
    }

    private func statTile(_ title: String, _ value: Int, _ color: Color) -> some View {
        VStack(spacing: 2) {
            Text("\(value)").font(.title3.bold()).foregroundColor(color)
            HStack(spacing: 4) {
                Circle().fill(color).frame(width: 8, height: 8)
                Text(title).font(.caption).foregroundColor(.secondaryText)
            }
        }
        .frame(maxWidth: .infinity)
    }

}
