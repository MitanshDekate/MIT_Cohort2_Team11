import Foundation

// What the stress model is built from, read from Apple Health (see StressHealthReader).
// Any value can be missing: the model then treats that signal as "your normal".
struct StressReadings {
    /// Heart rate readings taken while sitting still in the last hour (bpm).
    var recentHeartRates: [Double] = []
    /// Sitting-still heart rate readings from the previous 14 days, at the same time of day (bpm).
    var heartRateHistory: [Double] = []
    /// Newest heart rate variability reading (SDNN, ms), only if it is from the last 8 hours.
    var latestHRV: Double?
    /// HRV readings from the previous 30 days (ms).
    var hrvHistory: [Double] = []
    /// Today's resting heart rate and the daily values from the previous 30 days (bpm).
    var restingHeartRateToday: Double?
    var restingHeartRateHistory: [Double] = []
    /// Hours asleep last night, and on up to 14 nights before it.
    var sleepLastNight: Double?
    var sleepHistory: [Double] = []
}

// The four numbers the model looks at. Each one says how far you are from YOUR normal,
// clamped to -3...3. Positive = the stressed direction. 0 = normal, or no data.
struct StressFeatures: Codable, Equatable {
    static let count = 4
    static let names = ["Heart rate above your normal",
                        "Heart rate variability below your normal",
                        "Less sleep than usual",
                        "Resting heart rate above your normal"]

    var values: [Double]
    var available: [Bool]

    var availableCount: Int { available.filter { $0 }.count }

    init(values: [Double], available: [Bool]) {
        precondition(values.count == Self.count && available.count == Self.count)
        self.values = values.map { StressMath.clamp($0) }
        self.available = available
    }

    init(_ r: StressReadings) {
        var values = [Double](repeating: 0, count: Self.count)
        var available = [Bool](repeating: false, count: Self.count)

        // 1. Heart rate while sitting still: last hour vs the same time of day on earlier days
        if r.recentHeartRates.count >= 3, r.heartRateHistory.count >= 30 {
            values[0] = StressMath.zScore(StressMath.mean(r.recentHeartRates), against: r.heartRateHistory, minSD: 2)
            available[0] = true
        }
        // 2. HRV: newest reading vs the last 30 days. Lower HRV goes with stress, so the sign is flipped.
        if let hrv = r.latestHRV, r.hrvHistory.count >= 5 {
            values[1] = -StressMath.zScore(hrv, against: r.hrvHistory, minSD: 3)
            available[1] = true
        }
        // 3. Sleep: hours short of your usual (7.5 h until there are 3 nights to compare with)
        if let lastNight = r.sleepLastNight {
            let usual = r.sleepHistory.count >= 3 ? StressMath.mean(r.sleepHistory) : 7.5
            values[2] = usual - lastNight
            available[2] = true
        }
        // 4. Resting heart rate: today vs the last 30 days
        if let today = r.restingHeartRateToday, r.restingHeartRateHistory.count >= 5 {
            values[3] = StressMath.zScore(today, against: r.restingHeartRateHistory, minSD: 1.5)
            available[3] = true
        }
        self.init(values: values, available: available)
    }
}

enum StressMath {
    static func mean(_ xs: [Double]) -> Double {
        xs.isEmpty ? 0 : xs.reduce(0, +) / Double(xs.count)
    }

    static func standardDeviation(_ xs: [Double]) -> Double {
        guard xs.count > 1 else { return 0 }
        let m = mean(xs)
        let variance = xs.reduce(0) { $0 + ($1 - m) * ($1 - m) } / Double(xs.count - 1)
        return variance.squareRoot()
    }

    /// How many standard deviations `x` is above the average of `history`.
    /// `minSD` stops a very steady history from turning tiny changes into huge scores.
    static func zScore(_ x: Double, against history: [Double], minSD: Double) -> Double {
        (x - mean(history)) / max(standardDeviation(history), minSD)
    }

    static func clamp(_ x: Double, limit: Double = 3) -> Double {
        min(max(x, -limit), limit)
    }

    static func sigmoid(_ z: Double) -> Double {
        1 / (1 + exp(-z))
    }

    /// Total hours covered by some time ranges, counting overlaps once
    /// (iPhone and Apple Watch can both record the same sleep).
    static func coveredHours(_ ranges: [(start: Date, end: Date)]) -> Double {
        let sorted = ranges.filter { $0.end > $0.start }.sorted { $0.start < $1.start }
        var total: TimeInterval = 0
        var current: (start: Date, end: Date)?
        for range in sorted {
            if let open = current, range.start <= open.end {
                current = (start: open.start, end: max(open.end, range.end))
            } else {
                if let open = current { total += open.end.timeIntervalSince(open.start) }
                current = range
            }
        }
        if let open = current { total += open.end.timeIntervalSince(open.start) }
        return total / 3600
    }
}
