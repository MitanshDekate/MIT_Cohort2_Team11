import SwiftUI
import Combine

// Shared layout for the 7 steps of logging a seizure.
// Uses the standard navigation bar: title, back button, and Next/Save in the toolbar.
struct StepScaffold<Content: View>: View {
    let step: Int
    let title: String
    let heading: String
    let subtitle: String
    var trailingTitle = "Next"
    let onNext: () -> Void
    @ViewBuilder let content: Content

    @Environment(\.dismiss) private var dismiss
    @State private var showDiscard = false
    private let totalSteps = 7

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.appBackground.ignoresSafeArea()
            BottomWave()

            VStack(alignment: .leading, spacing: 12) {
                progress
                ScrollView {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(heading).font(.title2.bold()).foregroundColor(.primaryText)
                        Text(subtitle).font(.subheadline).foregroundColor(.secondaryText)
                        content.padding(.top, 14)
                    }
                    .padding(.bottom, 40)
                }
            }
            .padding(.horizontal, 20)
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            // First step has an X (asks to discard). Other steps use the standard back button.
            if step == 1 {
                ToolbarItem(placement: .topBarLeading) {
                    Button { showDiscard = true } label: { Image(systemName: "xmark") }
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button(trailingTitle, action: onNext).fontWeight(.semibold)
            }
        }
        .alert("Discard this entry?", isPresented: $showDiscard) {
            Button("Discard Entry", role: .destructive) { dismiss() }
            Button("Keep Editing", role: .cancel) {}
        } message: {
            Text("Anything you've entered will be lost.")
        }
    }

    private var progress: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Step \(step) of \(totalSteps)").font(.caption).foregroundColor(.secondaryText)
            HStack(spacing: 4) {
                ForEach(1...totalSteps, id: \.self) { i in
                    Capsule()
                        .fill(i <= step ? Color.primaryPurple : Color.softLavender)
                        .frame(height: 3)
                }
            }
        }
    }
}
