import SwiftUI
import Combine

enum DatePeriod: String, CaseIterable, Identifiable {
    case allTime = "All Time"
    case thisWeek = "This Week"
    case thisMonth = "This Month"
    case last3Months = "Last 3 Months"
    case thisYear = "This Year"
    case custom = "Custom"
    var id: String { rawValue }

    func contains(_ date: Date) -> Bool {
        let calendar = Calendar.current
        switch self {
        case .allTime, .custom: return true   // custom is checked in DiaryFilter
        case .thisWeek: return calendar.isDate(date, equalTo: Date(), toGranularity: .weekOfYear)
        case .thisMonth: return calendar.isDate(date, equalTo: Date(), toGranularity: .month)
        case .last3Months: return date >= (calendar.date(byAdding: .month, value: -3, to: Date()) ?? .distantPast)
        case .thisYear: return calendar.isDate(date, equalTo: Date(), toGranularity: .year)
        }
    }
}

enum DiarySort: String, CaseIterable, Identifiable {
    case newest = "Newest First"
    case oldest = "Oldest First"
    case longest = "Longest Duration"
    case severity = "Highest Level"
    var id: String { rawValue }

    var isByDate: Bool { self == .newest || self == .oldest }
}

// What the Seizure Diary is showing
struct DiaryFilter {
    var type: SeizureType?            // nil = all types
    var severity: SeizureSeverity?    // nil = all levels
    var period: DatePeriod = .allTime
    var customStart = Calendar.current.date(byAdding: .month, value: -1, to: Date()) ?? Date()
    var customEnd = Date()
    var sort: DiarySort = .newest

    var isActive: Bool {
        type != nil || severity != nil || period != .allTime || sort != .newest
    }

    private func rank(_ severity: SeizureSeverity) -> Int {
        switch severity {
        case .mild: return 0
        case .moderate: return 1
        case .severe: return 2
        }
    }

    private func matchesPeriod(_ date: Date) -> Bool {
        guard period == .custom else { return period.contains(date) }
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: customStart)
        let end = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: customEnd)) ?? customEnd
        return date >= start && date < end
    }

    func apply(to entries: [SeizureEntry]) -> [SeizureEntry] {
        let filtered = entries.filter { entry in
            if let type, entry.type != type { return false }
            if let severity, entry.severity != severity { return false }
            return matchesPeriod(entry.date)
        }
        switch sort {
        case .newest: return filtered.sorted { $0.date > $1.date }
        case .oldest: return filtered.sorted { $0.date < $1.date }
        case .longest: return filtered.sorted { $0.durationSeconds > $1.durationSeconds }
        case .severity: return filtered.sorted { rank($0.severity) > rank($1.severity) }
        }
    }
}
