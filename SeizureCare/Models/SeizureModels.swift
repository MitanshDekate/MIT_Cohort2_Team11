import SwiftUI
import Combine

// MARK: - Helpers
extension Date {
    func text(_ format: String) -> String {
        let f = DateFormatter()
        f.dateFormat = format
        return f.string(from: self)
    }
}

extension Int {
    // 135 -> "2m 15s", 60 -> "1m", 20 -> "20s"
    var asDuration: String {
        if self < 60 { return "\(self)s" }
        return self % 60 == 0 ? "\(self / 60)m" : "\(self / 60)m \(self % 60)s"
    }
}

extension Set where Element == String {
    mutating func toggle(_ item: String) {
        if contains(item) { remove(item) } else { insert(item) }
    }
}

// MARK: - Severity and type
enum SeizureSeverity: String, CaseIterable, Codable {
    case mild = "Mild", moderate = "Moderate", severe = "Severe"

    var subtitle: String {
        switch self {
        case .mild: return "Brief, with little disruption"
        case .moderate: return "Noticeable, needed rest to recover"
        case .severe: return "Intense, needed help or medical attention"
        }
    }
    var icon: String {
        switch self {
        case .mild: return "gauge.with.dots.needle.33percent"
        case .moderate: return "gauge.with.dots.needle.50percent"
        case .severe: return "gauge.with.dots.needle.67percent"
        }
    }

    var textColor: Color {
        switch self {
        case .mild: return .green
        case .moderate: return .orange
        case .severe: return .warningRed
        }
    }
    var background: Color {
        switch self {
        case .mild: return Color.green.opacity(0.15)
        case .moderate: return Color.orange.opacity(0.15)
        case .severe: return .warningBackground
        }
    }
}

enum SeizureType: String, CaseIterable, Identifiable, Codable {
    case focal = "Focal Seizure"
    case absence = "Absence Seizure"
    case tonicClonic = "Tonic Clonic"
    case other = "Others / Not Sure"

    var id: String { rawValue }

    var subtitle: String {
        switch self {
        case .focal: return "Localised in one part of the brain"
        case .absence: return "Brief loss of awareness"
        case .tonicClonic: return "Full body convulsion"
        case .other: return "Choose manually or skip"
        }
    }
    var icon: String {
        switch self {
        case .focal: return "brain.head.profile"
        case .absence: return "face.dashed"
        case .tonicClonic: return "figure.stand"
        case .other: return "questionmark.circle"
        }
    }
    var shortName: String { rawValue.replacingOccurrences(of: " Seizure", with: "") }
}

// MARK: - Entry
struct SeizureEntry: Identifiable, Codable {
    var id = UUID()
    var type: SeizureType
    var severity: SeizureSeverity
    var date: Date
    var durationSeconds: Int
    var recoveryMinutes: Int
    var awareness: String
    var during: [String]
    var postSymptoms: [String]
    var triggers: [String]
    var actions: [String]
    var needsDetails = false   // true for a quick log that has no details yet

    var duringText: String { during.isEmpty ? "None" : during.joined(separator: ", ") }
    var triggersText: String { triggers.isEmpty ? "None" : triggers.joined(separator: ", ") }
    var symptomsText: String { postSymptoms.isEmpty ? "None" : postSymptoms.joined(separator: ", ") }
    var actionsText: String { actions.isEmpty ? "None" : actions.joined(separator: ", ") }
    var afterText: String {
        ([ "\(recoveryMinutes) min", awareness ] + postSymptoms).joined(separator: " · ")
    }
}

// MARK: - Selectable options used in the log flow
struct Option {
    let title: String
    let icon: String
}

enum SeizureOptions {
    static let during = [
        Option(title: "Staring", icon: "eye"),
        Option(title: "Shaking", icon: "waveform.path.ecg"),
        Option(title: "Stiff body", icon: "figure.stand"),
        Option(title: "Eye fluttering", icon: "eye.half.closed"),
        Option(title: "Twitching", icon: "hand.raised"),
        Option(title: "Loss of awareness", icon: "person.crop.circle.badge.questionmark"),
        Option(title: "Unusual sensations", icon: "bolt"),
        Option(title: "Not sure", icon: "questionmark.circle")
    ]
    static let awareness = ["Fully aware", "Confused", "Unable to recall", "Lost consciousness"]
    static let postSymptoms = ["Headache", "Fatigue", "Nausea", "Soreness", "Other"]
    static let triggers = [
        Option(title: "Missed meds", icon: "pills"),
        Option(title: "Poor sleep", icon: "moon.zzz"),
        Option(title: "Stress", icon: "bolt.heart"),
        Option(title: "Illness / fever", icon: "thermometer.medium"),
        Option(title: "Bright lights", icon: "sun.max"),
        Option(title: "Unsure", icon: "questionmark.circle")
    ]
    static let actions = [
        Option(title: "Rest / sleep", icon: "bed.double"),
        Option(title: "Medication", icon: "pills"),
        Option(title: "Called someone", icon: "person.2"),
        Option(title: "Medical help", icon: "cross.case")
    ]
}
