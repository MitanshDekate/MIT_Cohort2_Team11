import SwiftUI
import Combine

// Active and past medications, and the Add Medication workflow.
// (Today's doses and the graphs are on the Today screen.)
struct MyMedicationsView: View {
    @EnvironmentObject var store: MedicationStore
    let openMedication: (UUID) -> Void
    @State private var showActive = true
    @State private var showAdd = false

    private var medications: [Medication] {
        showActive ? store.activeMedications : store.pastMedications
    }

    var body: some View {
        VStack(spacing: 16) {
            Picker("Show", selection: $showActive) {
                Text("Active").tag(true)
                Text("Past").tag(false)
            }
            .pickerStyle(.segmented)

            if medications.isEmpty { emptyState } else { medicationList }
        }
        .padding(.horizontal, 20)
        .background(Color.appBackground.ignoresSafeArea())
        .navigationTitle("My Medications")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { showAdd = true } label: { Image(systemName: "plus") }
                    .buttonStyle(.borderedProminent)
                    .accessibilityLabel("Add medication")
            }
        }
        .fullScreenCover(isPresented: $showAdd) {
            AddMedicationFlow { openID in
                showAdd = false
                if let openID { openMedication(openID) }
            }
            .environmentObject(store)
        }
    }

    private var medicationList: some View {
        ScrollView {
            VStack(spacing: 12) {
                ForEach(medications) { med in
                    NavigationLink(value: med.id) { MedicationRow(med: med) }
                        .buttonStyle(.plain)
                }
            }
            .padding(.bottom, 24)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Spacer()
            ZStack {
                Circle().fill(Color.lavenderTint).frame(width: 170, height: 170)
                Image(systemName: "pills.fill")
                    .font(.system(size: 70))
                    .foregroundStyle(Color.gradientPurple)
            }
            Text(showActive ? "No medications added yet" : "No past medications")
                .font(.title3.bold()).foregroundColor(.primaryText)
                .padding(.top, 16)
            Text(showActive
                 ? "Add your current medications to keep track of refills, doses and never miss a dose."
                 : "Medications you stop taking will appear here.")
                .font(.subheadline).multilineTextAlignment(.center)
                .foregroundColor(.secondaryText)
                .padding(.horizontal, 24)
            Spacer()
            if showActive {
                Button { showAdd = true } label: {
                    HStack {
                        Text("Begin adding medications")
                        Image(systemName: "arrow.right")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .padding(.bottom, 16)
            }
        }
    }
}

struct MedicationRow: View {
    let med: Medication

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "pills")
                .foregroundColor(.primaryPurple)
                .frame(width: 40, height: 40)
                .background(Color.lavenderTint)
                .clipShape(Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(med.name).font(.subheadline.weight(.semibold)).foregroundColor(.primaryText)
                Text(med.summary).font(.caption).foregroundColor(.secondaryText)
            }
            Spacer()
            GlassChevron()
        }
        .cardStyle()
    }
}
