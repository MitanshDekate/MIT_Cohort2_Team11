import SwiftUI
import Combine

// Opened from the Sleep card on the Today screen (it uses Today's navigation stack).
// Shows the empty state until the watch is "connected".
struct SleepView: View {
    @AppStorage("watchConnected") private var isWatchConnected = false

    var body: some View {
        if isWatchConnected {
            SleepHomeView()
        } else {
            SleepEmptyStateView { isWatchConnected = true }
        }
    }
}
