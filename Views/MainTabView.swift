import SwiftUI
import Combine

// Placeholder for tabs we haven't built yet
struct ComingSoonView: View {
    let title: String
    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()
            Text("\(title) - coming soon").foregroundColor(.secondaryText)
        }
    }
}

struct MainTabView: View {
    var body: some View {
        TabView {
            ComingSoonView(title: "Today")
                .tabItem { Label("Today", systemImage: "calendar") }
            SeizureDiaryView()
                .tabItem { Label("Seizures", systemImage: "waveform.path.ecg") }
            MedicationView()
                .tabItem { Label("Meds", systemImage: "pills") }
            ComingSoonView(title: "Stress")
                .tabItem { Label("Stress", systemImage: "brain.head.profile") }
            SleepView()
                .tabItem { Label("Sleep", systemImage: "moon.zzz") }
        }
        .tint(.primaryPurple)
    }
}

#Preview {
    MainTabView()
        .environmentObject(SeizureStore())
        .environmentObject(MedicationStore())
}
