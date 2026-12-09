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
    /// True once the person has tapped "Connect Apple Health". Until then nothing reads Health data.
    @Published private(set) var isConnected: Bool

    private let reader = StressHealthReader()
    private let defaults: UserDefaults
    private static let storageKey = "stressModel.v1"
    private static let connectedKey = "stressModel.healthConnected"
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
        isConnected = defaults.bool(forKey: Self.connectedKey)
    }

    /// Shows the Health permission sheet (iOS only shows it once), then takes a first reading
    func connect() async {
        guard !isLoading, canUseHealth() else { return }
        isLoading = true
        do {
            try await reader.requestAccess()
        } catch {
            isLoading = false
            errorMessage = "Couldn't connect to Apple Health: \(error.localizedDescription)"
            return
        }
        isLoading = false
        isConnected = true
        defaults.set(true, forKey: Self.connectedKey)
        await refresh()
    }

    /// Takes a new reading. Does nothing until the person has connected Apple Health.
    func refresh() async {
        guard isConnected, !isLoading, canUseHealth() else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            let readings = try await reader.readings()
            latest = model.estimate(StressFeatures(readings))
            errorMessage = nil
        } catch {
            errorMessage = "Couldn't read Apple Health: \(error.localizedDescription)"
        }
    }

    /// Call when the person saves a new stress answer in "How are you feeling?".
    /// Takes a fresh reading if the last one is over 30 minutes old, then learns from the answer.
    func learn(fromCheckIn answer: String) async {
        let isFresh = latest.map { Date().timeIntervalSince($0.date) < 30 * 60 } ?? false
        if !isFresh {
            await refresh()
        }
        learnFromLatestReading(answer)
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

    // Pairs the answer with the latest reading, if it is from the last 2 hours and has some data
    private func learnFromLatestReading(_ answer: String) {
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

    private func canUseHealth() -> Bool {
        guard StressHealthReader.isAvailable else {
            errorMessage = "Apple Health isn't available on this device."
            return false
        }
        guard StressHealthReader.isConfigured else {
            errorMessage = "Apple Health isn't set up in this build yet (see docs/stress-model.md)."
            return false
        }
        return true
    }

    private func save() {
        if let data = try? JSONEncoder().encode(model) {
            defaults.set(data, forKey: Self.storageKey)
        }
    }
}
