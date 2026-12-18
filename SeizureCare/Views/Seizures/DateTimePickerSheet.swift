import SwiftUI
import Combine

// Sheet for choosing when the seizure happened (no future dates)
struct DateTimePickerSheet: View {
    @Binding var date: Date
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 16) {
            Text("Date & Time").font(.headline).foregroundColor(.primaryText)
                .padding(.top, 8)

            DatePicker("", selection: $date, in: ...Date(),
                       displayedComponents: [.date, .hourAndMinute])
                .datePickerStyle(.graphical)
                .labelsHidden()
                .tint(.primaryPurple)
                .padding(8)
                .background(Color.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 16))

            Spacer()
            Button { dismiss() } label: {
                Text("Done")
                    .font(.headline).foregroundColor(.white)
                    .frame(maxWidth: .infinity).frame(height: 50)
                    .background(Color.primaryPurple)
                    .clipShape(Capsule())
            }
        }
        .padding(20)
        .background(Color.appBackground.ignoresSafeArea())
        .presentationDetents([.large])
    }
}
