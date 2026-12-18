import SwiftUI
import Combine

struct MedicationAddedView: View {
    let name: String
    let onView: () -> Void
    let onAddAnother: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            Spacer()
            Image(systemName: "checkmark")
                .font(.system(size: 44, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 120, height: 120)
                .background(Color.primaryPurple)
                .clipShape(Circle())
                .padding(8)
                .background(Color.lavenderTint)
                .clipShape(Circle())

            Text("Medication Added").font(.title2.bold()).foregroundColor(.primaryText)
                .padding(.top, 12)
            Text("\(name) has been added to your medication list")
                .font(.subheadline).multilineTextAlignment(.center)
                .foregroundColor(.secondaryText)
            Spacer()

            Button(action: onView) { Text("View Medication").frame(maxWidth: .infinity) }
                .buttonStyle(.borderedProminent)
            Button(action: onAddAnother) { Text("Add Another").frame(maxWidth: .infinity) }
                .buttonStyle(.bordered)
        }
        .controlSize(.large)
        .padding(.horizontal, 20)
        .padding(.bottom, 40)
        .waveBackground()
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
    }
}
