import SwiftUI
import Combine

struct SeizureDiaryView: View {
    @EnvironmentObject var store: SeizureStore
    // The filter is kept in the store so it can be reset when you switch tabs
    private var filter: DiaryFilter {
        get { store.filter }
        nonmutating set { store.filter = newValue }
    }
    @State private var showFilter = false
    @State private var showLogFlow = false
    @State private var path: [UUID] = []   // opened seizure details

    var body: some View {
        NavigationStack(path: $path) {
            content
                .background(Color.appBackground.ignoresSafeArea())
                .navigationTitle("Seizure Diary")
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) { filterButton }
                    ToolbarSpacer(.fixed, placement: .topBarTrailing)   // keeps the two buttons apart
                    ToolbarItem(placement: .topBarTrailing) {
                        Button { showLogFlow = true } label: { Image(systemName: "plus") }
                            .buttonStyle(.borderedProminent)
                            .accessibilityLabel("Log seizure")
                    }
                }
                .navigationDestination(for: UUID.self) { SeizureDetailView(entryID: $0) }
                .sheet(isPresented: $showFilter) { SeizureFilterSheet(filter: $store.filter) }
                .fullScreenCover(isPresented: $showLogFlow) {
                    LogSeizureFlow { openID in
                        showLogFlow = false
                        if let openID { path.append(openID) }
                    }
                    .environmentObject(store)
                }
        }
    }

    // Opens the filter sheet (left of the + button)
    private var filterButton: some View {
        Button { showFilter = true } label: {
            Image(systemName: filter.isActive ? "line.3.horizontal.decrease.circle.fill"
                                              : "line.3.horizontal.decrease.circle")
        }
        .accessibilityLabel("Filter")
    }

    @ViewBuilder
    private var content: some View {
        if store.entries.isEmpty {
            emptyState
        } else if groups.isEmpty {
            ContentUnavailableView {
                Label("No Seizures", systemImage: "tray")
            } description: {
                Text("No seizures match your filters.")
            } actions: {
                Button("Clear Filters") { filter = DiaryFilter() }
            }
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
                HStack {
                    Text("Log your first seizure")
                    Image(systemName: "arrow.right")
                }
                .frame(maxWidth: .infinity)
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
                Text(filter.isActive ? "\(resultCount) of \(store.entries.count) seizures"
                                     : "\(resultCount) \(resultCount == 1 ? "seizure" : "seizures")")
                    .font(.subheadline)
                    .foregroundColor(.secondaryText)

                ForEach(groups, id: \.title) { group in
                    Text(group.title)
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

    private var resultCount: Int { filter.apply(to: store.entries).count }

    // Grouped by month when sorted by date, otherwise one list in the chosen order
    private var groups: [(title: String, entries: [SeizureEntry])] {
        let entries = filter.apply(to: store.entries)
        if entries.isEmpty { return [] }
        if !filter.sort.isByDate { return [(title: filter.sort.rawValue, entries: entries)] }

        var result: [(title: String, entries: [SeizureEntry])] = []
        for entry in entries {
            let isThisYear = Calendar.current.isDate(entry.date, equalTo: Date(), toGranularity: .year)
            let title = entry.date.text(isThisYear ? "MMMM" : "MMMM yyyy")
            if let last = result.last, last.title == title {
                result[result.count - 1].entries.append(entry)
            } else {
                result.append((title: title, entries: [entry]))
            }
        }
        return result
    }
}

struct SeizureRow: View {
    let entry: SeizureEntry

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(entry.needsDetails ? "Quick Log" : entry.type.rawValue)
                    .font(.headline).foregroundColor(.primaryText)
                Text(entry.needsDetails
                     ? "\(entry.date.text("MMM d • hh:mm a")) • Details not added"
                     : "\(entry.date.text("MMM d • hh:mm a")) • \(entry.durationSeconds.asDuration)")
                    .font(.caption).foregroundColor(.secondaryText)
            }
            Spacer()
            if entry.needsDetails { DetailsNeededBadge() } else { SeverityBadge(severity: entry.severity) }
            GlassChevron()
        }
        .padding(16)
    }
}
