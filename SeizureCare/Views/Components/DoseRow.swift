import SwiftUI
import Combine

extension DoseStatus {
    var textColor: Color {
        switch self {
        case .taken: return .green
        case .skipped: return .orange
        case .missed: return .warningRed
        case .upcoming: return .primaryPurple
        }
    }
    var background: Color {
        switch self {
        case .missed: return .warningBackground
        case .upcoming: return .lavenderTint
        default: return textColor.opacity(0.15)
        }
    }
}

struct StatusBadge: View {
    let status: DoseStatus

    var body: some View {
        HStack(spacing: 4) {
            Text(status.rawValue)
            Image(systemName: "chevron.down").font(.system(size: 8, weight: .bold))
        }
        .font(.caption.weight(.medium))
        .foregroundColor(status.textColor)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(status.background)
        .clipShape(Capsule())
    }
}

// One dose with a menu to log it as taken / skipped (or clear it)
struct DoseRow: View {
    let dose: Dose
    var showName = false
    let onLog: (DoseStatus?) -> Void

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "clock").foregroundColor(.primaryPurple)
            VStack(alignment: .leading, spacing: 2) {
                if showName {
                    Text(dose.medicationName).font(.subheadline.weight(.semibold)).foregroundColor(.primaryText)
                }
                Text(dose.scheduled.text("hh:mm a"))
                    .font(showName ? .caption : .subheadline)
                    .foregroundColor(showName ? .secondaryText : .primaryText)
            }
            Spacer()
            Menu {
                Button("Mark as Taken", systemImage: "checkmark.circle") { onLog(.taken) }
                Button("Mark as Skipped", systemImage: "forward.circle") { onLog(.skipped) }
                if dose.status == .taken || dose.status == .skipped {
                    Button("Clear", systemImage: "arrow.uturn.backward", role: .destructive) { onLog(nil) }
                }
            } label: {
                StatusBadge(status: dose.status)
                    .frame(minHeight: 44)   // minimum touch target (HIG)
                    .contentShape(Rectangle())
            }
        }
        .padding(.vertical, 2)
    }
}
