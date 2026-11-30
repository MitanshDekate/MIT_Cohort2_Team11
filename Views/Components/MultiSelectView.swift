import SwiftUI
import Combine

// A list where several options can be ticked (used inside the edit sheet)
struct MultiSelectView: View {
    let title: String
    let options: [String]
    @Binding var selection: Set<String>

    var body: some View {
        List(options, id: \.self) { option in
            Button { selection.toggle(option) } label: {
                HStack {
                    Text(option).foregroundColor(.primaryText)
                    Spacer()
                    if selection.contains(option) {
                        Image(systemName: "checkmark").foregroundColor(.primaryPurple)
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .waveBackground()
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
