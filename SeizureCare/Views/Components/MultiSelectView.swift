import SwiftUI
import Combine

// A list where several options can be ticked (used inside the edit sheet).
// A Done button appears in the toolbar once the selection has changed.
struct MultiSelectView: View {
    let title: String
    let options: [String]
    @Binding var selection: Set<String>
    @Environment(\.dismiss) private var dismiss
    @State private var hasChanged = false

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
        .onChange(of: selection) { _, _ in hasChanged = true }
        .toolbar {
            if hasChanged {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }.fontWeight(.semibold)
                }
            }
        }
    }
}
