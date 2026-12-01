import SwiftUI
import Combine

struct DuringSeizureView: View {
    @Binding var path: [LogStep]
    @EnvironmentObject var draft: SeizureDraft

    var body: some View {
        StepScaffold(step: 3, title: "During Seizure",
                     heading: "What happened during the seizure?",
                     subtitle: "Select everything that you remember",
                     onNext: { path.append(.after) }) {
            OptionGrid(options: SeizureOptions.during, columns: 2,
                       selected: $draft.duringSelections)
        }
    }
}
