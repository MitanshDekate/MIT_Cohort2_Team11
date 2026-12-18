import SwiftUI
import Combine

struct ReviewSaveView: View {
    @Binding var path: [LogStep]
    @EnvironmentObject var draft: SeizureDraft
    @EnvironmentObject var store: SeizureStore
    @State private var showEdit = false
    @State private var showDatePicker = false

    var body: some View {
        let entry = draft.makeEntry()

        StepScaffold(step: 7, title: "Review & Save",
                     heading: "Your entry, at a glance",
                     subtitle: "Take a moment to check the details",
                     trailingTitle: "Save",
                     onNext: save) {
            // Tap a row to edit everything on one screen. Date & Time opens its own picker.
            VStack(spacing: 0) {
                row("Seizure Type", entry.type.shortName) { showEdit = true }
                row("Severity", entry.severity.rawValue) { showEdit = true }
                row("Date & Time", entry.date.text("MMM d, yyyy · h:mm a")) { showDatePicker = true }
                row("Duration", entry.durationSeconds.asDuration) { showEdit = true }
                row("During", entry.duringText) { showEdit = true }
                row("After", entry.afterText) { showEdit = true }
                row("Triggers", entry.triggersText, showDivider: false) { showEdit = true }
            }
            .background(Color.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
        .sheet(isPresented: $showEdit) {
            EditSeizureSheet(entry: draft.makeEntry()) { draft.load($0) }
        }
        .sheet(isPresented: $showDatePicker) {
            DateTimePickerSheet(date: $draft.date)
        }
    }

    private func save() {
        store.save(draft.makeEntry())
        path.append(.confirmation)
    }

    private func row(_ label: String, _ value: String, showDivider: Bool = true,
                     action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 0) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(label).font(.caption).foregroundColor(.secondaryText)
                        Text(value).font(.subheadline.weight(.medium))
                            .foregroundColor(.primaryText)
                            .multilineTextAlignment(.leading)
                    }
                    Spacer()
                    GlassChevron()
                }
                .padding(16)
                if showDivider { Divider().padding(.leading, 16) }
            }
        }
    }
}
