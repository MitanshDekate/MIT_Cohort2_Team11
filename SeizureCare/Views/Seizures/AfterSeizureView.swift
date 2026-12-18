import SwiftUI
import Combine

struct AfterSeizureView: View {
    @Binding var path: [LogStep]
    @EnvironmentObject var draft: SeizureDraft
    @FocusState private var isTyping: Bool

    var body: some View {
        StepScaffold(step: 4, title: "After Seizure",
                     heading: "How did you feel after?",
                     subtitle: "Tell us a little about your recovery",
                     onNext: { path.append(.severity) }) {
            VStack(alignment: .leading, spacing: 14) {
                Stepper(value: $draft.recoveryMinutes, in: 0...240, step: 5) {
                    HStack {
                        Text("Recovery Time").font(.subheadline.weight(.semibold)).foregroundColor(.primaryText)
                        Spacer()
                        Text("\(draft.recoveryMinutes) min").foregroundColor(.primaryPurple)
                    }
                }
                .cardStyle()

                Text("Awareness").font(.headline).foregroundColor(.primaryText)
                VStack(alignment: .leading, spacing: 14) {
                    ForEach(SeizureOptions.awareness, id: \.self) { item in
                        ChoiceRow(title: item, isSelected: draft.awareness == item) {
                            draft.awareness = item
                        }
                    }
                }
                .cardStyle()

                Text("Post-Seizure Symptoms").font(.headline).foregroundColor(.primaryText)
                VStack(alignment: .leading, spacing: 14) {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())],
                              alignment: .leading, spacing: 14) {
                        ForEach(SeizureOptions.postSymptoms, id: \.self) { item in
                            ChoiceRow(title: item, isSelected: draft.postSymptoms.contains(item),
                                      isCheckbox: true) {
                                draft.postSymptoms.toggle(item)
                            }
                        }
                    }
                    // Type your own symptom when "Other" is ticked
                    if draft.postSymptoms.contains("Other") {
                        TextField("Describe the symptom", text: $draft.otherSymptom)
                            .textFieldStyle(.roundedBorder)
                            .focused($isTyping)
                            .submitLabel(.done)
                            .onSubmit { isTyping = false }
                    }
                }
                .cardStyle()
            }
        }
    }
}
