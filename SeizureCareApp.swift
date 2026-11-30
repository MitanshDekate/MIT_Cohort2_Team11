import SwiftUI
import Combine

@main
struct SeizureCareApp: App {
    // One store per feature for the whole app
    @StateObject private var seizureStore = SeizureStore()
    @StateObject private var medicationStore = MedicationStore()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(seizureStore)
                .environmentObject(medicationStore)
                // The widget can log doses while the app is closed, so refresh on return
                .onChange(of: scenePhase) { _, phase in
                    if phase == .active { medicationStore.reload() }
                }
        }
    }
}
