import SwiftUI
import Combine

// Radio button or checkbox row
struct ChoiceRow: View {
    let title: String
    let isSelected: Bool
    var isCheckbox = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .foregroundColor(isSelected ? .primaryPurple : .secondaryText)
                Text(title).font(.subheadline).foregroundColor(.primaryText)
                Spacer(minLength: 0)
            }
        }
    }

    private var icon: String {
        if isCheckbox { return isSelected ? "checkmark.square.fill" : "square" }
        return isSelected ? "largecircle.fill.circle" : "circle"
    }
}
