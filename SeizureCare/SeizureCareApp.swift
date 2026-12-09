import SwiftUI
import Combine

@main
struct SeizureCareApp: App {
    // One store per feature for the whole app
    @StateObject private var seizureStore = SeizureStore()
    @StateObject private var medicationStore = MedicationStore()
    @StateObject private var stressStore = StressStore()
    @StateObject private var feelingStore = FeelingStore()
    @StateObject private var stressEstimator = StressEstimator()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(seizureStore)
                .environmentObject(medicationStore)
                .environmentObject(stressStore)
                .environmentObject(feelingStore)
                .environmentObject(stressEstimator)
                // The widget can log doses while the app is closed, so refresh on return
                .onChange(of: scenePhase) { _, phase in
                    if phase == .active { medicationStore.reload() }
                }
        }
    }
}
