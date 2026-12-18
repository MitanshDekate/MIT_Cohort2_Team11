import SwiftUI
import Combine

// Standard filter sheet: seizure type, level, date period and sort order
struct SeizureFilterSheet: View {
    @Binding var filter: DiaryFilter
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Filter") {
                    Picker("Seizure Type", selection: $filter.type) {
                        Text("All Types").tag(SeizureType?.none)
                        ForEach(SeizureType.allCases) { Text($0.rawValue).tag(SeizureType?.some($0)) }
                    }
                    Picker("Level", selection: $filter.severity) {
                        Text("All Levels").tag(SeizureSeverity?.none)
                        ForEach(SeizureSeverity.allCases, id: \.self) {
                            Text($0.rawValue).tag(SeizureSeverity?.some($0))
                        }
                    }
                    Picker("Date Period", selection: $filter.period) {
                        ForEach(DatePeriod.allCases) { Text($0.rawValue).tag($0) }
                    }
                    if filter.period == .custom {
                        DatePicker("From", selection: $filter.customStart, in: ...filter.customEnd,
                                   displayedComponents: .date)
                        DatePicker("To", selection: $filter.customEnd, in: filter.customStart...Date(),
                                   displayedComponents: .date)
                    }
                }

                Section("Sort By") {
                    Picker("Sort By", selection: $filter.sort) {
                        ForEach(DiarySort.allCases) { Text($0.rawValue).tag($0) }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                }
            }
            .scrollContentBackground(.hidden)
            .waveBackground()
            .navigationTitle("Filter")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Reset") { filter = DiaryFilter() }.disabled(!filter.isActive)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }.fontWeight(.semibold)
                }
            }
        }
        .tint(.primaryPurple)
        .presentationDetents([.large])
    }
}
