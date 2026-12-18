import SwiftUI
import Combine

// Opened from the calendar button on Today: pick a day to see its medication, seizures and sleep
struct DayCalendarSheet: View {
    @EnvironmentObject var medications: MedicationStore
    @EnvironmentObject var seizures: SeizureStore
    @Environment(\.dismiss) private var dismiss
    @State private var day = Date()

    private var dosesText: String {
        let doses = medications.medications.flatMap { $0.doses(on: day, logs: medications.logs) }
        if doses.isEmpty { return "No doses" }
        return "\(doses.filter { $0.status == .taken }.count) of \(doses.count) taken"
    }

    private var daySeizures: [SeizureEntry] {
        seizures.entries.filter { Calendar.current.isDate($0.date, inSameDayAs: day) }
            .sorted { $0.date < $1.date }
    }

    private var sleepText: String {
        SleepSampleData.night(for: day).totalText
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    DatePicker("Day", selection: $day, in: ...Date(), displayedComponents: .date)
                        .datePickerStyle(.graphical)
                        .labelsHidden()
                }

                Section(day.text("EEEE, d MMMM")) {
                    row("Medication", icon: "pills", value: dosesText)
                    if daySeizures.isEmpty {
                        row("Seizures", icon: "waveform.path.ecg", value: "None logged")
                    }
                    ForEach(daySeizures) { entry in
                        row(entry.needsDetails ? "Seizure" : entry.type.rawValue,
                            icon: "waveform.path.ecg", value: entry.date.text("h:mm a"))
                    }
                    row("Sleep", icon: "moon.zzz", value: sleepText)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.appBackground.ignoresSafeArea())
            .navigationTitle("Calendar")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { dismiss() } label: { Image(systemName: "xmark") }
                        .accessibilityLabel("Close")
                }
            }
        }
        .tint(.primaryPurple)
        .presentationDetents([.large])
    }

    private func row(_ title: String, icon: String, value: String) -> some View {
        LabeledContent {
            Text(value).foregroundColor(.secondaryText)
        } label: {
            Label {
                Text(title).foregroundColor(.primaryText)
            } icon: {
                Image(systemName: icon).foregroundColor(.primaryPurple)
            }
        }
    }
}
