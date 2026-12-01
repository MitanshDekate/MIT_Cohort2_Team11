import SwiftUI
import Combine

// The seizure being logged (or edited). Shared by the steps of the flow and the edit sheet.
class SeizureDraft: ObservableObject {
    @Published var type: SeizureType?
    @Published var severity: SeizureSeverity = .moderate
    @Published var date = Date()
    @Published var durationSeconds = 135
    @Published var duringSelections: Set<String> = []
    @Published var recoveryMinutes = 5
    @Published var awareness = "Fully aware"
    @Published var postSymptoms: Set<String> = []
    @Published var otherSymptom = ""          // typed when "Other" is selected
    @Published var triggers: Set<String> = []
    @Published var actions: Set<String> = []

    private let entryID: UUID

    // Pass an existing entry to start from it, or nothing for a new seizure
    init(entry: SeizureEntry? = nil) {
        entryID = entry?.id ?? UUID()
        if let entry { load(entry) }
    }

    func load(_ entry: SeizureEntry) {
        type = entry.type
        severity = entry.severity
        date = entry.date
        durationSeconds = entry.durationSeconds
        duringSelections = Set(entry.during)
        recoveryMinutes = entry.recoveryMinutes
        awareness = entry.awareness

        // Symptoms that are not in the list were typed under "Other"
        let known = Set(SeizureOptions.postSymptoms)
        postSymptoms = Set(entry.postSymptoms.filter { known.contains($0) })
        otherSymptom = entry.postSymptoms.first { !known.contains($0) } ?? ""
        if !otherSymptom.isEmpty { postSymptoms.insert("Other") }

        triggers = Set(entry.triggers)
        actions = Set(entry.actions)
    }

    func makeEntry() -> SeizureEntry {
        var symptoms = postSymptoms.subtracting(["Other"]).sorted()
        let typed = otherSymptom.trimmingCharacters(in: .whitespaces)
        if postSymptoms.contains("Other") && !typed.isEmpty { symptoms.append(typed) }

        return SeizureEntry(id: entryID, type: type ?? .other, severity: severity, date: date,
                            durationSeconds: durationSeconds,
                            recoveryMinutes: recoveryMinutes, awareness: awareness,
                            during: duringSelections.sorted(),
                            postSymptoms: symptoms,
                            triggers: triggers.sorted(),
                            actions: actions.sorted())
    }
}
