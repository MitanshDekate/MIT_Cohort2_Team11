import Foundation

enum StressLevel: String, Codable {
    case low = "Low", moderate = "Moderate", high = "High"

    // The cut-offs are high on purpose, so the app doesn't call people stressed too easily
    init(probability p: Double) {
        if p < 0.4 {
            self = .low
        } else if p < 0.7 {
            self = .moderate
        } else {
            self = .high
        }
    }
}

// One stress estimate, and why the model gave it
struct StressEstimate: Equatable {
    /// 0...1, how likely the model thinks it is that you are stressed right now
    let probability: Double
    let features: StressFeatures
    /// How much each feature pushed the score up (+) or down (-), in log-odds
    let contributions: [Double]
    let date: Date

    var level: StressLevel { StressLevel(probability: probability) }

    /// With fewer than two signals the estimate says very little: show "not enough data" instead
    var hasEnoughData: Bool { features.availableCount >= 2 }

    /// The signal that raised the score the most, e.g. "Less sleep than usual"
    var mainReason: String? {
        guard let i = contributions.indices.max(by: { contributions[$0] < contributions[$1] }),
              contributions[i] > 0.25 else { return nil }
        return StressFeatures.names[i]
    }
}

// Logistic regression that personalises itself to one person.
//
//   P(stressed) = sigmoid(bias + sum of weight[i] * feature[i])
//
// It starts from hand-set weights (the "prior") and takes one gradient-descent step every
// time the person says how stressed they feel, so it learns which signals matter for them.
// It is an estimate, not a diagnosis.
struct StressModel: Codable, Equatable {
    /// Starting weights, set by hand from the direction stress research reports, not fitted to data:
    /// low HRV is the strongest single sign, then raised heart rate, short sleep and raised resting heart rate.
    static let priorWeights: [Double] = [0.7, 1.0, 0.5, 0.5]
    /// With every signal at your normal the score is sigmoid(-1), about 27%, which is Low
    static let priorBias = -1.0
    static let learningRate = 0.1
    /// Pulls the weights back toward the prior so a few odd answers can't wreck the model
    static let regularisation = 0.05

    private(set) var weights = StressModel.priorWeights
    private(set) var bias = StressModel.priorBias
    private(set) var checkInsLearned = 0

    func probability(_ f: StressFeatures) -> Double {
        StressMath.sigmoid(bias + zip(weights, f.values).reduce(0) { $0 + $1.0 * $1.1 })
    }

    func estimate(_ f: StressFeatures, at date: Date = Date()) -> StressEstimate {
        StressEstimate(probability: probability(f),
                       features: f,
                       contributions: zip(weights, f.values).map { $0 * $1 },
                       date: date)
    }

    /// One gradient-descent step on the log-loss for one answer.
    /// `target` is how stressed the person said they were, from 0 (calm) to 1 (overwhelmed).
    /// Missing features are 0, so they don't move their weight.
    mutating func learn(_ f: StressFeatures, target: Double) {
        let error = min(max(target, 0), 1) - probability(f)
        for i in weights.indices {
            let gradient = error * f.values[i] - Self.regularisation * (weights[i] - Self.priorWeights[i])
            weights[i] += Self.learningRate * gradient
        }
        bias += Self.learningRate * (error - Self.regularisation * (bias - Self.priorBias))
        checkInsLearned += 1
    }

    /// Turns an answer to the stress question in "How are you feeling today?" into a target
    static func target(forCheckIn answer: String) -> Double? {
        switch answer {
        case "Calm": return 0
        case "Okay": return 0.25
        case "Tense": return 0.6
        case "Anxious": return 0.85
        case "Overwhelmed": return 1
        default: return nil
        }
    }
}
