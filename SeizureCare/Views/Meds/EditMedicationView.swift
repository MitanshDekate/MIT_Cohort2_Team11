import SwiftUI
import Combine

struct EditMedicationView: View {
    @EnvironmentObject var store: MedicationStore
    @Environment(\.dismiss) private var dismiss
    @State private var med: Medication
    @FocusState private var focus: MedField?

    init(medication: Medication) {
        _med = State(initialValue: medication)
    }

    // Changing frequency also resets the reminder times
    private var frequencyBinding: Binding<Frequency> {
        Binding(get: { med.frequency }, set: { med.applyFrequency($0) })
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Medicine Details") {
                    TextField("Name", text: $med.name)
                    StrengthRow(med: $med, focus: $focus)
                    Picker("Frequency", selection: frequencyBinding) {
                        ForEach(Frequency.allCases) { Text($0.rawValue).tag($0) }
                    }
                    CustomFrequencyRows(med: $med)
                }
                Section("Dose Reminders") {
                    ReminderTimeRows(med: $med)
                }
                Section("Refill Reminder") {
                    RefillRows(med: $med, focus: $focus)
                }
                Section {
                    Toggle("Currently taking", isOn: $med.isActive)
                } footer: {
                    Text("Turn off to move this medication to Past.")
                }
            }
            .scrollContentBackground(.hidden)
            .waveBackground()
            .keyboardDoneButton(focus: $focus)
            .navigationTitle("Edit Medication")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { dismiss() } label: { Image(systemName: "xmark") }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        store.update(med)
                        dismiss()
                    } label: { Image(systemName: "checkmark") }
                    .buttonStyle(.borderedProminent)
                    .disabled(med.name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
        .tint(.primaryPurple)
    }
}
