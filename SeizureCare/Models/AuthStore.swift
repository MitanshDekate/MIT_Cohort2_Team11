import SwiftUI
import Combine

// PROTOTYPE: a pretend account. Nothing is checked, sent or stored anywhere.
struct DummyUser: Equatable {
    let email: String
    let provider: String   // "Email", "Apple" or "Google"
}

class AuthStore: ObservableObject {
    @Published var user: DummyUser?

    // Signing in always works. An empty email gets a placeholder one.
    func signIn(email: String, provider: String) {
        let cleaned = email.trimmingCharacters(in: .whitespaces)
        user = DummyUser(email: cleaned.isEmpty ? "demo@seizurecare.app" : cleaned, provider: provider)
    }

    func signOut() {
        user = nil
    }
}
