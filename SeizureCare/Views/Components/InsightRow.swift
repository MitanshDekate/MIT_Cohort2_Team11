import SwiftUI
import Combine

struct InsightRow: View {
    let insight: SleepInsight

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: insight.icon)
                .font(.title3)
                .foregroundColor(insight.color)
            Text(insight.text)
                .font(.subheadline)
                .foregroundColor(.primaryText)
            Spacer(minLength: 0)
        }
        .padding(14)
        .background(Color.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
