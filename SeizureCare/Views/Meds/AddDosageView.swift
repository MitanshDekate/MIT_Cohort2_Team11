import SwiftUI
import Combine

// Step 2: reminder times and refill reminders
struct AddDosageView: View {
    @Binding var med: Medication
    let onSave: () -> Void
    @FocusState private var focus: MedField?

    var body: some View {
        Form {
            Section {
                ReminderTimeRows(med: $med)
            } header: {
                Text("Dosage schedule")
            } footer: {
                Text("When do you want to take it?")
            }

            Section("Refill Reminders") {
                RefillRows(med: $med, focus: $focus)
            }
        }
        .scrollContentBackground(.hidden)
        .waveBackground()
        .keyboardDoneButton(focus: $focus)
        .navigationTitle("Add Medication")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Save", action: onSave).fontWeight(.semibold)
            }
        }
    }
}
