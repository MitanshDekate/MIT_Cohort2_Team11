import SwiftUI
import Combine

// Details for one night. "Last Night" for today, otherwise the chosen date.
struct NightDetailView: View {
    let date: Date
    @EnvironmentObject var seizureStore: SeizureStore

    var body: some View {
        let night = SleepSampleData.night(for: date)

        ZStack(alignment: .bottom) {
            Color.appBackground.ignoresSafeArea()
            BottomWave()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    stagesCard(night)

                    Text("Summary").font(.headline).foregroundColor(.primaryText)
                    summaryGrid(night)

                    Text("Seizure Correlation").font(.headline).foregroundColor(.primaryText)
                    correlationCard(night)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
        }
        .navigationTitle(Calendar.current.isDateInToday(date) ? "Last Night" : date.text("MMM d"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
    }

    private func stagesCard(_ night: SleepNight) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(night.totalText).font(.title.bold()).foregroundColor(.primaryText)
            Text(night.rangeText).font(.footnote).foregroundColor(.primaryText)
            SleepStagesBar(stages: night.stages).padding(.top, 6)
        }
        .cardStyle()
        .overlay(alignment: .topTrailing) { StageInfoButton().padding(8) }
    }

    private func summaryGrid(_ night: SleepNight) -> some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            ForEach(night.summary) { item in
                VStack(alignment: .leading, spacing: 8) {
                    Image(systemName: item.icon).font(.title2).foregroundColor(.primaryPurple)
                        .frame(height: 30, alignment: .leading)
                    Text(item.value).font(.headline).foregroundColor(.primaryText)
                    Text(item.title).font(.footnote).foregroundColor(.secondaryText)
                }
                .cardStyle()
            }
        }
    }

    // Looks for seizures logged between going to bed and waking up
    private func correlationCard(_ night: SleepNight) -> some View {
        let hadSeizure = seizureStore.entries.contains { $0.date >= night.bedtime && $0.date <= night.endTime }
        return HStack(spacing: 12) {
            Image(systemName: hadSeizure ? "exclamationmark.triangle" : "checkmark.circle")
                .font(.title2)
                .foregroundColor(hadSeizure ? .stageAwake : .green)
            Text(hadSeizure ? "A seizure was logged during this sleep window"
                            : "No seizures reported during this sleep window")
                .font(.subheadline).foregroundColor(.primaryText)
        }
        .cardStyle()
    }
}
