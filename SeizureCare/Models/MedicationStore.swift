import SwiftUI
import Combine
import WidgetKit

// Time frames for the missed-doses infographic
enum TimeFrame: String, CaseIterable, Identifiable {
    case week = "Week", month = "Month", quarter = "Quarter"
    var id: String { rawValue }

    var title: String {
        switch self {
        case .week: return "Last 7 Days"
        case .month: return "This Month"
        case .quarter: return "Last 3 Months"
        }
    }
    var phrase: String {
        switch self {
        case .week: return "this week"
        case .month: return "this month"
        case .quarter: return "in the last 3 months"
        }
    }
    var start: Date {
        let calendar = Calendar.current
        switch self {
        case .week: return calendar.startOfDay(for: calendar.date(byAdding: .day, value: -6, to: Date()) ?? Date())
        case .month: return calendar.dateInterval(of: .month, for: Date())?.start ?? Date()
        case .quarter:
            // The current month and the two before it (3 calendar months)
            let twoMonthsAgo = calendar.date(byAdding: .month, value: -2, to: Date()) ?? Date()
            return calendar.dateInterval(of: .month, for: twoMonthsAgo)?.start ?? Date()
        }
    }
    var rangeText: String { "\(start.text("MMM d")) - \(Date().text("MMM d, yyyy"))" }

    // Which bar a dose belongs to in the chart
    func barLabel(for date: Date) -> String {
        switch self {
        case .week: return date.text("EEE")
        case .month: return "Week \(Calendar.current.component(.weekOfMonth, from: date))"
        case .quarter: return date.text("MMM")
        }
    }
}

struct DoseStats {
    var taken = 0, skipped = 0, missed = 0
}

struct ChartPoint: Identifiable {
    let label: String
    let status: String
    let count: Int
    var id: String { "\(label)-\(status)" }
}

// Doses taken on one day (for the Today chart)
struct DayAdherence: Identifiable {
    let id = UUID()
    let name: String
    let taken: Int
    let total: Int
    var fraction: Double { total == 0 ? 0 : Double(taken) / Double(total) }
}

class MedicationStore: ObservableObject {
    @Published var medications: [Medication] { didSet { persist() } }
    @Published var logs: [DoseLog] { didSet { persist() } }

    init() {
        if let saved = SharedStorage.loadMedications() {
            medications = saved
            logs = SharedStorage.loadLogs()
        } else {
            let sample = MedicationStore.sampleData()
            medications = sample.medications
            logs = sample.logs
            SharedStorage.save(medications: medications, logs: logs)
        }
    }

    private func persist() {
        SharedStorage.save(medications: medications, logs: logs)
        WidgetCenter.shared.reloadAllTimelines()
    }

    // Re-reads storage (the widget may have logged doses while the app was closed)
    func reload() {
        let newMedications = SharedStorage.loadMedications() ?? medications
        let newLogs = SharedStorage.loadLogs()
        medications = newMedications
        logs = newLogs
    }

    // MARK: Medications
    var activeMedications: [Medication] { medications.filter { $0.isActive } }
    var pastMedications: [Medication] { medications.filter { !$0.isActive } }

    func medication(_ id: UUID) -> Medication? { medications.first { $0.id == id } }

    func add(_ medication: Medication) { medications.append(medication) }

    func update(_ medication: Medication) {
        if let index = medications.firstIndex(where: { $0.id == medication.id }) {
            medications[index] = medication
        }
    }

    func delete(_ id: UUID) {
        medications.removeAll { $0.id == id }
        logs.removeAll { $0.medicationID == id }
    }

    // MARK: Logging
    func log(_ dose: Dose, as status: DoseStatus?) {
        SharedStorage.setStatus(medicationID: dose.medicationID, scheduled: dose.scheduled, status: status)
        reload()
    }

    // MARK: Doses
    func dosesToday() -> [Dose] {
        medications.flatMap { $0.doses(on: Date(), logs: logs) }.sorted { $0.scheduled < $1.scheduled }
    }

    func dosesToday(for medicationID: UUID) -> [Dose] {
        dosesToday().filter { $0.medicationID == medicationID }
    }

