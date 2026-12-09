import SwiftUI
import Combine

enum AppTab: Hashable {
    case today, seizures, meds, stress, sleep
}

struct MainTabView: View {
    @EnvironmentObject var seizureStore: SeizureStore
    @State private var selection: AppTab = .today

    var body: some View {
        TabView(selection: $selection) {
            TodayView()
                .tabItem { Label("Today", systemImage: "calendar") }
                .tag(AppTab.today)
            SeizureDiaryView()
                .tabItem { Label("Seizures", systemImage: "waveform.path.ecg") }
                .tag(AppTab.seizures)
            MedicationView()
                .tabItem { Label("Meds", systemImage: "pills") }
                .tag(AppTab.meds)
            StressView()
                .tabItem { Label("Stress", systemImage: "brain.head.profile") }
                .tag(AppTab.stress)
            SleepView()
                .tabItem { Label("Sleep", systemImage: "moon.zzz") }
                .tag(AppTab.sleep)
        }
        .tint(.primaryPurple)
        // Leaving the Seizures tab clears the diary filter
        .onChange(of: selection) { oldTab, _ in
            if oldTab == .seizures { seizureStore.filter = DiaryFilter() }
        }
    }
}

#Preview {
    MainTabView()
        .environmentObject(SeizureStore())
        .environmentObject(MedicationStore())
        .environmentObject(StressStore())
        .environmentObject(FeelingStore())
        .environmentObject(StressEstimator())
}
