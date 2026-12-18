import SwiftUI
import Combine

// Edit everything about a seizure on one screen (used from Review & Save and Seizure Details)
struct EditSeizureSheet: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var draft: SeizureDraft
    let onSave: (SeizureEntry) -> Void

    init(entry: SeizureEntry, onSave: @escaping (SeizureEntry) -> Void) {
        _draft = StateObject(wrappedValue: SeizureDraft(entry: entry))
        self.onSave = onSave
    }

    private var typeBinding: Binding<SeizureType> {
        Binding(get: { draft.type ?? .other }, set: { draft.type = $0 })
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Seizure") {
                    Picker("Type", selection: typeBinding) {
                        ForEach(SeizureType.allCases) { Text($0.rawValue).tag($0) }
                    }
                    .pickerStyle(.menu)
                    Picker("Severity", selection: $draft.severity) {
                        ForEach(SeizureSeverity.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }
                    .pickerStyle(.menu)
                    DatePicker("Date & Time", selection: $draft.date, in: ...Date(),
                               displayedComponents: [.date, .hourAndMinute])
                    Stepper("Duration: \(draft.durationSeconds.asDuration)",
                            value: $draft.durationSeconds, in: 5...900, step: 5)
                }

                Section("During") {
                    listRow("Symptoms", options: SeizureOptions.during.map(\.title),
                            selection: $draft.duringSelections)
                }

                Section("After") {
                    Stepper("Recovery: \(draft.recoveryMinutes) min",
                            value: $draft.recoveryMinutes, in: 0...240, step: 5)
                    Picker("Awareness", selection: $draft.awareness) {
                        ForEach(SeizureOptions.awareness, id: \.self) { Text($0).tag($0) }
                    }
                    .pickerStyle(.menu)
                    listRow("Symptoms", options: SeizureOptions.postSymptoms,
                            selection: $draft.postSymptoms)
                    if draft.postSymptoms.contains("Other") {
                        TextField("Other symptom", text: $draft.otherSymptom)
                    }
                }

                Section("Triggers & Actions") {
                    listRow("Triggers", options: SeizureOptions.triggers.map(\.title),
                            selection: $draft.triggers)
                    listRow("Actions taken", options: SeizureOptions.actions.map(\.title),
                            selection: $draft.actions)
                }
            }
            .scrollContentBackground(.hidden)
            .waveBackground()
            .navigationTitle("Edit Seizure")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { dismiss() } label: { Image(systemName: "xmark") }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        onSave(draft.makeEntry())
                        dismiss()
                    } label: { Image(systemName: "checkmark") }
                    .buttonStyle(.borderedProminent)
                }
            }
        }
        .tint(.primaryPurple)
    }

    // A row that opens a list of options to tick
    private func listRow(_ title: String, options: [String], selection: Binding<Set<String>>) -> some View {
        NavigationLink {
            MultiSelectView(title: title, options: options, selection: selection)
        } label: {
            LabeledContent(title, value: selection.wrappedValue.isEmpty
                           ? "None" : selection.wrappedValue.sorted().joined(separator: ", "))
        }
    }
}
