import SwiftUI
import Combine

// Which list "View All" should open
enum MedListRoute: Hashable {
    case active, past
}

// Full list of medications (the Medication screen only shows the first few)
struct AllMedicationsView: View {
    let showActive: Bool
    @EnvironmentObject var store: MedicationStore

    var body: some View {
        let medications = showActive ? store.activeMedications : store.pastMedications

        ScrollView {
            VStack(spacing: 12) {
                ForEach(medications) { med in
                    NavigationLink(value: med.id) { MedicationRow(med: med) }
                        .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .background(Color.appBackground.ignoresSafeArea())
        .navigationTitle(showActive ? "Your Medications" : "Past Medications")
        .navigationBarTitleDisplayMode(.inline)
    }
}
