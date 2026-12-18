import SwiftUI
import Combine

// Shown instead of the level on a quick log
struct DetailsNeededBadge: View {
    var body: some View {
        Text("Add details")
            .font(.caption.weight(.medium))
            .foregroundColor(.orange)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(Color.orange.opacity(0.15))
            .clipShape(Capsule())
    }
}

struct SeverityBadge: View {
    let severity: SeizureSeverity

    var body: some View {
        Text(severity.rawValue)
            .font(.caption.weight(.medium))
            .foregroundColor(severity.textColor)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(severity.background)
            .clipShape(Capsule())
    }
}
