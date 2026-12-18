import SwiftUI
import Combine

struct SeizureSeverityView: View {
    @Binding var path: [LogStep]
    @EnvironmentObject var draft: SeizureDraft

    var body: some View {
        StepScaffold(step: 5, title: "Severity",
                     heading: "How severe was it?",
                     subtitle: "Choose the option that fits best",
                     onNext: { path.append(.triggers) }) {
            VStack(spacing: 12) {
                ForEach(SeizureSeverity.allCases, id: \.self) { severity in
                    severityRow(severity)
                }
            }
        }
    }

    private func severityRow(_ severity: SeizureSeverity) -> some View {
        let isSelected = draft.severity == severity
        return Button { draft.severity = severity } label: {
            HStack(spacing: 12) {
                Image(systemName: severity.icon)
                    .foregroundColor(severity.textColor)
                    .frame(width: 40, height: 40)
                    .background(severity.background)
                    .clipShape(Circle())
                VStack(alignment: .leading, spacing: 2) {
                    Text(severity.rawValue).font(.subheadline.weight(.semibold)).foregroundColor(.primaryText)
                    Text(severity.subtitle).font(.caption).foregroundColor(.secondaryText)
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
