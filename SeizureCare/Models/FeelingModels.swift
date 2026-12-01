import SwiftUI
import Combine

struct FeelingOption: Identifiable {
    let title: String
    let symbol: String
    let color: Color
    var id: String { title }
}

// The three things you can rate in "How are you feeling today?"
enum FeelingCategory: String, CaseIterable, Identifiable {
    case stress = "Stress", mood = "Mood", fatigue = "Fatigue"
    var id: String { rawValue }

    var options: [FeelingOption] {
        switch self {
        case .stress:
            return [FeelingOption(title: "Calm", symbol: "face.smiling", color: .green),
                    FeelingOption(title: "Okay", symbol: "circle", color: .indigo),
                    FeelingOption(title: "Tense", symbol: "cloud", color: .orange),
                    FeelingOption(title: "Anxious", symbol: "waveform", color: .pink),
                    FeelingOption(title: "Overwhelmed", symbol: "exclamationmark.circle", color: .red)]
        case .mood:
            return [FeelingOption(title: "Exhausted", symbol: "moon", color: .pink),
                    FeelingOption(title: "Sad", symbol: "cloud.rain", color: .orange),
                    FeelingOption(title: "Neutral", symbol: "minus", color: .gray),
                    FeelingOption(title: "Okay", symbol: "circle", color: .indigo),
                    FeelingOption(title: "Happy", symbol: "sun.max", color: .green)]
        case .fatigue:
            return [FeelingOption(title: "Rested", symbol: "battery.100percent", color: .green),
                    FeelingOption(title: "Fine", symbol: "battery.75percent", color: .mint),
                    FeelingOption(title: "Tired", symbol: "battery.50percent", color: .orange),
                    FeelingOption(title: "Drained", symbol: "battery.25percent", color: .pink),
                    FeelingOption(title: "Exhausted", symbol: "battery.0percent", color: .red)]
        }
    }
}

// Today's answers (sample data to start with)
class FeelingStore: ObservableObject {
    @Published var today: [FeelingCategory: String] = [.stress: "Calm", .mood: "Okay"]

    // Stress shown in the Today rings: a word and how full the ring is
    var stressLevel: (text: String, progress: Double)? {
        guard let answer = today[.stress] else { return nil }
        switch answer {
        case "Calm", "Okay": return ("Low", 0.33)
        case "Tense": return ("Moderate", 0.66)
        default: return ("High", 1.0)
        }
    }
}
