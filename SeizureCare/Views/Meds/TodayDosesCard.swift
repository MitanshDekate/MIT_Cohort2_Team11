import SwiftUI
import Combine

// Today's doses for all medications, with logging
struct TodayDosesCard: View {
    @EnvironmentObject var store: MedicationStore

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Today's Doses").font(.headline).foregroundColor(.primaryText)

            let doses = store.dosesToday()
            if doses.isEmpty {
                Text("No doses scheduled today.")
                    .font(.subheadline).foregroundColor(.secondaryText)
            } else {
                ForEach(doses) { dose in
                    DoseRow(dose: dose, showName: true) { status in store.log(dose, as: status) }
                    if dose.id != doses.last?.id { Divider() }
                }
            }
        }
        .cardStyle()
    }
}
