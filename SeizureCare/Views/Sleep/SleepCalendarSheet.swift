import SwiftUI
import Combine

// Pick a past date to see that night's sleep
struct SleepCalendarSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var date = Date()
    let onSelect: (Date) -> Void

    var body: some View {
        NavigationStack {
            VStack {
                DatePicker("Night", selection: $date, in: ...Date(), displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .tint(.primaryPurple)
                    .padding()
                    .background(Color.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                Spacer()
            }
            .padding(20)
            .waveBackground()
            .navigationTitle("Sleep History")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { dismiss() } label: { Image(systemName: "xmark") }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("View") {
                        onSelect(date)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
        .tint(.primaryPurple)
        .presentationDetents([.large])
    }
}
