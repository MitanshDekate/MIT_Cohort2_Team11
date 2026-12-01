import AppIntents
import WidgetKit

// Runs when a widget button is tapped. Add this file to BOTH the app and widget targets.
struct LogDoseIntent: AppIntent {
    static var title: LocalizedStringResource = "Log Dose"

    @Parameter(title: "Medication ID") var medicationID: String
    @Parameter(title: "Scheduled time") var scheduled: Date
    @Parameter(title: "Taken") var taken: Bool

    init() {}

    init(medicationID: String, scheduled: Date, taken: Bool) {
        self.medicationID = medicationID
        self.scheduled = scheduled
        self.taken = taken
    }

    func perform() async throws -> some IntentResult {
        if let id = UUID(uuidString: medicationID) {
            SharedStorage.setStatus(medicationID: id, scheduled: scheduled,
                                    status: taken ? .taken : .skipped)
        }
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}
