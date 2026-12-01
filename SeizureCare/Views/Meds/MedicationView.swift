import SwiftUI
import Combine

struct MedicationView: View {
    @EnvironmentObject var store: MedicationStore
    @State private var showActive = true
    @State private var showAdd = false
    @State private var path = NavigationPath()   // pushed screens
    private let previewCount = 3

    private var medications: [Medication] {
        showActive ? store.activeMedications : store.pastMedications
    }

    var body: some View {
        NavigationStack(path: $path) {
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
            .navigationTitle("Medication")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showAdd = true } label: { Image(systemName: "plus") }
                        .buttonStyle(.borderedProminent)
                }
            }
            .navigationDestination(for: UUID.self) { MedicationDetailView(medicationID: $0) }
            .navigationDestination(for: MedListRoute.self) { AllMedicationsView(showActive: $0 == .active) }
            .fullScreenCover(isPresented: $showAdd) {
                AddMedicationFlow { openID in
                    showAdd = false
                    if let openID { path.append(openID) }
                }
                .environmentObject(store)
            }
        }
    }

    private var medicationList: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if showActive {
                    MissedDosesCard()
                    TodayDosesCard()
                }
                HStack {
                    Text(showActive ? "Your Medications" : "Past Medications")
                        .font(.headline).foregroundColor(.primaryText)
                    Spacer()
                    // Only the first few are shown here; View All opens the full list
                    if medications.count > previewCount {
                        NavigationLink(value: showActive ? MedListRoute.active : MedListRoute.past) {
                            Text("View All >").font(.subheadline).foregroundColor(.primaryPurple)
                        }
                    }
                }
                ForEach(medications.prefix(previewCount)) { med in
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
