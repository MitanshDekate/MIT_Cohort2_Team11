import SwiftUI
import Combine

struct SleepInsightsView: View {
    var body: some View {
        ZStack(alignment: .bottom) {
            Color.appBackground.ignoresSafeArea()
            BottomWave()

            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Based on your Apple Watch Data")
                        .font(.headline).foregroundColor(.primaryText)
                        .padding(.top, 8)

                    ForEach(SleepSampleData.insights) { InsightRow(insight: $0) }
                }
                .padding(.horizontal, 20)
            }
        }
        .navigationTitle("Insights")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
    }
}
