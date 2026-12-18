import Foundation

// NOTE: this file is shared with the widget, so it only uses Foundation.

enum MedType: String, CaseIterable, Codable, Identifiable {
    case tablet = "Tablet", capsule = "Capsule", liquid = "Liquid", injection = "Injection"
    var id: String { rawValue }

    // Word used for stock counts ("12 tablets remaining")
    var stockUnit: String {
        switch self {
        case .tablet: return "tablets"
        case .capsule: return "capsules"
        case .liquid: return "ml"
        case .injection: return "doses"
        }
    }
}

enum StrengthUnit: String, CaseIterable, Codable, Identifiable {
    case mg, g, mcg, mL
    var id: String { rawValue }
}

// For the "Custom" frequency: repeat every N days or weeks
enum CustomUnit: String, CaseIterable, Codable, Identifiable {
    case days, weeks, months
    var id: String { rawValue }
}

enum Frequency: String, CaseIterable, Codable, Identifiable {
    case onceDaily = "Once daily"
    case twiceDaily = "Twice daily"
    case onceWeekly = "Once a week"
    case custom = "Custom"
    var id: String { rawValue }
}

enum DoseStatus: String, Codable {
    case taken = "Taken", skipped = "Skipped", missed = "Missed", upcoming = "Upcoming"
}

// A reminder time. Only the hour and minute matter.
struct Reminder: Identifiable, Codable {
    var id = UUID()
    var time: Date
    var isOn = true
}

// A dose the user logged as taken or skipped
struct DoseLog: Identifiable, Codable {
    var id = UUID()
    var medicationID: UUID
    var scheduled: Date
    var status: DoseStatus
}

// One scheduled dose on one day (worked out from the medication, not stored)
struct Dose: Identifiable {
    let medicationID: UUID
    let medicationName: String
    let strengthText: String
    let scheduled: Date
    let status: DoseStatus
    var id: String { "\(medicationID)-\(scheduled.timeIntervalSince1970)" }
}

struct Medication: Identifiable, Codable {
    var id = UUID()
    var name = ""
    var type: MedType = .tablet
    var strength = ""
    var unit: StrengthUnit = .mg
    var frequency: Frequency = .twiceDaily
    var weekday = 2                      // 1 = Sunday ... 7 = Saturday (used for "Once a week")
    var customEvery = 1                  // "Custom": repeat every N days / weeks
    var customUnit: CustomUnit = .days
    var reminders = [Reminder(time: Medication.time(hour: 8, minute: 0)),
                     Reminder(time: Medication.time(hour: 20, minute: 0))]
    var tracksStock = true
    var currentStock = 30
    var lowThreshold = 5
    var fullStock = 30                   // stock after the last refill, used for the progress bar
    var isActive = true
    var startDate = Date()               // doses before this are not counted

    static func time(hour: Int, minute: Int) -> Date {
        Calendar.current.date(bySettingHour: hour, minute: minute, second: 0, of: Date()) ?? Date()
    }

    var strengthText: String { strength.isEmpty ? "" : "\(strength) \(unit.rawValue)" }
    var summary: String { "\(strengthText) | \(frequencyText)" }

    // "Twice daily", or "Every 3 days" for a custom frequency
    var frequencyText: String {
        guard frequency == .custom else { return frequency.rawValue }
        let unit = String(customUnit.rawValue.dropLast())   // "day", "week", "month"
        return customEvery == 1 ? "Every \(unit)" : "Every \(customEvery) \(unit)s"
    }

    // Picking a frequency sets sensible reminder times
    mutating func applyFrequency(_ new: Frequency) {
        frequency = new
        switch new {
        case .onceDaily, .onceWeekly:
            reminders = [Reminder(time: Medication.time(hour: 8, minute: 0))]
        case .twiceDaily:
            reminders = [Reminder(time: Medication.time(hour: 8, minute: 0)),
                         Reminder(time: Medication.time(hour: 20, minute: 0))]
        case .custom:
            break
        }
    }

    // Roughly how many days the current stock will last
    var daysLeft: Int? {
        let perDay = frequency == .onceWeekly ? 1.0 / 7 : Double(reminders.filter { $0.isOn }.count)
        return perDay > 0 ? Int(Double(currentStock) / perDay) : nil
    }

    var stockProgress: Double {
        Double(currentStock) / Double(max(fullStock, currentStock, 1))
    }

    // All doses scheduled on `day`, each with its status
    func doses(on day: Date, logs: [DoseLog], now: Date = Date()) -> [Dose] {
        let calendar = Calendar.current
        guard isActive else { return [] }
        if frequency == .onceWeekly && calendar.component(.weekday, from: day) != weekday { return [] }

        // Custom: only every N days / weeks / months, counted from the start date
        if frequency == .custom {
            let firstDay = calendar.startOfDay(for: startDate)
            let thisDay = calendar.startOfDay(for: day)
            if thisDay < firstDay { return [] }
            if customUnit == .months {
                let months = calendar.dateComponents([.month], from: firstDay, to: thisDay).month ?? 0
                let dueDay = calendar.date(byAdding: .month, value: months, to: firstDay) ?? firstDay
                if months % customEvery != 0 || !calendar.isDate(dueDay, inSameDayAs: thisDay) { return [] }
            } else {
                let interval = customEvery * (customUnit == .weeks ? 7 : 1)
                let days = calendar.dateComponents([.day], from: firstDay, to: thisDay).day ?? 0
                if days % interval != 0 { return [] }
            }
        }

        var result: [Dose] = []
        for reminder in reminders where reminder.isOn {
            let parts = calendar.dateComponents([.hour, .minute], from: reminder.time)
            guard let scheduled = calendar.date(bySettingHour: parts.hour ?? 8, minute: parts.minute ?? 0,
                                                second: 0, of: day),
                  scheduled >= startDate else { continue }

            let log = logs.first { $0.medicationID == id && $0.scheduled == scheduled }
            let status: DoseStatus = log?.status ?? (scheduled > now ? .upcoming : .missed)
            result.append(Dose(medicationID: id, medicationName: name, strengthText: strengthText,
                               scheduled: scheduled, status: status))
        }
        return result.sorted { $0.scheduled < $1.scheduled }
    }
}
