import SwiftUI
import Combine

struct ChooseSeizureTypeView: View {
    @Binding var path: [LogStep]
    @EnvironmentObject var draft: SeizureDraft

    var body: some View {
        StepScaffold(step: 1, title: "Choose Seizure Type",
                     heading: "What kind of seizure was it?",
                     subtitle: "Select the type that best matches what happened",
                     onNext: { path.append(.duration) }) {
            VStack(spacing: 12) {
                ForEach(SeizureType.allCases) { type in
                    typeRow(type)
                }
            }
        }
    }

    private func typeRow(_ type: SeizureType) -> some View {
        let isSelected = draft.type == type
        return Button { draft.type = type } label: {
            HStack(spacing: 12) {
                Image(systemName: type.icon)
                    .foregroundColor(.primaryPurple)
                    .frame(width: 40, height: 40)
                    .background(Color.lavenderTint)
                    .clipShape(Circle())
                VStack(alignment: .leading, spacing: 2) {
                    Text(type.rawValue).font(.subheadline.weight(.semibold)).foregroundColor(.primaryText)
                    Text(type.subtitle).font(.caption).foregroundColor(.secondaryText)
                }
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark.circle.fill").foregroundColor(.primaryPurple)
                }
            }
            .padding(14)
            .background(isSelected ? Color.lavenderTint : Color.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14)
                .stroke(isSelected ? Color.primaryPurple : Color.clear, lineWidth: 1.5))
        }
    }
}
