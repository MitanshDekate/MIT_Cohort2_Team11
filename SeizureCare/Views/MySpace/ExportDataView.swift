import SwiftUI
import Combine
import UIKit

enum ExportRange: String, CaseIterable, Identifiable {
    case days30 = "30 Days", months3 = "3 Months", months6 = "6 Months", year = "1 Year", custom = "Custom"
    var id: String { rawValue }
}

enum ExportFormat: String, CaseIterable, Identifiable {
    case pdf = "PDF Report", csv = "CSV Data", careLink = "Care Link"
    var id: String { rawValue }
}

struct ShareFile: Identifiable {
    let url: URL
    var id: URL { url }
}

// Choose a date range, what to include and a format, then share the file
struct ExportDataView: View {
    @EnvironmentObject var seizures: SeizureStore
    @EnvironmentObject var medications: MedicationStore
    @EnvironmentObject var feelings: FeelingStore
    @EnvironmentObject var profile: ProfileStore
    @AppStorage("watchConnected") private var hasSleep = false

    @State private var range: ExportRange = .months6
    @State private var customStart = Calendar.current.date(byAdding: .month, value: -1, to: Date()) ?? Date()
    @State private var customEnd = Date()
    @State private var sections = Set(ExportSection.allCases)
    @State private var format: ExportFormat = .pdf
    @State private var file: ShareFile?
    @State private var showError = false

    // First and last moment of the chosen range
    private var period: (start: Date, end: Date) {
        let calendar = Calendar.current
        func back(_ unit: Calendar.Component, _ value: Int) -> Date {
            calendar.startOfDay(for: calendar.date(byAdding: unit, value: -value, to: Date()) ?? Date())
        }
        switch range {
        case .days30: return (back(.day, 30), Date())
        case .months3: return (back(.month, 3), Date())
        case .months6: return (back(.month, 6), Date())
        case .year: return (back(.year, 1), Date())
        case .custom:
            let nextDay = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: customEnd)) ?? customEnd
            return (calendar.startOfDay(for: customStart), min(nextDay.addingTimeInterval(-1), Date()))
        }
    }

    private var periodText: String {
        "\(period.start.text("d MMM yyyy")) – \(period.end.text("d MMM yyyy"))"
    }

    private var canExport: Bool { !sections.isEmpty && format != .careLink }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                dateCard
                includeCard
                formatCard
                summaryCard
                exportButton
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
        .background(Color.appBackground.ignoresSafeArea())
        .navigationTitle("Export Data")
        .navigationSubtitle("Share with your care team")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $file) { file in
            ShareSheet(url: file.url).presentationDetents([.medium, .large])
        }
        .alert("The file could not be made", isPresented: $showError) {
            Button("OK") {}
        } message: {
            Text("Please try again.")
        }
    }

    // MARK: Cards

    private var dateCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            CardHeading("Date range")
            HStack {
                Text("Period").foregroundColor(.primaryText)
                Spacer()
                Picker("Period", selection: $range) {
                    ForEach(ExportRange.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.menu)
                .tint(.primaryPurple)
            }
            .frame(minHeight: 44)

            if range == .custom {
                DatePicker("From", selection: $customStart, in: ...customEnd, displayedComponents: .date)
                DatePicker("To", selection: $customEnd, in: customStart...Date(), displayedComponents: .date)
            } else {
                Text(periodText).font(.footnote).foregroundColor(.secondaryText)
            }
        }
        .cardStyle()
    }

    private var includeCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            CardHeading("Include in report")
            ForEach(ExportSection.allCases) { section in
                let isOn = sections.contains(section)
                Button {
                    if isOn { sections.remove(section) } else { sections.insert(section) }
                } label: {
                    checkRow(section.rawValue, isOn: isOn)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
            // EEG results are sample data and are not saved, so they cannot be exported yet
            checkRow("EEG Reports & Summaries", subtitle: "No saved reports yet", isOn: false)
                .opacity(0.55)
        }
        .cardStyle()
    }

    private func checkRow(_ title: String, subtitle: String? = nil, isOn: Bool) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.body).foregroundColor(.primaryText)
                if let subtitle { Text(subtitle).font(.caption).foregroundColor(.secondaryText) }
            }
            .multilineTextAlignment(.leading)
            Spacer()
            Image(systemName: isOn ? "checkmark.square.fill" : "square")
                .font(.title3)
                .foregroundColor(isOn ? .primaryPurple : .secondaryText)
        }
        .padding(.horizontal, 12)
        .frame(minHeight: 48)
        .background(Color.appBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .contentShape(Rectangle())
    }

    private var formatCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            CardHeading("Format")
            Picker("Format", selection: $format) {
                ForEach(ExportFormat.allCases) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)
        }
        .cardStyle()
    }

    private var summaryCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(canExport ? "Ready to export" : "Not ready yet").foregroundColor(.primaryText)
                Spacer()
                if canExport {
                    Text("\(sections.count) \(sections.count == 1 ? "section" : "sections") · \(format == .pdf ? "PDF" : "CSV")")
                        .foregroundColor(.primaryPurple)
                }
            }
            .font(.subheadline.weight(.semibold))
            Text(summaryText).font(.footnote).foregroundColor(.secondaryText)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.lavenderTint)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var summaryText: String {
        if format == .careLink { return "Care Link isn’t available yet. Please choose PDF or CSV." }
        if sections.isEmpty { return "Choose at least one section to include." }
        return format == .pdf ? "Formatted for easy reading by your neurologist during clinic visits."
                              : "Opens in Excel, Numbers or Google Sheets."
    }

    private var exportButton: some View {
        Button(action: export) {
            Label(format == .csv ? "Generate & Share CSV" : "Generate & Share PDF", systemImage: "square.and.arrow.up")
                .font(.headline)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .tint(.primaryPurple)
        .controlSize(.large)
        .disabled(!canExport)
    }

    // MARK: Making the file

    private func export() {
        let (start, end) = period
        var tables: [ReportTable] = []
        if sections.contains(.basicData) { tables.append(ReportBuilder.basicData(profile.profile)) }
        if sections.contains(.diary) {
            tables.append(ReportBuilder.diary(seizures.entries, from: start, to: end, showsTriggers: sections.contains(.notes)))
        }
        if sections.contains(.medications) {
            tables.append(ReportBuilder.medications(medications.medications, logs: medications.logs, from: start, to: end))
        }
        if sections.contains(.notes) {
            tables.append(ReportBuilder.notes(seizures.entries, feelings: feelings.today, showsSleep: hasSleep, from: start, to: end))
        }

        let data = format == .pdf ? ReportBuilder.pdf(tables, period: periodText) : ReportBuilder.csv(tables)
        let name = format == .pdf ? "SeizureCare-Report.pdf" : "SeizureCare-Data.csv"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
        do {
            try data.write(to: url, options: [.atomic, .completeFileProtection])
            file = ShareFile(url: url)
        } catch {
            showError = true
        }
    }
}

// The standard iOS share sheet
struct ShareSheet: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [url], applicationActivities: nil)
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}
