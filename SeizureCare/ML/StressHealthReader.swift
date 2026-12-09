import Foundation
import HealthKit

// Reads what the stress model needs from Apple Health.
// Heart data comes from an Apple Watch; sleep from the Watch or the iPhone.
//
// SETUP (once, in Xcode):
// 1. App target > Signing & Capabilities > + Capability > HealthKit
// 2. App target > Info > add "Privacy - Health Share Usage Description"
//    (NSHealthShareUsageDescription), for example:
//    "SeizureCare reads heart rate, heart rate variability and sleep to estimate your stress level."
@MainActor
final class StressHealthReader {
    private struct Reading {
        let date: Date
        let value: Double
    }

    private let store = HKHealthStore()
    private let bpm = HKUnit.count().unitDivided(by: .minute())
    private let milliseconds = HKUnit.secondUnit(with: .milli)
    private let calendar = Calendar.current

    static var isAvailable: Bool { HKHealthStore.isHealthDataAvailable() }

    /// False until the Health usage text is in Info.plist (step 2 above).
    /// Asking for Health access without it crashes the app, so check this first.
    static var isConfigured: Bool {
        Bundle.main.object(forInfoDictionaryKey: "NSHealthShareUsageDescription") != nil
    }

    func requestAccess() async throws {
        let types: Set<HKObjectType> = [
            HKQuantityType(.heartRate),
            HKQuantityType(.heartRateVariabilitySDNN),
            HKQuantityType(.restingHeartRate),
            HKCategoryType(.sleepAnalysis)
        ]
        try await store.requestAuthorization(toShare: [], read: types)
    }

    func readings(now: Date = Date()) async throws -> StressReadings {
        var r = StressReadings()
        let hour: TimeInterval = 3600
        let day: TimeInterval = 24 * hour

        // Heart rate: only readings the watch marked as taken while sitting still,
        // so exercise doesn't look like stress
        let heartRates = try await quantitySamples(.heartRate, unit: bpm,
                                                   from: now - 14 * day, to: now,
                                                   sedentaryOnly: true, limit: 5000)
        r.recentHeartRates = heartRates.filter { $0.date >= now - hour }.map { $0.value }
        // Compare with the same time of day on earlier days (heart rate is lower at night)
        r.heartRateHistory = heartRates
            .filter { $0.date < now - hour && isNearTimeOfDay($0.date, now, withinMinutes: 120) }
            .map { $0.value }

        // HRV: the watch takes a few readings a day. Use the newest only if it is recent.
        let hrv = try await quantitySamples(.heartRateVariabilitySDNN, unit: milliseconds,
                                            from: now - 30 * day, to: now, limit: 600)
        if let newest = hrv.first, newest.date >= now - 8 * hour {
            r.latestHRV = newest.value
            r.hrvHistory = hrv.dropFirst().map { $0.value }
        } else {
            r.hrvHistory = hrv.map { $0.value }
        }

        // Resting heart rate: about one value a day
        let resting = try await quantitySamples(.restingHeartRate, unit: bpm,
                                                from: now - 31 * day, to: now, limit: 100)
        let restingToday = resting.filter { calendar.isDate($0.date, inSameDayAs: now) }
        r.restingHeartRateToday = restingToday.first?.value
        r.restingHeartRateHistory = resting
            .filter { !calendar.isDate($0.date, inSameDayAs: now) }
            .map { $0.value }

        // Sleep: hours asleep per night. A night shorter than 3 hours is probably
        // a night the watch wasn't worn, so it is left out of the history.
        let nights = try await hoursAsleepPerNight(from: now - 15 * day, to: now)
        let lastNight = calendar.startOfDay(for: now)
        if let hours = nights[lastNight], hours >= 1 {
            r.sleepLastNight = hours
        }
        r.sleepHistory = nights.filter { $0.key < lastNight && $0.value >= 3 }.map { $0.value }

        return r
    }

    // Samples of one type between two dates, newest first
    private func quantitySamples(_ id: HKQuantityTypeIdentifier, unit: HKUnit,
                                 from start: Date, to end: Date,
                                 sedentaryOnly: Bool = false, limit: Int) async throws -> [Reading] {
        var predicate = HKQuery.predicateForSamples(withStart: start, end: end)
        if sedentaryOnly {
            let still = HKQuery.predicateForObjects(withMetadataKey: HKMetadataKeyHeartRateMotionContext,
                                                    allowedValues: [HKHeartRateMotionContext.sedentary.rawValue])
            predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [predicate, still])
        }
        let query = HKSampleQueryDescriptor(
            predicates: [.quantitySample(type: HKQuantityType(id), predicate: predicate)],
            sortDescriptors: [SortDescriptor(\.endDate, order: .reverse)],
            limit: limit
        )
        let samples = try await query.result(for: store)
        return samples.map { Reading(date: $0.endDate, value: $0.quantity.doubleValue(for: unit)) }
    }

    // Hours asleep for each night, keyed by the day you woke up
    private func hoursAsleepPerNight(from start: Date, to end: Date) async throws -> [Date: Double] {
        let query = HKSampleQueryDescriptor(
            predicates: [.categorySample(type: HKCategoryType(.sleepAnalysis),
                                         predicate: HKQuery.predicateForSamples(withStart: start, end: end))],
            sortDescriptors: [SortDescriptor(\.startDate)],
            limit: nil
        )
        let samples = try await query.result(for: store)
        let asleepValues = HKCategoryValueSleepAnalysis.allAsleepValues.map { $0.rawValue }

        var rangesByNight: [Date: [(start: Date, end: Date)]] = [:]
        for sample in samples where asleepValues.contains(sample.value) {
            // Sleep that ends before 6 pm counts for that day; later than that, for the next day
            let night = calendar.startOfDay(for: sample.endDate.addingTimeInterval(6 * 3600))
            rangesByNight[night, default: []].append((start: sample.startDate, end: sample.endDate))
        }
        return rangesByNight.mapValues { StressMath.coveredHours($0) }
    }

    private func isNearTimeOfDay(_ a: Date, _ b: Date, withinMinutes limit: Int) -> Bool {
        let diff = abs(minuteOfDay(a) - minuteOfDay(b))
        return min(diff, 24 * 60 - diff) <= limit
    }

    private func minuteOfDay(_ date: Date) -> Int {
        let parts = calendar.dateComponents([.hour, .minute], from: date)
        return (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
    }
}
