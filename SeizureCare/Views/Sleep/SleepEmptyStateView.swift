import SwiftUI
import Combine

struct SleepEmptyStateView: View {
    var onConnect: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            // Placeholder illustration (swap for a custom asset later)
            ZStack {
                Circle().fill(Color.lavenderTint).frame(width: 180, height: 180)
                Image(systemName: "moon.zzz.fill")
                    .font(.system(size: 80))
                    .foregroundStyle(Color.gradientPurple)
            }

            Text("No sleep data yet")
                .font(.title3.bold())
                .foregroundColor(.primaryText)
                .padding(.top, 32)
            Text("Track your sleep to understand how it affects your seizures and overall wellbeing.")
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundColor(.secondaryText)
                .padding(.top, 8)
                .padding(.horizontal, 24)
            Spacer()

            Button(action: onConnect) {
                HStack {
                    Text("Connect with Apple Watch")
                    Image(systemName: "arrow.right")
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(Color.primaryPurple)
                .clipShape(Capsule())
            }
            .padding(.bottom, 16)
        }
        .padding(.horizontal, 20)
        .background(Color.appBackground.ignoresSafeArea())
        .navigationTitle("Sleep")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) { CalendarButton().disabled(true) }
        }
    }
}

// Calendar button in the toolbar of the Sleep screens
struct CalendarButton: View {
    var action: () -> Void = {}

    var body: some View {
        Button(action: action) {
            Image(systemName: "calendar")
        }
    }
}
