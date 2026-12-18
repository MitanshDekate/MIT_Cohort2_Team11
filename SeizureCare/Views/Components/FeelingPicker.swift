import SwiftUI
import Combine

// Rate stress, mood or fatigue with five colored buttons, one for each option.
// Tap the chosen button again to clear it.
struct FeelingPicker: View {
    let category: FeelingCategory
    @Binding var selection: String?

    var body: some View {
        HStack(alignment: .top, spacing: 4) {
            ForEach(category.options) { option in
                button(option)
            }
        }
        .padding(.vertical, 4)
        .sensoryFeedback(.selection, trigger: selection)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(category.rawValue)
    }

    private func button(_ option: FeelingOption) -> some View {
        let isSelected = selection == option.title

        return Button { selection = isSelected ? nil : option.title } label: {
            VStack(spacing: 6) {
                Image(systemName: option.symbol)
                    .font(.title3.weight(.semibold))
                    .foregroundColor(isSelected ? .white : option.color)
                    .frame(width: 48, height: 48)
                    .background(isSelected ? option.color : option.color.opacity(0.15))
                    .clipShape(Circle())
                Text(option.title)
                    .font(.caption2.weight(isSelected ? .bold : .regular))
                    .foregroundColor(isSelected ? .primaryText : .secondaryText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(option.title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
