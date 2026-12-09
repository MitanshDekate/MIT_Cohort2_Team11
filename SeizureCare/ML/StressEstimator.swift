import Foundation
import Combine

// Runs the stress model for the app: reads Apple Health, scores it, and learns from check-ins.
// It compares your body with its own normal; it is an estimate, not medical advice.
@MainActor
final class StressEstimator: ObservableObject {
    @Published private(set) var latest: StressEstimate?
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var model: StressModel

    private let reader = StressHealthReader()
    private let defaults: UserDefaults
    private static let storageKey = "stressModel.v1"
    /// The model as it was before the answer for the current reading, so a changed answer replaces it
    private var modelBeforeAnswer: (readingDate: Date, model: StressModel)?

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let data = defaults.data(forKey: Self.storageKey),
           let saved = try? JSONDecoder().decode(StressModel.self, from: data) {
            model = saved
        } else {
            model = StressModel()
        }
    }

    /// Reads the latest Health data and updates `latest`
    func refresh() async {
        guard StressHealthReader.isAvailable else {
            errorMessage = "Health data isn't available on this device."
            return
        }
        isLoading = true
        defer { isLoading = false }
        do {
            try await reader.requestAccess()
            let readings = try await reader.readings()
            latest = model.estimate(StressFeatures(readings))
            errorMessage = nil
        } catch {
            errorMessage = "Couldn't read Health data: \(error.localizedDescription)"
        }
    }

    /// Call when the person answers the stress question in "How are you feeling today?".
    /// It only learns if there is a reading from the last 2 hours to pair the answer with.
    func learn(fromCheckIn answer: String) {
        guard let current = latest,
              current.features.availableCount > 0,
              Date().timeIntervalSince(current.date) < 2 * 3600,
              let target = StressModel.target(forCheckIn: answer) else { return }

        // Changing the answer for the same reading replaces the earlier answer instead of counting twice
        if let before = modelBeforeAnswer, before.readingDate == current.date {
            model = before.model
        } else {
            modelBeforeAnswer = (readingDate: current.date, model: model)
        }
        model.learn(current.features, target: target)
        latest = model.estimate(current.features, at: current.date)
        save()
    }

    /// Forgets everything learned and goes back to the starting weights
    func resetLearning() {
        model = StressModel()
        modelBeforeAnswer = nil
        if let current = latest {
            latest = model.estimate(current.features, at: current.date)
        }
        save()
    }

    private func save() {
        if let data = try? JSONEncoder().encode(model) {
            defaults.set(data, forKey: Self.storageKey)
        }
    }
}
