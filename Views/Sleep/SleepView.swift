import SwiftUI
import Combine

// Entry point of the Sleep tab: shows empty state until the watch is "connected"
struct SleepView: View {
    @State private var isWatchConnected = false

    var body: some View {
        NavigationStack {
            if isWatchConnected {
                SleepHomeView()
            } else {
                SleepEmptyStateView { isWatchConnected = true }
            }
        }
    }
}
