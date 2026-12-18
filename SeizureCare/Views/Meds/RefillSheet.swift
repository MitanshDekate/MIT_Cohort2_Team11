import SwiftUI
import Combine

// Bottom sheet to update stock after a refill. Uses the same rows as the Add Medication screen.
struct RefillSheet: View {
    @EnvironmentObject var store: MedicationStore
    @Environment(\.dismiss) private var dismiss
    @State private var med: Medication
    private let oldStock: Int
    @FocusState private var focus: MedField?

    init(medication: Medication) {
        _med = State(initialValue: medication)
        oldStock = medication.currentStock
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Refill Reminders") {
                    StockInputRows(med: $med, focus: $focus)
                }
            }
            .scrollContentBackground(.hidden)
            .waveBackground()
            .keyboardDoneButton(focus: $focus)
            .navigationTitle("Refill Medication")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { dismiss() } label: { Image(systemName: "xmark") }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        if med.currentStock > oldStock { med.fullStock = med.currentStock }
                        store.update(med)
                        dismiss()
                    } label: { Image(systemName: "checkmark") }
                    .buttonStyle(.borderedProminent)
                }
            }
        }
        .tint(.primaryPurple)
        .presentationDetents([.medium])
    }
}
