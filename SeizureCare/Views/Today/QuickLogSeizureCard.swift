import SwiftUI
import Combine

// Logs a seizure for right now in one tap (after a confirmation).
// After that, "Add details" opens a sheet to edit the logged seizure.
struct QuickLogSeizureCard: View {
    @EnvironmentObject var seizures: SeizureStore
    @State private var showConfirm = false
    @State private var editing: SeizureEntry?
    @State private var lastLogged: Date?

    var body: some View {
        let logged = seizures.quickLogToFinish

        VStack(alignment: .leading, spacing: 4) {
            Label {
                Text("Quick Log").foregroundColor(.secondaryText)
            } icon: {
                Image(systemName: "bolt.fill").foregroundColor(.warningRed)
            }
            .font(.subheadline)

            Text("Seizure").font(.title.bold()).foregroundColor(.primaryText)
            Text(logged.map { "Logged at \($0.date.text("h:mm a"))." } ?? "Log it now, add the details later.")
                .font(.caption)
                .foregroundColor(.secondaryText)
                .multilineTextAlignment(.leading)

            Spacer(minLength: 8)

            VStack(spacing: 8) {
                // Only there while a quick log from today has no details
                if let logged {
                    Button { editing = logged } label: {
                        Text("Add details")
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(.primaryPurple)
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .background(Color.lavenderTint)
                            .clipShape(Capsule())
                    }
                }
                Button { showConfirm = true } label: {
                    Text("Log now")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .background(Color.primaryPurple)
                        .clipShape(Capsule())
                }
            }
            .buttonStyle(.plain)
        }
        .frame(maxHeight: .infinity, alignment: .topLeading)
        .cardStyle()
        .alert("Log a seizure now?", isPresented: $showConfirm) {
            Button("Log Seizure") {
                withAnimation { seizures.quickLog() }
                lastLogged = Date()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This saves a seizure for right now. You can add the details later.")
        }
        .sheet(item: $editing) { entry in
            EditSeizureSheet(entry: entry) { seizures.save($0) }
        }
        .sensoryFeedback(.success, trigger: lastLogged)
    }
}
