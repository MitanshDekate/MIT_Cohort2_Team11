import SwiftUI
import Combine

struct MedicationDetailView: View {
    let medicationID: UUID
    @EnvironmentObject var store: MedicationStore
    @Environment(\.dismiss) private var dismiss
    @State private var showEdit = false
    @State private var showRefill = false
    @State private var showDeleteAlert = false

    var body: some View {
        let med = store.medication(medicationID)

        ZStack(alignment: .bottom) {
            Color.appBackground.ignoresSafeArea()
            BottomWave()
            if let med { content(med) }
        }
        .navigationTitle("Medicine Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Edit", systemImage: "pencil") { showEdit = true }
            }
        }
        .toolbar(.hidden, for: .tabBar)
        .fullScreenCover(isPresented: $showEdit) {
            if let med { EditMedicationView(medication: med).environmentObject(store) }
        }
        .sheet(isPresented: $showRefill) {
            if let med { RefillSheet(medication: med).environmentObject(store) }
        }
        .alert("Are you sure you want to delete \(med?.name ?? "this medication")?",
               isPresented: $showDeleteAlert) {
            Button("Delete", role: .destructive) {
                store.delete(medicationID)
                dismiss()
            }
            Button("Cancel", role: .cancel) {}
        }
    }

    private func content(_ med: Medication) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Header
                HStack(spacing: 14) {
                    Image(systemName: "pills")
                        .font(.title2)
                        .foregroundColor(.primaryPurple)
                        .frame(width: 64, height: 64)
                        .background(Color.lavenderTint)
                        .clipShape(Circle())
                    VStack(alignment: .leading, spacing: 2) {
                        Text(med.name).font(.title2.bold()).foregroundColor(.primaryText)
                        Text("\(med.strengthText) • \(med.frequencyText)")
                            .font(.subheadline).foregroundColor(.secondaryText)
                    }
                }

                // Today's doses
                Text("Today's Doses").font(.headline).foregroundColor(.primaryText)
                VStack(spacing: 0) {
                    let doses = store.dosesToday(for: med.id)
                    if doses.isEmpty {
                        Text("No doses scheduled today.")
                            .font(.subheadline).foregroundColor(.secondaryText)
                    }
                    ForEach(doses) { dose in
                        DoseRow(dose: dose) { status in store.log(dose, as: status) }
                        if dose.id != doses.last?.id { Divider() }
                    }
                }
                .cardStyle()

                // Stock
                if med.tracksStock {
                    Text("Stock Details").font(.headline).foregroundColor(.primaryText)
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 12) {
                            Image(systemName: "shippingbox").font(.title2).foregroundColor(.primaryPurple)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(med.currentStock) \(med.type.stockUnit) remaining")
                                    .font(.headline).foregroundColor(.primaryText)
                                if let days = med.daysLeft {
                                    Text("~ \(days) days left").font(.caption).foregroundColor(.secondaryText)
                                }
                            }
                        }
                        ProgressView(value: med.stockProgress).tint(.primaryPurple)
                    }
                    .cardStyle()

                    Button { showRefill = true } label: {
                        Text("Refill Medication").frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                }

                Button(role: .destructive) { showDeleteAlert = true } label: {
                    Label("Delete Medication", systemImage: "trash").frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .tint(.warningRed)
            }
            .controlSize(.large)
            .padding(.horizontal, 20)
            .padding(.bottom, 40)
        }
    }
}
