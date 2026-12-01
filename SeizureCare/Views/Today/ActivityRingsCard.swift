import SwiftUI
import Combine

// Medication, sleep and stress as three rings (Swift Charts) with their values
struct ActivityRingsCard: View {
    @EnvironmentObject var medicationStore: MedicationStore
    @EnvironmentObject var feelingStore: FeelingStore

    var body: some View {
        let doses = medicationStore.dosesToday()
        let taken = doses.filter { $0.status == .taken }.count
        let night = SleepSampleData.night(for: Date())
        let stress = feelingStore.stressLevel

        HStack(spacing: 20) {
            ZStack {
                RingChart(progress: doses.isEmpty ? 0 : Double(taken) / Double(doses.count),
                          color: .primaryPurple, size: 150, thickness: 16)
                RingChart(progress: Double(night.totalMinutes) / 480,
                          color: .gradientPurple, size: 112, thickness: 16)
                RingChart(progress: stress?.progress ?? 0,
                          color: Color.lightPurple.opacity(0.6), size: 74, thickness: 16)
            }

            VStack(alignment: .leading, spacing: 14) {
                stat("Medication", .primaryPurple) {
                    HStack(alignment: .firstTextBaseline, spacing: 0) {
                        Text("\(taken)").font(.title2.bold())
                        Text("/\(doses.count) doses").font(.body).foregroundColor(.secondaryText)
                    }
                }
                stat("Sleep", .gradientPurple) {
                    Text(night.totalText).font(.title2.bold())
                }
                stat("Stress", .lightPurple) {
                    Text(stress?.text ?? "Not logged").font(.title2.bold())
                }
            }
            Spacer(minLength: 0)
        }
        .cardStyle()
    }

    private func stat<Value: View>(_ title: String, _ color: Color,
                                   @ViewBuilder value: () -> Value) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.subheadline.weight(.semibold)).foregroundColor(color)
            value().foregroundColor(.primaryText)
        }
    }
}
