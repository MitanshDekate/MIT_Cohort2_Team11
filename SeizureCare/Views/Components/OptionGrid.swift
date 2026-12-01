import SwiftUI
import Combine

// Grid of tappable tiles. Tapped tiles are added to / removed from `selected`.
struct OptionGrid: View {
    let options: [Option]
    let columns: Int
    @Binding var selected: Set<String>

    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: columns),
                  spacing: 10) {
            ForEach(options, id: \.title) { option in
                let isOn = selected.contains(option.title)
                Button { selected.toggle(option.title) } label: {
                    VStack(spacing: 8) {
                        Image(systemName: option.icon).font(.title2).frame(height: 30)
                        Text(option.title)
                            .font(.footnote)
                            .multilineTextAlignment(.center)
                    }
                    .foregroundColor(isOn ? .primaryPurple : .primaryText)
                    .frame(maxWidth: .infinity, minHeight: 84)
                    .background(isOn ? Color.lavenderTint : Color.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12)
                        .stroke(isOn ? Color.primaryPurple : Color.softLavender, lineWidth: 1))
                    .overlay(alignment: .topTrailing) {
                        if isOn {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.primaryPurple)
                                .padding(6)
                        }
                    }
                }
            }
        }
    }
}
