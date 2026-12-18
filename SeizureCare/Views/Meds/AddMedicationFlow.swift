import SwiftUI
import Combine

enum AddStep: Hashable {
    case schedule, added
}

// Add medication: details -> schedule -> confirmation.
// onDone is called with the new medication's id if the user taps "View Medication".
struct AddMedicationFlow: View {
    @EnvironmentObject var store: MedicationStore
    @Environment(\.dismiss) private var dismiss
    @State private var med = Medication()
    @State private var path: [AddStep] = []
    let onDone: (UUID?) -> Void

    var body: some View {
        NavigationStack(path: $path) {
            AddMedicationDetailsView(med: $med, onNext: { path.append(.schedule) }, onClose: { dismiss() })
                .navigationDestination(for: AddStep.self) { step in
                    switch step {
                    case .schedule:
                        AddDosageView(med: $med, onSave: save)
                    case .added:
                        MedicationAddedView(name: med.name,
                                            onView: { onDone(med.id) },
                                            onAddAnother: { med = Medication(); path = [] })
                    }
                }
        }
        .tint(.primaryPurple)
    }

    private func save() {
        var newMed = med
        newMed.fullStock = newMed.currentStock
        newMed.startDate = Date()   // doses earlier today are not counted as missed
        store.add(newMed)
        path.append(.added)
    }
}
