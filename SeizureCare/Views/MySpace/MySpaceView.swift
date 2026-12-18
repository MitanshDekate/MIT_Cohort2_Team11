import SwiftUI
import Combine
import UserNotifications

enum MySpaceRoute: Hashable {
    case account, basicData, medications, premium, typesGuide, emergencyPlan, export, help
    case typeDetail(String)   // name of the seizure type
}

// One card of My Space: icon tile, title, subtitle and something on the right
struct MySpaceRow<Trailing: View>: View {
    let icon: String
    let title: String
    let subtitle: String
    @ViewBuilder let trailing: Trailing

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.primaryPurple)
                .frame(width: 52, height: 52)
                .background(Color.lavenderTint)
                .clipShape(RoundedRectangle(cornerRadius: 14))
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.headline).foregroundColor(.primaryText)
                Text(subtitle).font(.subheadline).foregroundColor(.secondaryText)
            }
            Spacer(minLength: 8)
            trailing
        }
        .cardStyle()
    }
}

struct MySpaceView: View {
    @AppStorage("remindersOn") private var remindersOn = false
    @EnvironmentObject var premium: PremiumStore
    @EnvironmentObject var auth: AuthStore
    @State private var path = NavigationPath()
    @State private var showSignIn = false

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(spacing: 12) {
                    if let user = auth.user {
                        link(.account, "person.crop.circle.badge.checkmark",
                             user.email, "Signed in")
                    } else {
                        Button { showSignIn = true } label: {
                            MySpaceRow(icon: "person.crop.circle.badge.plus", title: "Sign in",
                                       subtitle: "Sign in to your account") {
                                GlassChevron()
                            }
                        }
                        .buttonStyle(.plain)
                    }
                    link(.basicData, "person.text.rectangle", "Basic Data", "Your details for your care")
                    link(.medications, "pills", "My Medications", "Active and past medications")
                    link(.premium, "waveform.path.ecg.rectangle", "EEG Insights", "Scan EEG graphs and get insights",
                         showsPremiumBadge: !premium.isPremium)
                    link(.typesGuide, "book", "Seizure Types Guide", "Understand the different types")
                    link(.emergencyPlan, "cross.case", "Emergency Plan", "Know what to do, together")
                    link(.export, "square.and.arrow.up", "Export Data", "Share with your care team")

                    MySpaceRow(icon: "bell", title: "Reminders", subtitle: "A gentle daily check-in · 8:00 PM") {
                        Toggle("Reminders", isOn: $remindersOn)
                            .labelsHidden()
                            .tint(.primaryPurple)
                    }

                    link(.help, "questionmark.circle", "Help & Support", "We’re here when you need us")
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .background(Color.appBackground.ignoresSafeArea())
            .navigationTitle("My Space")
            .navigationSubtitle("Support for your everyday care.")
            .navigationDestination(for: UUID.self) { MedicationDetailView(medicationID: $0) }
            .navigationDestination(for: MySpaceRoute.self) { route in
                switch route {
                case .account: AccountView()
                case .medications: MyMedicationsView { path.append($0) }
                case .basicData: BasicDataView()
                case .premium: PremiumGate()
                case .typesGuide: SeizureTypesGuideView()
                case .typeDetail(let name): SeizureTypeDetailView(name: name)
                case .emergencyPlan: NotDesignedView(title: "Emergency Plan", symbol: "cross.case")
                case .export: ExportDataView()
                case .help: HelpSupportView()
                }
            }
            .onChange(of: remindersOn) { _, isOn in updateReminder(isOn) }
            .sheet(isPresented: $showSignIn) { SignInView() }
        }
    }

    private func link(_ route: MySpaceRoute, _ icon: String, _ title: String, _ subtitle: String,
                      showsPremiumBadge: Bool = false) -> some View {
        NavigationLink(value: route) {
            MySpaceRow(icon: icon, title: title, subtitle: subtitle) {
                HStack(spacing: 8) {
                    if showsPremiumBadge {
                        Text("Premium")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(.primaryPurple)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.lavenderTint)
                            .clipShape(Capsule())
                    }
                    GlassChevron()
                }
            }
        }
        .buttonStyle(.plain)
    }

    // Daily check-in notification at 8:00 PM
    private func updateReminder(_ isOn: Bool) {
        let center = UNUserNotificationCenter.current()
        if isOn {
            center.requestAuthorization(options: [.alert, .sound]) { granted, _ in
                guard granted else {
                    DispatchQueue.main.async { remindersOn = false }
                    return
                }
                let content = UNMutableNotificationContent()
                content.title = "Daily check-in"
                content.body = "How are you feeling today?"
                var time = DateComponents()
                time.hour = 20
                let trigger = UNCalendarNotificationTrigger(dateMatching: time, repeats: true)
                center.add(UNNotificationRequest(identifier: "dailyCheckIn", content: content, trigger: trigger))
            }
        } else {
            center.removePendingNotificationRequests(withIdentifiers: ["dailyCheckIn"])
        }
    }
}

// Shown for screens that have no design yet
struct NotDesignedView: View {
    let title: String
    let symbol: String

    var body: some View {
        ContentUnavailableView(title, systemImage: symbol,
                               description: Text("This screen hasn’t been designed yet."))
            .background(Color.appBackground.ignoresSafeArea())
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
    }
}
