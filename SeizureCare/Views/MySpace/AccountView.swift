import SwiftUI
import Combine

// PROTOTYPE account screen for the pretend sign-in
struct AccountView: View {
    @EnvironmentObject var auth: AuthStore
    @Environment(\.dismiss) private var dismiss
    @State private var showDeleteAlert = false

    var body: some View {
        List {
            if let user = auth.user {
                Section("Account") {
                    LabeledContent("Email", value: user.email)
                    LabeledContent("Signed in with", value: user.provider)
                }
            }

            Section {
                Button("Sign Out", role: .destructive) {
                    auth.signOut()
                    dismiss()
                }
                Button("Delete Account", role: .destructive) { showDeleteAlert = true }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Color.appBackground.ignoresSafeArea())
        .navigationTitle("Account")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Delete your account?", isPresented: $showDeleteAlert) {
            Button("Delete", role: .destructive) {
                auth.signOut()
                dismiss()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Your account will be deleted.")
        }
    }
}
