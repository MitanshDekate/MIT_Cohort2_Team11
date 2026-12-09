import SwiftUI
import Combine

// "How are you feeling today?" card. The chevron opens a sheet to log or update
// stress, mood and fatigue. The three small cards show today's answers.
struct SelfCheckInCard: View {
    @EnvironmentObject var feelings: FeelingStore
    @EnvironmentObject var estimator: StressEstimator
    @State private var showSheet = false
    @State private var startCategory: FeelingCategory = .stress

    // Green, purple and red tiles
    private func color(for category: FeelingCategory) -> Color {
        switch category {
        case .stress: return .green
        case .mood: return .indigo
        case .fatigue: return .red
        }
    }

    private func symbol(for category: FeelingCategory) -> String {
        switch category {
        case .stress: return "brain.head.profile"
        case .mood: return "face.smiling"
        case .fatigue: return "battery.50percent"
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                Image(systemName: "heart.text.square")
                    .font(.title2)
                    .foregroundColor(.primaryPurple)
                    .frame(width: 48, height: 48)
                    .background(Color.softLavender)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                Text("How are you feeling today?")
                    .font(.title3.bold())
                    .foregroundColor(.primaryText)
                Spacer()
                Button {
                    startCategory = .stress
                    showSheet = true
                } label: { GlassChevron(size: 40) }
                    .accessibilityLabel("Log how you are feeling")
            }

            Text("Log or Update your stress, mood and fatigue for today.")
                .font(.body)
                .foregroundColor(.primaryText)

            HStack(spacing: 10) {
                ForEach(FeelingCategory.allCases) { category in
                    Button {
                        startCategory = category
                        showSheet = true
                    } label: {
                        VStack(alignment: .leading, spacing: 8) {
                            // Same height for every icon so the labels line up
                            Image(systemName: symbol(for: category))
                                .font(.title3)
                                .foregroundColor(color(for: category))
                                .frame(height: 28, alignment: .leading)
                            Text(category.rawValue)
                                .font(.subheadline.weight(.semibold))
                                .foregroundColor(.primaryText)
                                .lineLimit(1)
                            Text(feelings.today[category] ?? "Not logged")
                                .font(.caption)
                                .foregroundColor(.secondaryText)
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, minHeight: 110, alignment: .topLeading)
                        .background(color(for: category).opacity(0.15))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LinearGradient(colors: [.lavenderTint, .warningBackground], startPoint: .top, endPoint: .bottom))
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .sheet(isPresented: $showSheet) {
            SelfCheckInSheet(startCategory: startCategory)
                .environmentObject(feelings)
                .environmentObject(estimator)
        }
    }
}

// Sheet to log or update today's stress, mood and fatigue
struct SelfCheckInSheet: View {
    @EnvironmentObject var feelings: FeelingStore
    @EnvironmentObject var estimator: StressEstimator
    @Environment(\.dismiss) private var dismiss
    @State private var category: FeelingCategory
    @State private var answers: [FeelingCategory: String] = [:]

    init(startCategory: FeelingCategory) {
        _category = State(initialValue: startCategory)
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 20) {
                Picker("Category", selection: $category) {
                    ForEach(FeelingCategory.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)

                FeelingTiles(category: category, selection: answers[category]) { title in
                    answers[category] = (answers[category] == title) ? nil : title
                }
                Spacer()
            }
            .padding(20)
            .waveBackground()
            .navigationTitle("How are you feeling?")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { dismiss() } label: { Image(systemName: "xmark") }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        let previousStress = feelings.today[.stress]
                        feelings.today = answers
                        // Teach the stress model, only when the stress answer is new
                        // (so the sample answer and re-saves don't count)
                        if let stress = answers[.stress], stress != previousStress {
                            let stressEstimator = estimator   // keep it after the sheet closes
                            Task { await stressEstimator.learn(fromCheckIn: stress) }
                        }
                        dismiss()
                    } label: { Image(systemName: "checkmark") }
                    .buttonStyle(.borderedProminent)
                }
            }
        }
        .tint(.primaryPurple)
        .presentationDetents([.medium])
        .onAppear { answers = feelings.today }
    }
}
