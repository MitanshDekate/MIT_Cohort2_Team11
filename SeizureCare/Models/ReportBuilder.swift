import Foundation
import SwiftUI
import UIKit

// What can be put in an export
enum ExportSection: String, CaseIterable, Identifiable {
    case diary = "Seizure Diary & Timestamps"
    case medications = "Medications & Adherence"
    case notes = "Triggers, Sleep & Mood Notes"
    case basicData = "Basic Data"
    var id: String { rawValue }
}

// One table of the report. The first column is the name of the row.
struct ReportTable {
    let title: String
    let columns: [String]
    let rows: [[String]]
}

// Makes the tables of a report, and turns them into a PDF or CSV file
enum ReportBuilder {

    // MARK: Tables

    static func diary(_ entries: [SeizureEntry], from start: Date, to end: Date, showsTriggers: Bool) -> ReportTable {
        var columns = ["Date", "Type", "Level", "Duration", "Recovery", "Awareness", "During", "After", "Actions"]
        if showsTriggers { columns.append("Triggers") }

        let rows = entries.filter { $0.date >= start && $0.date <= end }.sorted { $0.date > $1.date }.map { entry -> [String] in
            let date = entry.date.text("d MMM yyyy, h:mm a")
            // A quick log has no real details, so do not print its placeholder values
            if entry.needsDetails { return [date, "Quick log, details not added"] + Array(repeating: "", count: columns.count - 2) }
            var row = [date, entry.type.rawValue, entry.severity.rawValue, entry.durationSeconds.asDuration,
                       "\(entry.recoveryMinutes) min", entry.awareness, entry.duringText, entry.symptomsText, entry.actionsText]
            if showsTriggers { row.append(entry.triggersText) }
            return row
        }
        return ReportTable(title: "Seizure diary (\(rows.count))", columns: columns, rows: rows)
    }

    static func medications(_ medications: [Medication], logs: [DoseLog], from start: Date, to end: Date) -> ReportTable {
        let calendar = Calendar.current
        let rows = medications.map { medication -> [String] in
            var taken = 0, skipped = 0, missed = 0
            var day = calendar.startOfDay(for: max(start, medication.startDate))
            while day <= end {
                for dose in medication.doses(on: day, logs: logs) {
                    switch dose.status {
                    case .taken: taken += 1
                    case .skipped: skipped += 1
                    case .missed: missed += 1
                    case .upcoming: break
                    }
                }
                guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
                day = next
            }
            return [medication.name, medication.strengthText, medication.frequencyText,
                    medication.isActive ? "Yes" : "No",
                    medication.isActive ? "\(taken) of \(taken + skipped + missed)" : "",
                    medication.isActive ? "\(skipped)" : "", medication.isActive ? "\(missed)" : ""]
        }
        return ReportTable(title: "Medications",
                           columns: ["Medicine", "Strength", "Frequency", "Taking now", "Doses taken", "Skipped", "Missed"], rows: rows)
    }

    static func notes(_ entries: [SeizureEntry], feelings: [FeelingCategory: String], showsSleep: Bool,
                      from start: Date, to end: Date) -> ReportTable {
        var counts: [String: Int] = [:]
        for entry in entries where entry.date >= start && entry.date <= end {
            for trigger in entry.triggers { counts[trigger, default: 0] += 1 }
        }
        let triggers = counts.sorted { $0.value == $1.value ? $0.key < $1.key : $0.value > $1.value }
            .map { "\($0.key) (\($0.value))" }.joined(separator: ", ")

        var rows = [["Triggers", triggers.isEmpty ? "None logged" : triggers]]
        for category in FeelingCategory.allCases {
            rows.append(["\(category.rawValue) today", feelings[category] ?? "Not logged"])
        }
        // Sleep is still made-up data, so the report says so
        if showsSleep { rows.append(["Sleep", "\(SleepSampleData.weekAverage) average, last 7 days (SAMPLE DATA)"]) }
        return ReportTable(title: "Triggers, sleep and mood", columns: ["Topic", "Details"], rows: rows)
    }

    static func basicData(_ profile: UserProfile) -> ReportTable {
        var rows = [["Name", profile.name]]
        if let birthday = profile.dateOfBirth { rows.append(["Date of birth", birthday.text("d MMM yyyy")]) }
        if let age = profile.age { rows.append(["Age", "\(age) years"]) }
        if let sex = profile.sex { rows.append(["Sex", sex]) }
        if let group = profile.bloodGroup { rows.append(["Blood group", group]) }
        if let height = profile.heightCm { rows.append(["Height", "\(height.formatted()) cm"]) }
        if let weight = profile.weightKg { rows.append(["Weight", "\(weight.formatted()) kg"]) }
        return ReportTable(title: "Basic data", columns: ["Detail", "Value"], rows: rows)
    }

    // MARK: CSV

    static func csv(_ tables: [ReportTable]) -> Data {
        // Wraps a value in quotes so commas inside it do not break the columns
        func quoted(_ text: String) -> String {
            "\"" + text.replacingOccurrences(of: "\"", with: "\"\"") + "\""
        }
        let parts = tables.map { table in
            ([[table.title], table.columns] + table.rows)
                .map { $0.map(quoted).joined(separator: ",") }
                .joined(separator: "\n")
        }
        return Data(parts.joined(separator: "\n\n").utf8)
    }

    // MARK: PDF (A4)

    static func pdf(_ tables: [ReportTable], period: String) -> Data {
        let page = CGRect(x: 0, y: 0, width: 595, height: 842)
        let margin: CGFloat = 44
        let renderer = UIGraphicsPDFRenderer(bounds: page)

        return renderer.pdfData { context in
            var y = margin
            context.beginPage()

            // Draws one block of text and starts a new page when it does not fit
            func draw(_ text: String, size: CGFloat, weight: UIFont.Weight = .regular, color: UIColor = .black, space: CGFloat) {
                let string = NSAttributedString(string: text, attributes: [
                    .font: UIFont.systemFont(ofSize: size, weight: weight), .foregroundColor: color
                ])
                let width = page.width - margin * 2
                let height = ceil(string.boundingRect(with: CGSize(width: width, height: .greatestFiniteMagnitude),
                                                      options: [.usesLineFragmentOrigin, .usesFontLeading], context: nil).height)
                if y + height > page.height - margin {
                    context.beginPage()
                    y = margin
                }
                string.draw(with: CGRect(x: margin, y: y, width: width, height: height),
                            options: [.usesLineFragmentOrigin, .usesFontLeading], context: nil)
                y += height + space
            }

            draw("SeizureCare report", size: 24, weight: .bold, space: 4)
            draw(period, size: 12, color: .darkGray, space: 2)
            draw("Made on \(Date().text("d MMM yyyy")). Entered by the user, not checked by a doctor.", size: 10, color: .darkGray, space: 20)

            for table in tables {
                draw(table.title, size: 16, weight: .semibold, color: UIColor(Color.primaryPurple), space: 8)
                if table.rows.isEmpty { draw("Nothing logged in this period.", size: 11, color: .darkGray, space: 6) }
                for row in table.rows {
                    let isPair = table.columns.count == 2
                    draw(isPair ? "\(row[0]): \(row[1])" : row[0], size: 11.5, weight: isPair ? .regular : .semibold, space: isPair ? 4 : 1)
                    if !isPair {
                        let details = zip(table.columns, row).dropFirst().filter { !$0.1.isEmpty }
                            .map { "\($0.0): \($0.1)" }.joined(separator: "  ·  ")
                        draw(details, size: 10.5, color: .darkGray, space: 8)
                    }
                }
                y += 14
            }
        }
    }
}
