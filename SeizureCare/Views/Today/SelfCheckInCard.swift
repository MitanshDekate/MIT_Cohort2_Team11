import SwiftUI
import Combine

// "How are you feeling today?" card. Tap Stress, Mood or Fatigue to log or update them in a sheet.
struct SelfCheckInCard: View {
    @EnvironmentObject var feelings: FeelingStore
    @State private var showSheet = false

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
                Spacer(minLength: 0)
            }

            Text("Log or Update your stress, mood and fatigue for today.")
                .font(.body)
                .foregroundColor(.primaryText)

            HStack(spacing: 10) {
                ForEach(FeelingCategory.allCases) { category in
                    Button { showSheet = true } label: {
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
            SelfCheckInSheet().environmentObject(feelings)
        }
    }
}

// Sheet to log or update today's stress, mood and fatigue with colored buttons
struct SelfCheckInSheet: View {
    @EnvironmentObject var feelings: FeelingStore
    @Environment(\.dismiss) private var dismiss
    @State private var answers: [FeelingCategory: String] = [:]

    private func binding(for category: FeelingCategory) -> Binding<String?> {
        Binding(get: { answers[category] }, set: { answers[category] = $0 })
    }

    var body: some View {
        NavigationStack {
            Form {
                ForEach(FeelingCategory.allCases) { category in
                    Section(category.rawValue) {
                        FeelingPicker(category: category, selection: binding(for: category))
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .waveBackground()
            .navigationTitle("How are you feeling?")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { dismiss() } label: { Image(systemName: "xmark") }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        feelings.today = answers
                        dismiss()
                    } label: { Image(systemName: "checkmark") }
                    .buttonStyle(.borderedProminent)
                }
            }
        }
        .tint(.primaryPurple)
        .presentationDetents([.large])
        .onAppear { answers = feelings.today }
    }
}
