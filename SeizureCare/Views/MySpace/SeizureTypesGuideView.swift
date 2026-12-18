import SwiftUI
import Combine

// List of seizure types with a search box
struct SeizureTypesGuideView: View {
    @State private var search = ""
    private var results: [SeizureGuide] { SeizureGuideData.all.filter { $0.matches(search) } }

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                SearchField(prompt: "Search symptoms or seizure type", text: $search)

                ForEach(results) { guide in
                    NavigationLink(value: MySpaceRoute.typeDetail(guide.name)) {
                        HStack(spacing: 12) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(guide.name).font(.headline).foregroundColor(.primaryText)
                                Text("\(guide.group) · Typical duration: \(guide.duration)")
                                    .font(.footnote)
                                    .foregroundColor(.secondaryText)
                            }
                            .multilineTextAlignment(.leading)
                            Spacer(minLength: 0)
                            GlassChevron()
                        }
                        .cardStyle()
                    }
                    .buttonStyle(.plain)
                }

                if results.isEmpty { ContentUnavailableView.search(text: search) }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
        .scrollDismissesKeyboard(.immediately)
        .background(Color.appBackground.ignoresSafeArea())
        .navigationTitle("Seizure Types Guide")
        .navigationSubtitle("Understand the different types")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// One seizure type: what it looks like, and what to do
struct SeizureTypeDetailView: View {
    let name: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            if let guide = SeizureGuideData.all.first(where: { $0.name == name }) {
                VStack(spacing: 14) {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 8) {
                            pill(guide.group, color: .primaryPurple, background: .lavenderTint)
                            pill("Duration: \(guide.duration)", color: .secondaryText, background: .appBackground)
                        }
                        Text(guide.name).font(.title2.bold()).foregroundColor(.primaryText)
                    }
                    .cardStyle()

                    VStack(alignment: .leading, spacing: 14) {
                        section("What it looks like", guide.looksLike)
                        Divider()
                        section("After-effects", guide.afterEffects)
                    }
                    .cardStyle()

                    tips("What to do", icon: "checkmark.circle", items: guide.toDo,
                         color: Color(hex: 0x14603A), background: Color(hex: 0xEAFBF2))
                    tips("What not to do", icon: "xmark.circle", items: guide.notToDo,
                         color: Color(hex: 0x9B1C2B), background: .warningBackground)

                    Label(SeizureGuideData.emergency, systemImage: "phone.fill")
                        .font(.footnote)
                        .foregroundColor(.primaryText)
                        .cardStyle()

                    Button { dismiss() } label: {
                        Text("Back to All Seizure Types")
                            .font(.headline)
                            .foregroundColor(.primaryPurple)
                            .frame(maxWidth: .infinity, minHeight: 50)
                            .background(Color.cardBackground)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                    .buttonStyle(.plain)

                    Text("General information only. Follow the plan from your care team.")
                        .font(.caption)
                        .foregroundColor(.secondaryText)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
            }
        }
        .background(Color.appBackground.ignoresSafeArea())
        .navigationTitle(name)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func pill(_ text: String, color: Color, background: Color) -> some View {
        Text(text)
            .font(.footnote.weight(.semibold))
            .foregroundColor(color)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(background)
            .clipShape(Capsule())
    }

    private func section(_ title: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            CardHeading(title)
            Text(text).font(.body).foregroundColor(.primaryText)
        }
    }

    private func tips(_ title: String, icon: String, items: [String], color: Color, background: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: icon).font(.headline)
            ForEach(items, id: \.self) { item in
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Image(systemName: "circle.fill").font(.system(size: 5)).accessibilityHidden(true)
                    Text(item).font(.body)
                }
            }
        }
        .foregroundColor(color)
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(background)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(color.opacity(0.2), lineWidth: 1))
    }
}

// Small purple heading inside a card
struct CardHeading: View {
    let title: String
    init(_ title: String) { self.title = title }

    var body: some View {
        Text(title)
            .font(.footnote.bold())
            .textCase(.uppercase)
            .foregroundColor(.primaryPurple)
            .accessibilityAddTraits(.isHeader)
    }
}