    // Every dose in the time frame that is already due (taken, skipped or missed)
    private func pastDoses(in frame: TimeFrame) -> [Dose] {
        let calendar = Calendar.current
        var result: [Dose] = []
        var day = calendar.startOfDay(for: frame.start)
        while day <= Date() {
            for medication in medications {
                result += medication.doses(on: day, logs: logs)
            }
            day = calendar.date(byAdding: .day, value: 1, to: day) ?? Date()
        }
        return result.filter { $0.status != .upcoming }.sorted { $0.scheduled < $1.scheduled }
    }

    func stats(for frame: TimeFrame) -> DoseStats {
        var stats = DoseStats()
        for dose in pastDoses(in: frame) {
            switch dose.status {
            case .taken: stats.taken += 1
            case .skipped: stats.skipped += 1
            default: stats.missed += 1
            }
        }
        return stats
    }

    // One bar per day / week / month, split into taken, skipped and missed
    func chartPoints(for frame: TimeFrame) -> [ChartPoint] {
        var labels: [String] = []
        var counts: [String: [DoseStatus: Int]] = [:]
        for dose in pastDoses(in: frame) {
            let label = frame.barLabel(for: dose.scheduled)
            if counts[label] == nil { labels.append(label); counts[label] = [:] }
            counts[label]?[dose.status, default: 0] += 1
        }
        return labels.flatMap { label in
            [DoseStatus.taken, .skipped, .missed].map {
                ChartPoint(label: label, status: $0.rawValue, count: counts[label]?[$0] ?? 0)
            }
        }
    }

    // Doses taken per day for the last `days` days, oldest first (doses not due yet are left out)
    func adherence(lastDays days: Int) -> [DayAdherence] {
        (0..<days).reversed().map { offset in
            let day = Calendar.current.date(byAdding: .day, value: -offset, to: Date()) ?? Date()
            let doses = medications.flatMap { $0.doses(on: day, logs: logs) }.filter { $0.status != .upcoming }
            return DayAdherence(name: day.text("EEE"), taken: doses.filter { $0.status == .taken }.count, total: doses.count)
        }
    }

    // MARK: Sample data
    private static func sampleData() -> (medications: [Medication], logs: [DoseLog]) {
        let calendar = Calendar.current
        let start = calendar.date(byAdding: .day, value: -90, to: Date()) ?? Date()

        func make(_ name: String, _ strength: String, _ unit: StrengthUnit, _ frequency: Frequency) -> Medication {
            var medication = Medication()
            medication.name = name
            medication.strength = strength
            medication.unit = unit
            medication.startDate = start
            medication.applyFrequency(frequency)
            return medication
        }

        var levetiracetam = make("Levetiracetam", "500", .mg, .twiceDaily)
        levetiracetam.currentStock = 12
        var lamotrigine = make("Lamotrigine", "100", .mg, .onceDaily)
        lamotrigine.reminders[0].time = Medication.time(hour: 9, minute: 0)
        var clobazam = make("Clobazam", "1", .g, .onceWeekly)
        clobazam.currentStock = 8
        clobazam.fullStock = 12

        // Reminders shortly after "now", so there are upcoming doses to log (and for the widget)
        var carbamazepine = make("Carbamazepine", "200", .mg, .twiceDaily)
        carbamazepine.reminders[0].time = calendar.date(byAdding: .minute, value: 20, to: Date()) ?? Date()
        carbamazepine.reminders[1].time = calendar.date(byAdding: .hour, value: 2, to: Date()) ?? Date()

        var phenytoin = make("Phenytoin", "100", .mg, .onceDaily)
        phenytoin.isActive = false

        let active = [levetiracetam, lamotrigine, clobazam, carbamazepine]

        // Fake history for the past 90 days: most doses taken, some skipped, some missed.
        // Today is left unlogged on purpose so you can log doses in the app and the widget.
        var logs: [DoseLog] = []
        var counter = 0
        for daysAgo in 1...90 {
            let day = calendar.date(byAdding: .day, value: -daysAgo, to: Date()) ?? Date()
            for medication in active {
                for dose in medication.doses(on: day, logs: []) where dose.status == .missed {
                    counter += 1
                    switch counter % 9 {
                    case 0: break   // missed: no log
                    case 4: logs.append(DoseLog(medicationID: medication.id, scheduled: dose.scheduled, status: .skipped))
                    default: logs.append(DoseLog(medicationID: medication.id, scheduled: dose.scheduled, status: .taken))
                    }
                }
            }
        }
        return (active + [phenytoin], logs)
    }
}
