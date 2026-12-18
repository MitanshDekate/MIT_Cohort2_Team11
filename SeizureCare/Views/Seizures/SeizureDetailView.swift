import SwiftUI
import Combine

// Full details of one logged seizure, with Edit and Delete
struct SeizureDetailView: View {
    let entryID: UUID
    @EnvironmentObject var store: SeizureStore
    @Environment(\.dismiss) private var dismiss
    @State private var showEdit = false
    @State private var showDeleteConfirm = false

    private var entry: SeizureEntry? {
        store.entries.first { $0.id == entryID }
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.appBackground.ignoresSafeArea()
            BottomWave()
            if let entry { content(entry) }
        }
        .navigationTitle("Seizure Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Edit") { showEdit = true }
            }
        }
        .toolbar(.hidden, for: .tabBar)
        .sheet(isPresented: $showEdit) {
            if let entry { EditSeizureSheet(entry: entry) { store.save($0) } }
        }
        .alert("Delete this entry?", isPresented: $showDeleteConfirm) {
            Button("Delete Entry", role: .destructive) {
                store.delete(entryID)
                dismiss()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This seizure will be removed from your diary.")
        }
    }

    private func content(_ entry: SeizureEntry) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Top summary card
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text(entry.needsDetails ? "Quick Log" : entry.type.rawValue)
                            .font(.title3.bold()).foregroundColor(.primaryText)
                        Spacer()
                        if entry.needsDetails { DetailsNeededBadge() } else { SeverityBadge(severity: entry.severity) }
                    }
                    Text(entry.date.text("EEEE, MMM d, yyyy · h:mm a"))
                        .font(.caption).foregroundColor(.secondaryText)

                    if entry.needsDetails {
                        Label("Details not added yet. Tap Edit to add them.", systemImage: "info.circle")
                            .font(.caption).foregroundColor(.secondaryText)
                    } else {
                        HStack {
                            stat("Duration", entry.durationSeconds.asDuration)
                            Spacer()
                            stat("Recovery", "\(entry.recoveryMinutes) min")
                            Spacer()
                            stat("Awareness", entry.awareness)
                        }
                        .padding(.top, 4)
                    }
                }
                .cardStyle()

                // Detail rows
                if !entry.needsDetails {
                    VStack(spacing: 0) {
                        row("During", entry.duringText)
                        row("After-effects", entry.symptomsText)
                        row("Triggers", entry.triggersText)
                        row("Actions taken", entry.actionsText, showDivider: false)
                    }
                    .background(Color.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }

                Button { showDeleteConfirm = true } label: {
                    Label("Delete Entry", systemImage: "trash")
                        .font(.headline).foregroundColor(.warningRed)
                        .frame(maxWidth: .infinity).frame(height: 50)
                        .background(Color.warningBackground)
                        .clipShape(Capsule())
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 40)
        }
    }

    private func stat(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.caption).foregroundColor(.secondaryText)
            Text(value).font(.subheadline.weight(.semibold)).foregroundColor(.primaryText)
        }
    }

    private func row(_ label: String, _ value: String, showDivider: Bool = true) -> some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 4) {
                Text(label).font(.caption).foregroundColor(.secondaryText)
                Text(value).font(.subheadline.weight(.medium)).foregroundColor(.primaryText)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            if showDivider { Divider().padding(.leading, 16) }
        }
    }
}
