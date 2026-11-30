import Foundation

// Saves medications and dose logs where both the app and the widget can read them.
// SETUP: add the same App Group capability to the app and widget targets and put its name here.
enum SharedStorage {
    static let groupID = "group.com.yourname.SeizureCare"

    private static var defaults: UserDefaults {
        UserDefaults(suiteName: groupID) ?? .standard
    }

    static func loadMedications() -> [Medication]? {
        guard let data = defaults.data(forKey: "medications") else { return nil }
        return try? JSONDecoder().decode([Medication].self, from: data)
    }

    static func loadLogs() -> [DoseLog] {
        guard let data = defaults.data(forKey: "doseLogs") else { return [] }
        return (try? JSONDecoder().decode([DoseLog].self, from: data)) ?? []
    }

    static func save(medications: [Medication], logs: [DoseLog]) {
        defaults.set(try? JSONEncoder().encode(medications), forKey: "medications")
        defaults.set(try? JSONEncoder().encode(logs), forKey: "doseLogs")
    }

    // Logs a dose as taken / skipped, or clears it (status = nil).
    // Used by the app and by the widget button, so stock is updated in one place.
    static func setStatus(medicationID: UUID, scheduled: Date, status: DoseStatus?) {
        var medications = loadMedications() ?? []
        var logs = loadLogs()

        let oldStatus = logs.first { $0.medicationID == medicationID && $0.scheduled == scheduled }?.status
        logs.removeAll { $0.medicationID == medicationID && $0.scheduled == scheduled }
        if let status {
            logs.append(DoseLog(medicationID: medicationID, scheduled: scheduled, status: status))
        }

        // A taken dose uses one unit of stock
        if let index = medications.firstIndex(where: { $0.id == medicationID }), medications[index].tracksStock {
            if oldStatus == .taken { medications[index].currentStock += 1 }
            if status == .taken { medications[index].currentStock = max(0, medications[index].currentStock - 1) }
        }
        save(medications: medications, logs: logs)
    }
}
