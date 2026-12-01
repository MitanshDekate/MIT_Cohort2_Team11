import SwiftUI
import Combine
import Charts

// One ring of the Today activity rings (a donut made with Swift Charts)
struct RingChart: View {
    let progress: Double      // 0...1
    let color: Color
    let size: CGFloat
    let thickness: CGFloat

    var body: some View {
        let done = min(max(progress, 0), 1)
        Chart {
            SectorMark(angle: .value("Done", done), innerRadius: .ratio(1 - 2 * thickness / size))
                .foregroundStyle(color)
                .cornerRadius(thickness / 2)
            SectorMark(angle: .value("Left", 1 - done), innerRadius: .ratio(1 - 2 * thickness / size))
                .foregroundStyle(Color.lavenderTint)
        }
        .chartLegend(.hidden)
        .frame(width: size, height: size)
    }
}
