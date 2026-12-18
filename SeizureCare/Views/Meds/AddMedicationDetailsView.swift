import SwiftUI
import Combine

// Step 1: name, type, strength and how often
struct AddMedicationDetailsView: View {
    @Binding var med: Medication
    let onNext: () -> Void
    let onClose: () -> Void
    @State private var showDiscard = false
    @FocusState private var focus: MedField?

    var body: some View {
        Form {
            Section("Medicine Details") {
                TextField("Name", text: $med.name, prompt: Text("e.g. Levetiracetam"))
                Picker("Type", selection: $med.type) {
                    ForEach(MedType.allCases) { Text($0.rawValue).tag($0) }
                }
                StrengthRow(med: $med, focus: $focus)
            }

            Section("How often?") {
                FrequencyGrid(med: $med)
                CustomFrequencyRows(med: $med)
            }
        }
        .scrollContentBackground(.hidden)
        .waveBackground()
        .keyboardDoneButton(focus: $focus)
        .navigationTitle("Add Medication")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button { showDiscard = true } label: { Image(systemName: "xmark") }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button("Next", action: onNext)
                    .fontWeight(.semibold)
                    .disabled(med.name.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
        // Confirm before throwing away what was entered
        .alert("Discard this medication?", isPresented: $showDiscard) {
            Button("Discard", role: .destructive, action: onClose)
            Button("Keep Editing", role: .cancel) {}
        } message: {
            Text("The details you entered will be lost.")
        }
    }
}
