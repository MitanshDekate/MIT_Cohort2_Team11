import SwiftUI
import Combine

// Row of five tappable feelings (icon tile + label)
struct FeelingTiles: View {
    let category: FeelingCategory
    let selection: String?
    let onSelect: (String) -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            ForEach(category.options) { option in
                let isSelected = selection == option.title
                Button { onSelect(option.title) } label: {
                    VStack(spacing: 6) {
                        Image(systemName: option.symbol)
                            .font(.title3)
                            .foregroundColor(option.color)
                            .frame(maxWidth: .infinity, minHeight: 56)
                            .background(option.color.opacity(0.15))
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                            .overlay(RoundedRectangle(cornerRadius: 14)
                                .stroke(Color.primaryPurple, lineWidth: isSelected ? 2.5 : 0))
                        Text(option.title)
                            .font(.caption2.weight(isSelected ? .semibold : .regular))
                            .foregroundColor(isSelected ? .primaryPurple : .secondaryText)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
            }
        }
    }
}
