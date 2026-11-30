import WidgetKit
import SwiftUI
import Combine
import AppIntents

// WIDGET TARGET ONLY (do not add this file to the app target).
// Shows the next unlogged dose with Taken / Skip buttons.

struct DoseEntry: TimelineEntry {
    let date: Date
    let dose: Dose?
}

struct DoseProvider: TimelineProvider {
    func placeholder(in context: Context) -> DoseEntry { DoseEntry(date: Date(), dose: nil) }

    func getSnapshot(in context: Context, completion: @escaping (DoseEntry) -> Void) {
        completion(DoseEntry(date: Date(), dose: nextDose()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<DoseEntry>) -> Void) {
        let entry = DoseEntry(date: Date(), dose: nextDose())
        let refresh = Date().addingTimeInterval(15 * 60)
        completion(Timeline(entries: [entry], policy: .after(refresh)))
    }

    // Earliest dose today that hasn't been logged yet (overdue doses count too)
    private func nextDose() -> Dose? {
        let medications = SharedStorage.loadMedications() ?? []
        let logs = SharedStorage.loadLogs()
        var pending: [Dose] = []
        for medication in medications {
            for dose in medication.doses(on: Date(), logs: logs) {
                if dose.status == .upcoming || dose.status == .missed { pending.append(dose) }
            }
        }
        pending.sort { $0.scheduled < $1.scheduled }
        return pending.first
    }
}

// Skip and Taken buttons
struct DoseButtons: View {
    let dose: Dose

    private var skipIntent: LogDoseIntent {
        LogDoseIntent(medicationID: dose.medicationID.uuidString, scheduled: dose.scheduled, taken: false)
    }
    private var takenIntent: LogDoseIntent {
        LogDoseIntent(medicationID: dose.medicationID.uuidString, scheduled: dose.scheduled, taken: true)
    }

    var body: some View {
        HStack {
            Button(intent: skipIntent) {
                Text("Skip").frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)

            Button(intent: takenIntent) {
                Text("Taken").frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
        }
        .controlSize(.small)
        .tint(Color.primaryPurple)
    }
}

// Widget content when there is a dose to log
struct NextDoseView: View {
    let dose: Dose

    private var detailText: String {
        let time = dose.scheduled.formatted(date: .omitted, time: .shortened)
        return "\(dose.strengthText) • \(time)"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Label("Next dose", systemImage: "pills.fill")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.primaryPurple)
            Text(dose.medicationName)
                .font(.headline)
                .lineLimit(1)
            Text(detailText)
                .font(.caption)
                .foregroundStyle(.secondary)
            if dose.status == .missed {
                Text("Overdue")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(Color.warningRed)
            }
            Spacer(minLength: 0)
            DoseButtons(dose: dose)
        }
    }
}

// Widget content when everything is logged
struct AllDoneView: View {
    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: "checkmark.circle.fill")
                .font(.largeTitle)
                .foregroundStyle(Color.primaryPurple)
            Text("All doses logged").font(.headline)
            Text("Nothing left for today").font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct MedicationWidgetView: View {
    let entry: DoseEntry

    var body: some View {
        if let dose = entry.dose {
            NextDoseView(dose: dose)
        } else {
            AllDoneView()
        }
    }
}

@main
struct MedicationWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "MedicationWidget", provider: DoseProvider()) { entry in
            MedicationWidgetView(entry: entry)
                .containerBackground(Color.appBackground, for: .widget)
        }
        .configurationDisplayName("Medication")
        .description("Log your next dose as taken or skipped.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
