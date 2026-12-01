import SwiftUI
import Combine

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
