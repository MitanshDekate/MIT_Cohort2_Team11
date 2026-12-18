import SwiftUI
import Combine

// Shown after every activity
struct SessionCompleteView: View {
    let result: SessionResult
    let onGo: (StressHub) -> Void
    @State private var feeling: String?

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Image(systemName: "checkmark")
                    .font(.system(size: 40, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 100, height: 100)
                    .background(Color.primaryPurple)
                    .clipShape(Circle())
                    .padding(8)
                    .background(Color.lavenderTint)
                    .clipShape(Circle())

                Text("Well done. You took time for yourself.")
                    .font(.title3.bold())
                    .multilineTextAlignment(.center)
                    .foregroundColor(.primaryText)

                VStack(spacing: 12) {
                    LabeledContent("Activity", value: result.activity)
                    Divider()
                    LabeledContent("Time", value: "\(result.minutes) min")
                    Divider()
                    LabeledContent(result.detailTitle, value: result.detailValue)
                }
                .cardStyle()

                VStack(alignment: .leading, spacing: 12) {
                    Text("How do you feel now?").font(.headline).foregroundColor(.primaryText)
                    FeelingPicker(category: .stress, selection: $feeling)
                        .cardStyle()
                }
                .padding(.top, 4)

                Button { onGo(result.hub) } label: {
                    Text("Back to \(result.hub.title)").frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)

                Button { onGo(result.next) } label: {
                    Text("Continue with next").frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)

                Text("Every small moment of care counts.")
                    .font(.caption).foregroundColor(.secondaryText)
            }
            .controlSize(.large)
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .background(Color.appBackground.ignoresSafeArea())
        .navigationTitle("Session Complete")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .tabBar)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button { onGo(result.hub) } label: { Image(systemName: "chevron.left") }
                    .accessibilityLabel("Back")
            }
        }
    }
}
