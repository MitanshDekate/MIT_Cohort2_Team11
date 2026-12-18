import SwiftUI
import Combine

// Decorative wave pinned to the very bottom edge of the screen (image "waveform" in Assets)
struct BottomWave: View {
    var body: some View {
        Image("waveform")
            .resizable()
            .scaledToFit()
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            .ignoresSafeArea()
            .allowsHitTesting(false)
    }
}

extension View {
    // App background color with the wave at the bottom, for Form screens
    func waveBackground() -> some View {
        background {
            ZStack(alignment: .bottom) {
                Color.appBackground
                BottomWave()
            }
            .ignoresSafeArea()
        }
    }
}
