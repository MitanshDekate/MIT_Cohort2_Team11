import SwiftUI
import Combine

struct SeizureLoggedView: View {
    var onFinish: (_ viewDetails: Bool) -> Void
    @EnvironmentObject var draft: SeizureDraft

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.appBackground.ignoresSafeArea()
            BottomWave()

            ScrollView {
                VStack(spacing: 12) {
                    Image(systemName: "checkmark")
                        .font(.system(size: 44, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 120, height: 120)
                        .background(Color.primaryPurple)
                        .clipShape(Circle())
                        .padding(8)
                        .background(Color.lavenderTint)
                        .clipShape(Circle())
                        .padding(.top, 40)

                    Text("Seizure Logged").font(.title2.bold()).foregroundColor(.primaryText)
                    Text("Your entry has been saved safely.\nEvery step toward yourself counts.")
                        .font(.subheadline).multilineTextAlignment(.center)
                        .foregroundColor(.secondaryText)

                    summaryCard(draft.makeEntry())

                    Button { onFinish(true) } label: {
                        Text("View Details")
                            .font(.headline).foregroundColor(.primaryPurple)
                            .frame(maxWidth: .infinity).frame(height: 50)
                            .background(Color.cardBackground)
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(Color.softLavender, lineWidth: 1))
                    }
                    Button { onFinish(false) } label: {
                        Text("Back to Diary")
                            .font(.headline).foregroundColor(.white)
                            .frame(maxWidth: .infinity).frame(height: 50)
                            .background(Color.primaryPurple)
                            .clipShape(Capsule())
                    }
                }
                .padding(.horizontal, 20)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden(true)
    }

    private func summaryCard(_ entry: SeizureEntry) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(entry.type.shortName + " seizure").font(.headline).foregroundColor(.primaryText)
                Spacer()
                SeverityBadge(severity: entry.severity)
            }
            Text(entry.date.text("MMM d, yyyy • h:mm a")).font(.caption).foregroundColor(.secondaryText)
            HStack {
                stat("Duration", entry.durationSeconds.asDuration)
                Spacer()
                stat("Recovery", "\(entry.recoveryMinutes) min")
                Spacer()
            }
            Divider()
            Text("\(entry.duringText) · \(entry.triggersText)")
                .font(.caption).foregroundColor(.secondaryText)
        }
        .cardStyle()
        .padding(.vertical, 8)
    }

    private func stat(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.caption).foregroundColor(.secondaryText)
            Text(value).font(.subheadline.weight(.semibold)).foregroundColor(.primaryText)
        }
    }
}
