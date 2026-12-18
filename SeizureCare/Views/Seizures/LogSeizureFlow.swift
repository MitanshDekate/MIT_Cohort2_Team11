import SwiftUI
import Combine

// The screens after "Choose Seizure Type", in order
enum LogStep: Hashable {
    case duration, during, after, severity, triggers, review, confirmation
}

// Presents the 7-step flow for logging a new seizure.
// onDone is called with the entry's id if the user taps "View Details".
struct LogSeizureFlow: View {
    @StateObject private var draft: SeizureDraft
    @State private var path: [LogStep] = []
    let onDone: (_ openEntryID: UUID?) -> Void

    init(onDone: @escaping (UUID?) -> Void) {
        _draft = StateObject(wrappedValue: SeizureDraft())
        self.onDone = onDone
    }

    var body: some View {
        NavigationStack(path: $path) {
            ChooseSeizureTypeView(path: $path)
                .navigationDestination(for: LogStep.self) { step in
                    switch step {
                    case .duration:     SeizureDurationView(path: $path)
                    case .during:       DuringSeizureView(path: $path)
                    case .after:        AfterSeizureView(path: $path)
                    case .severity:     SeizureSeverityView(path: $path)
                    case .triggers:     TriggersInterventionsView(path: $path)
                    case .review:       ReviewSaveView(path: $path)
                    case .confirmation:
                        SeizureLoggedView { viewDetails in
                            onDone(viewDetails ? draft.makeEntry().id : nil)
                        }
                    }
                }
        }
        .environmentObject(draft)
    }
}
