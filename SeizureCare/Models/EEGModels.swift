import SwiftUI
import Combine

struct BandPower: Identifiable {
    let id = UUID()
    let name: String
    let range: String
    let percent: Int
}

struct SignalPoint: Identifiable {
    let id: Int
    let seconds: Double
    let microvolts: Double
}

// Result of scanning an EEG graph.
// PROTOTYPE: the numbers are sample data made from the picked image's size, not a real reading.
struct EEGAnalysis {
    let bands: [BandPower]
    let signal: [SignalPoint]

    var dominant: BandPower { bands.max { $0.percent < $1.percent } ?? bands[0] }
    var slowPercent: Int { bands[0].percent + bands[1].percent }   // Delta + Theta
    var fastPercent: Int { bands[3].percent + bands[4].percent }   // Beta + Gamma
    var amplitude: Int { Int(signal.map { abs($0.microvolts) }.max() ?? 0) }

    static func sample(seed: Int) -> EEGAnalysis {
        let names = [("Delta", "0.5–4 Hz"), ("Theta", "4–8 Hz"), ("Alpha", "8–13 Hz"),
                     ("Beta", "13–30 Hz"), ("Gamma", "30+ Hz")]

        var weights = [18, 14, 34, 22, 12]
        for index in weights.indices { weights[index] += (seed / (index + 1)) % 9 }
        let total = weights.reduce(0, +)
        var percents = weights.map { $0 * 100 / total }
        percents[2] += 100 - percents.reduce(0, +)   // make the shares add up to 100

        let bands = zip(names, percents).map { BandPower(name: $0.0, range: $0.1, percent: $1) }

        let phase = Double(seed % 360) * .pi / 180
        let signal = (0..<200).map { index -> SignalPoint in
            let t = Double(index) * 0.05   // 10 seconds
            let value = 22 * sin(2 * .pi * 10 * t + phase) + 12 * sin(2 * .pi * 4 * t) + 6 * sin(2 * .pi * 22 * t)
            return SignalPoint(id: index, seconds: t, microvolts: value)
        }
        return EEGAnalysis(bands: bands, signal: signal)
    }
}
