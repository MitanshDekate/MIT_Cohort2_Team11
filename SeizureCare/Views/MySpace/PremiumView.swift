import SwiftUI
import Combine

// Shows the Premium offer until it is unlocked, then the EEG scanner.
// PROTOTYPE: "Try Premium" just switches the feature on, no payment is taken.
struct PremiumGate: View {
    @EnvironmentObject var premium: PremiumStore

    var body: some View {
        if premium.isPremium {
            EEGScanView()
        } else {
            PremiumView { premium.isPremium = true }
        }
    }
}

struct PremiumView: View {
    let onUnlock: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Image(systemName: "sparkles")
                    .font(.system(size: 44))
                    .foregroundColor(.primaryPurple)
                    .frame(width: 100, height: 100)
                    .background(Color.lavenderTint)
                    .clipShape(Circle())
                    .padding(.top, 24)

                Text("SeizureCare Premium").font(.title2.bold()).foregroundColor(.primaryText)
                Text("Scan your EEG graphs and get insights and infographics.")
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.secondaryText)

                VStack(alignment: .leading, spacing: 16) {
                    Label("Scan EEG graphs from your photos", systemImage: "doc.viewfinder")
                    Label("Brain-wave band infographics", systemImage: "chart.bar.xaxis")
                    Label("Easy-to-read insights", systemImage: "text.magnifyingglass")
                }
                .foregroundColor(.primaryText)
                .cardStyle()

                Button(action: onUnlock) {
                    Text("Try Premium").frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .background(Color.appBackground.ignoresSafeArea())
        .navigationTitle("Premium")
        .navigationBarTitleDisplayMode(.inline)
    }
}
