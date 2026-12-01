import SwiftUI
import Combine

struct TodayView: View {
    private let userName = "Mitansh"

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 { return "Good morning" }
        if hour < 17 { return "Good afternoon" }
        return "Good evening"
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("\(greeting), \(userName)")
                        .font(.title.bold())
                        .foregroundColor(.primaryText)

                    ActivityRingsCard()
                    SelfCheckInCard()
                    HStack(alignment: .top, spacing: 12) {
                        MedicationStatCard()
                        SleepStatCard()
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .background(Color.appBackground.ignoresSafeArea())
            .navigationTitle("Today")
            .navigationSubtitle(Date().text("EEEE, d MMMM"))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Text(String(userName.prefix(1)))
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(width: 36, height: 36)
                        .background(Color.primaryPurple)
                        .clipShape(Circle())
                }
            }
        }
    }
}
