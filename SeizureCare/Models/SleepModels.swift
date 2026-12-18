import SwiftUI
import Combine

struct SleepStage: Identifiable {
    let id = UUID()
    let name: String
    let minutes: Int
    let color: Color

    // 95 -> "1h 35m", 22 -> "22m"
    var durationText: String {
        minutes >= 60 ? "\(minutes / 60)h \(minutes % 60)m" : "\(minutes)m"
    }
}

struct SleepSummaryItem: Identifiable {
    let id = UUID()
    let icon: String
    let value: String
    let title: String
}

struct SleepInsight: Identifiable {
    let id = UUID()
    let icon: String
    let color: Color
    let text: String
}

// One bar in the sleep charts
struct DaySleep: Identifiable {
    let id = UUID()
    let name: String      // "Mon" or "14"
    let hours: Double
}

// One night of sleep
struct SleepNight {
    let awake: Int, rem: Int, core: Int, deep: Int   // minutes
    let bedtime: Date
    let heartRate: Int

    var stages: [SleepStage] {
        [SleepStage(name: "Awake", minutes: awake, color: .stageAwake),
         SleepStage(name: "REM", minutes: rem, color: .stageREM),
         SleepStage(name: "Core", minutes: core, color: .stageCore),
         SleepStage(name: "Deep", minutes: deep, color: .stageDeep)]
    }

    var totalMinutes: Int { awake + rem + core + deep }
    var inBedMinutes: Int { totalMinutes + 25 }
    var efficiency: Int { totalMinutes * 100 / inBedMinutes }
    var endTime: Date { bedtime.addingTimeInterval(Double(totalMinutes * 60)) }

    var totalText: String { "\(totalMinutes / 60)h \(totalMinutes % 60)m" }
    var rangeText: String { "\(bedtime.text("h:mm a")) - \(endTime.text("h:mm a"))" }

    var summary: [SleepSummaryItem] {
        [SleepSummaryItem(icon: "bed.double", value: "\(inBedMinutes / 60)h \(inBedMinutes % 60)m", title: "Time in bed"),
         SleepSummaryItem(icon: "moon.zzz", value: totalText, title: "Time Asleep"),
         SleepSummaryItem(icon: "clock", value: "\(efficiency)%", title: "Sleep Efficiency"),
         SleepSummaryItem(icon: "heart", value: "\(heartRate) bpm", title: "Average Heart Rate")]
    }
}
