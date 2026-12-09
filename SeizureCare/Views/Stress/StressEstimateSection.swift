import SwiftUI
import Combine

// "Right now" section at the top of the Stress tab: the stress model's estimate from Apple Health
struct StressEstimateSection: View {
    @EnvironmentObject var estimator: StressEstimator

    var body: some View {
        Section {
            if !estimator.isConnected {
                connectRow
            } else if let estimate = estimator.latest {
                if estimate.hasEnoughData {
                    estimateRow(estimate)
                } else {
                    notEnoughDataRow
                }
            } else if estimator.isLoading || estimator.errorMessage == nil {
                HStack(spacing: 12) {
                    ProgressView()
                    Text("Checking your Health data…")
                        .foregroundColor(.secondaryText)
                }
            } else {
                Button("Try again") {
                    Task { await estimator.refresh() }
                }
            }

            if let message = estimator.errorMessage {
                Text(message)
                    .font(.footnote)
                    .foregroundColor(.warningRed)
            }
        } header: {
            Text("Right now")
        } footer: {
            Text("An estimate from your Apple Watch data, compared with your own normal. It is not medical advice.")
        }
    }

    // Before Health access: explain what it reads, then ask
    private var connectRow: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                icon("heart.text.square", color: .primaryPurple)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Estimate your stress")
                        .font(.headline)
                        .foregroundColor(.primaryText)
                    Text("Uses heart rate, heart rate variability and sleep from your Apple Watch. It stays on your iPhone.")
                        .font(.caption)
                        .foregroundColor(.secondaryText)
                }
            }
            Button("Connect Apple Health") {
                Task { await estimator.connect() }
            }
            .buttonStyle(.borderedProminent)
            .tint(.primaryPurple)
            .disabled(estimator.isLoading)
        }
        .padding(.vertical, 4)
    }

    private func estimateRow(_ estimate: StressEstimate) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                icon("waveform.path.ecg", color: color(for: estimate.level))
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(estimate.level.rawValue) stress")
                        .font(.title3.bold())
                        .foregroundColor(.primaryText)
                    Text(reason(for: estimate))
                        .font(.subheadline)
                        .foregroundColor(.secondaryText)
                }
            }
            Text("Based on \(estimate.features.availableCount) of 4 signals · updated \(estimate.date.formatted(date: .omitted, time: .shortened))")
                .font(.caption)
                .foregroundColor(.secondaryText)
            Text(learningText)
                .font(.caption)
                .foregroundColor(.secondaryText)
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }

    private var notEnoughDataRow: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Not enough data yet")
                .font(.headline)
                .foregroundColor(.primaryText)
            Text("Wear your Apple Watch during the day and at night. The estimate needs at least 2 of: heart rate, heart rate variability, sleep and resting heart rate. If you turned off Health access, you can turn it back on in the Health app.")
                .font(.caption)
                .foregroundColor(.secondaryText)
        }
        .padding(.vertical, 4)
    }

    private func reason(for estimate: StressEstimate) -> String {
        if let reason = estimate.mainReason {
            return "Main reason: \(reason.lowercased())"
        }
        return estimate.level == .low ? "Your signals are close to your normal." : "Several small changes add up."
    }

    private var learningText: String {
        let count = estimator.model.checkInsLearned
        if count == 0 {
            return "Log your stress in “How are you feeling?” on the Today tab to personalise this."
        }
        return "Personalised from \(count) check-in\(count == 1 ? "" : "s")."
    }

    private func color(for level: StressLevel) -> Color {
        switch level {
        case .low: return .green
        case .moderate: return .orange
        case .high: return .warningRed
        }
    }

    private func icon(_ symbol: String, color: Color) -> some View {
        Image(systemName: symbol)
            .foregroundColor(color)
            .frame(width: 40, height: 40)
            .background(color.opacity(0.15))
            .clipShape(Circle())
    }
}
