import SwiftUI
import Combine

// Opened from the Medication card: missed-dose chart and today's doses
struct MedicationInsightsView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                MissedDosesCard()
                TodayDosesCard()
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .background(Color.appBackground.ignoresSafeArea())
        .navigationTitle("Medication")
        .navigationBarTitleDisplayMode(.inline)
    }
}
