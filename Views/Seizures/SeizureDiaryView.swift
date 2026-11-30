import SwiftUI
import Combine

struct SeizureDiaryView: View {
    @EnvironmentObject var store: SeizureStore
    @State private var filter = "All"
    @State private var showLogFlow = false
    @State private var path: [UUID] = []   // opened seizure details

    private let filters = ["All", "This Month", "This Year"]

    var body: some View {
        NavigationStack(path: $path) {
            content
                .background(Color.appBackground.ignoresSafeArea())
                .navigationTitle("Seizure Diary")
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) { filterMenu }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button { showLogFlow = true } label: { Image(systemName: "plus") }
                            .buttonStyle(.borderedProminent)
                    }
                }
                .navigationDestination(for: UUID.self) { SeizureDetailView(entryID: $0) }
                .fullScreenCover(isPresented: $showLogFlow) {
                    LogSeizureFlow { openID in
                        showLogFlow = false
                        if let openID { path.append(openID) }
                    }
                    .environmentObject(store)
                }
        }
    }

    // Filter menu in the toolbar (left of the + button)
    private var filterMenu: some View {
        Menu {
            Picker("Filter", selection: $filter) {
                ForEach(filters, id: \.self) { Text($0).tag($0) }
            }
        } label: {
            Image(systemName: filter == "All" ? "line.3.horizontal.decrease.circle"
                                              : "line.3.horizontal.decrease.circle.fill")
        }
        .accessibilityLabel("Filter")
    }

    @ViewBuilder
    private var content: some View {
        if store.entries.isEmpty {
            emptyState
        } else if filteredEntries.isEmpty {
            ContentUnavailableView("No Seizures", systemImage: "tray",
                                   description: Text("No seizures logged for this period."))
        } else {
            entryList
        }
    }

    // MARK: Empty state
    private var emptyState: some View {
        VStack(spacing: 12) {
            Spacer()
            ZStack {
                Circle().fill(Color.lavenderTint).frame(width: 170, height: 170)
                Image(systemName: "brain.head.profile")
                    .font(.system(size: 70))
                    .foregroundStyle(Color.gradientPurple)
            }
            Text("No seizures logged yet")
                .font(.title3.bold()).foregroundColor(.primaryText)
                .padding(.top, 16)
            Text("Start logging your seizures to track patterns, triggers and progress over time.")
                .font(.subheadline).multilineTextAlignment(.center)
                .foregroundColor(.secondaryText)
                .padding(.horizontal, 24)
            Spacer()
            Button { showLogFlow = true } label: {
                Text("Log your first seizure  →").frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .padding(.bottom, 16)
        }
        .padding(.horizontal, 20)
    }

    // MARK: List grouped by month
    private var entryList: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                ForEach(monthGroups, id: \.month) { group in
                    Text(group.month.text("MMMM"))
                        .font(.headline).foregroundColor(.primaryText)
                    VStack(spacing: 0) {
                        ForEach(group.entries) { entry in
                            NavigationLink(value: entry.id) {
                                SeizureRow(entry: entry)
                            }
                            .buttonStyle(.plain)
                            if entry.id != group.entries.last?.id { Divider() }
                        }
                    }
                    .background(Color.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
    }

    private var filteredEntries: [SeizureEntry] {
        let calendar = Calendar.current
        switch filter {
        case "This Month":
            return store.entries.filter { calendar.isDate($0.date, equalTo: Date(), toGranularity: .month) }
        case "This Year":
            return store.entries.filter { calendar.isDate($0.date, equalTo: Date(), toGranularity: .year) }
        default:
            return store.entries
        }
    }

    private var monthGroups: [(month: Date, entries: [SeizureEntry])] {
        let calendar = Calendar.current
        let groups = Dictionary(grouping: filteredEntries) {
            calendar.dateInterval(of: .month, for: $0.date)?.start ?? $0.date
        }
        return groups.keys.sorted(by: >).map { month in
            (month: month, entries: groups[month, default: []].sorted { $0.date > $1.date })
        }
    }
}

struct SeizureRow: View {
    let entry: SeizureEntry

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(entry.type.rawValue).font(.headline).foregroundColor(.primaryText)
                Text("\(entry.date.text("MMM d • hh:mm a")) • \(entry.durationSeconds.asDuration)")
                    .font(.caption).foregroundColor(.secondaryText)
            }
            Spacer()
            SeverityBadge(severity: entry.severity)
            GlassChevron()
        }
        .padding(16)
    }
}
