import SwiftUI
import Combine
import UIKit

struct HelpTopic: Identifiable {
    let question: String
    let answer: String
    var id: String { question }

    static let all = [
        HelpTopic(question: "How do I share my diary with my neurologist?",
                  answer: "Open Export Data from My Space, pick your date range (e.g., 3 Months), choose PDF Report, and include your diary, medications, and triggers."),
        HelpTopic(question: "Is my health information kept private?",
                  answer: "Your data stays on this device. This version does not send it anywhere. It only leaves the device when you share an export yourself."),
        HelpTopic(question: "How does EEG Insights work?",
                  answer: "You choose a photo of your EEG graph. This version shows sample results, not a real reading of your photo. Please talk to your neurologist about your EEG."),
        HelpTopic(question: "Can I track past medications I stopped taking?",
                  answer: "Yes. Open the medicine in My Medications, tap Edit, and turn off Currently taking. It then moves to Past.")
    ]
}

struct HelpSupportView: View {
    // SETUP: put your real support address here
    private let supportEmail = "support@example.com"

    @State private var search = ""
    @State private var openTopic: String? = HelpTopic.all.first?.id
    @State private var showChatAlert = false
    @State private var copied = false

    private var topics: [HelpTopic] {
        let text = search.trimmingCharacters(in: .whitespaces)
        if text.isEmpty { return HelpTopic.all }
        return HelpTopic.all.filter {
            $0.question.localizedCaseInsensitiveContains(text) || $0.answer.localizedCaseInsensitiveContains(text)
        }
    }

    private var version: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                HStack(spacing: 12) {
                    contactCard("Chat with us", subtitle: "Usually replies in hours", icon: "message") {
                        showChatAlert = true
                    }
                    contactCard("Email support", subtitle: copied ? "Email copied" : "Copy support email",
                                icon: copied ? "checkmark" : "envelope") {
                        UIPasteboard.general.string = supportEmail
                        copied = true
                    }
                }
                .fixedSize(horizontal: false, vertical: true)

                SearchField(prompt: "Search help topics", text: $search)

                if topics.isEmpty {
                    ContentUnavailableView.search(text: search)
                } else {
                    VStack(spacing: 0) {
                        ForEach(topics) { topic in
                            DisclosureGroup(isExpanded: isOpen(topic)) {
                                Text(topic.answer)
                                    .font(.body)
                                    .foregroundColor(.secondaryText)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.bottom, 16)
                            } label: {
                                Text(topic.question)
                                    .font(.headline)
                                    .foregroundColor(.primaryText)
                                    .multilineTextAlignment(.leading)
                                    .padding(.vertical, 16)
                            }
                            .tint(.primaryPurple)
                            .padding(.horizontal, 16)
                            if topic.id != topics.last?.id { Divider() }
                        }
                    }
                    .background(Color.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }

                Text("Version \(version)")
                    .font(.footnote)
                    .foregroundColor(.secondaryText)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
        .scrollDismissesKeyboard(.immediately)
        .background(Color.appBackground.ignoresSafeArea())
        .navigationTitle("Help & Support")
        .navigationSubtitle("We’re here when you need us")
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.success, trigger: copied) { _, new in new }
        .alert("Chat isn’t available yet", isPresented: $showChatAlert) {
            Button("OK") {}
        } message: {
            Text("Please use Email support for now. In an emergency, call 112.")
        }
    }

    private func isOpen(_ topic: HelpTopic) -> Binding<Bool> {
        Binding(get: { openTopic == topic.id }, set: { openTopic = $0 ? topic.id : nil })
    }

    private func contactCard(_ title: String, subtitle: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 4) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(.primaryPurple)
                    .frame(width: 44, height: 44)
                    .background(Color.lavenderTint)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .padding(.bottom, 6)
                Text(title).font(.headline).foregroundColor(.primaryText)
                Text(subtitle).font(.footnote).foregroundColor(.secondaryText)
            }
            .multilineTextAlignment(.leading)
            .frame(maxHeight: .infinity, alignment: .topLeading)
            .cardStyle()
        }
        .buttonStyle(.plain)
    }
}
