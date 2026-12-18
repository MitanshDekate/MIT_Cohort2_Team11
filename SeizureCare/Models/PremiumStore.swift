import SwiftUI
import Combine

// PROTOTYPE: Premium is kept in memory only, so it is locked again each time the app starts.
class PremiumStore: ObservableObject {
    @Published var isPremium = false
}
