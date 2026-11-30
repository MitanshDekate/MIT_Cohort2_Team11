import SwiftUI
import Combine

struct TriggersInterventionsView: View {
    @Binding var path: [LogStep]
    @EnvironmentObject var draft: SeizureDraft

    var body: some View {
        StepScaffold(step: 6, title: "Triggers & interventions",
                     heading: "What might have triggered it?",
                     subtitle: "Select all that may have played a part",
                     onNext: { path.append(.review) }) {
            VStack(alignment: .leading, spacing: 10) {
                OptionGrid(options: SeizureOptions.triggers, columns: 3,
                           selected: $draft.triggers)

                Text("Actions taken").font(.title3.bold()).foregroundColor(.primaryText)
                    .padding(.top, 14)
                Text("What helped during the seizure")
                    .font(.subheadline).foregroundColor(.secondaryText)

                OptionGrid(options: SeizureOptions.actions, columns: 2,
                           selected: $draft.actions)
                    .padding(.top, 4)
            }
        }
    }
}
