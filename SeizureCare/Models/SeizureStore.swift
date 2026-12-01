import SwiftUI
import Combine

// Holds all logged seizures (in memory only for now)
class SeizureStore: ObservableObject {
    @Published var entries: [SeizureEntry]
    @Published var filter = DiaryFilter()   // what the Seizure Diary is showing

    // Pass useSampleData: false to see the empty state
    init(useSampleData: Bool = true) {
        entries = useSampleData ? SeizureStore.sampleEntries : []
    }

    // Adds a new entry, or replaces it if it already exists (editing)
    func save(_ entry: SeizureEntry) {
        if let index = entries.firstIndex(where: { $0.id == entry.id }) {
            entries[index] = entry
        } else {
            entries.insert(entry, at: 0)
        }
    }

    func delete(_ id: UUID) {
        entries.removeAll { $0.id == id }
    }

    private static func daysAgo(_ days: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: -days, to: Date()) ?? Date()
    }

    private static func sample(_ type: SeizureType, _ severity: SeizureSeverity,
                               days: Int, seconds: Int) -> SeizureEntry {
        SeizureEntry(type: type, severity: severity, date: daysAgo(days),
                     durationSeconds: seconds, recoveryMinutes: 10, awareness: "Fully aware",
                     during: ["Staring"], postSymptoms: ["Fatigue"],
                     triggers: ["Poor sleep"], actions: ["Rest / sleep"])
    }

    static let sampleEntries = [
        sample(.focal, .moderate, days: 3, seconds: 80),
        sample(.tonicClonic, .severe, days: 14, seconds: 125),
        sample(.absence, .mild, days: 28, seconds: 15),
        sample(.focal, .moderate, days: 60, seconds: 45)
    ]
}
