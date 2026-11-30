import SwiftUI
import Combine

// Small liquid glass circle with a chevron, used on cards and rows (iOS 26+)
struct GlassChevron: View {
    var size: CGFloat = 28

    var body: some View {
        Image(systemName: "chevron.right")
            .font(.system(size: size * 0.4, weight: .bold))
            .foregroundColor(.primaryPurple)
            .frame(width: size, height: size)
            .glassEffect(.regular, in: Circle())
    }
}
