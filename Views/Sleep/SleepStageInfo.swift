import SwiftUI
import Combine

// Small (i) button that explains the sleep stages
struct StageInfoButton: View {
    @State private var showInfo = false

    var body: some View {
        Button { showInfo = true } label: {
            Image(systemName: "info.circle")
                .font(.title3)
                .foregroundColor(.secondaryText)
                .frame(width: 44, height: 44)   // minimum touch target (HIG)
        }
        .accessibilityLabel("About sleep stages")
        .sheet(isPresented: $showInfo) { SleepStageInfoSheet() }
    }
}

struct SleepStageInfoSheet: View {
    @Environment(\.dismiss) private var dismiss

    private let items: [(name: String, color: Color, text: String)] = [
        ("Awake", .stageAwake, "Time you were awake or restless during the night. A few short wake-ups are normal."),
        ("REM", .stageREM, "Rapid eye movement sleep, when most dreaming happens. It supports memory and mood."),
        ("Core", .stageCore, "Light to moderate sleep that makes up most of the night. It helps your body and mind recover."),
        ("Deep", .stageDeep, "The most restful sleep. Your body repairs itself and it is hard to wake you.")
    ]

    var body: some View {
        NavigationStack {
            List(items, id: \.name) { item in
                HStack(alignment: .top, spacing: 12) {
                    Circle().fill(item.color).frame(width: 12, height: 12).padding(.top, 5)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(item.name).font(.headline).foregroundColor(.primaryText)
                        Text(item.text).font(.subheadline).foregroundColor(.secondaryText)
                    }
                }
                .padding(.vertical, 4)
            }
            .scrollContentBackground(.hidden)
            .waveBackground()
            .navigationTitle("Sleep Stages")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }.fontWeight(.semibold)
                }
            }
        }
        .tint(.primaryPurple)
        .presentationDetents([.medium, .large])
    }
}
