import SwiftUI
import Combine

// Local data used by the prototype. Later this can come from HealthKit.
enum SleepSampleData {
    // Sleep for the night ending on `date` (made-up, but the same every time)
    static func night(for date: Date) -> SleepNight {
        let calendar = Calendar.current
        let day = calendar.startOfDay(for: date)
        let evening = calendar.date(byAdding: .day, value: -1, to: day) ?? day

        // Last night matches the Figma design
        if calendar.isDateInToday(date) {
            let bedtime = calendar.date(bySettingHour: 23, minute: 10, second: 0, of: evening) ?? evening
            return SleepNight(awake: 22, rem: 95, core: 210, deep: 113, bedtime: bedtime, heartRate: 58)
        }

        let seed = calendar.ordinality(of: .day, in: .year, for: day) ?? 1
        let bedMinutes = 22 * 60 + 40 + seed % 50
        let bedtime = calendar.date(bySettingHour: bedMinutes / 60, minute: bedMinutes % 60,
                                    second: 0, of: evening) ?? evening
        return SleepNight(awake: 15 + seed % 15, rem: 80 + (seed * 11) % 40,
                          core: 190 + (seed * 13) % 60, deep: 85 + (seed * 7) % 50,
                          bedtime: bedtime, heartRate: 54 + seed % 8)
    }

    // Nights for the last `days` days, oldest first
    private static func recentNights(_ days: Int) -> [(date: Date, night: SleepNight)] {
        (0..<days).reversed().map { offset in
            let date = Calendar.current.date(byAdding: .day, value: -offset, to: Date()) ?? Date()
            return (date, night(for: date))
        }
    }

    static func recent(days: Int) -> [DaySleep] {
        recentNights(days).map {
            DaySleep(name: days <= 7 ? $0.date.text("EEE") : $0.date.text("d"),
                     hours: Double($0.night.totalMinutes) / 60)
        }
    }

    static func averageText(days: Int) -> String {
        let total = recentNights(days).reduce(0) { $0 + $1.night.totalMinutes }
        let average = total / days
        return "\(average / 60)h \(average % 60)m"
    }

    static var week: [DaySleep] { recent(days: 7) }
    static var month: [DaySleep] { recent(days: 30) }
    static var weekAverage: String { averageText(days: 7) }
    static var monthAverage: String { averageText(days: 30) }

    static let insights = [
        SleepInsight(icon: "exclamationmark.triangle", color: .stageAwake,
                     text: "You slept 1h 40m less the night before your last seizure."),
        SleepInsight(icon: "moon.zzz", color: .primaryPurple,
                     text: "Try lights-out by 10:30 PM to hit your deep sleep target more consistently."),
        SleepInsight(icon: "waveform.path.ecg", color: .warningRed,
                     text: "3 nights of poor sleep this week, linked to higher seizure risk for you.")
    ]
}
