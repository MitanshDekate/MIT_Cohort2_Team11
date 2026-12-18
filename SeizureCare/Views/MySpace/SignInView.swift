import SwiftUI
import Combine

enum AuthField: Hashable {
    case email, password
}

// PROTOTYPE sign-in screen: every button just signs in. Nothing is backed up yet.
struct SignInView: View {
    @EnvironmentObject var auth: AuthStore
    @Environment(\.dismiss) private var dismiss
    @State private var email = ""
    @State private var password = ""
    @FocusState private var focus: AuthField?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    card
                    Text("Prefer staying offline? You can keep using My Space without an account. Your data stays on this device only.")
                        .font(.footnote)
                        .foregroundColor(.secondaryText)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 12)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Color.appBackground.ignoresSafeArea())
            .navigationTitle("Sign in")
            .navigationSubtitle("Keep your data backed up")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { dismiss() } label: { Image(systemName: "xmark") }
                        .accessibilityLabel("Close")
                }
            }
            .keyboardDoneButton(focus: $focus)
        }
        .tint(.primaryPurple)
        .presentationDetents([.large])
    }

    private var card: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: "checkmark.shield")
                .font(.title2)
                .foregroundColor(.primaryPurple)
                .frame(width: 48, height: 48)
                .background(Color.lavenderTint)
                .clipShape(RoundedRectangle(cornerRadius: 14))

            Text("Back up your data safely").font(.title3.bold()).foregroundColor(.primaryText)
            Text("Sign in to sync across devices, restore your history anytime, and share reports with your care team.")
                .font(.subheadline)
                .foregroundColor(.secondaryText)

            wideButton("Continue with Apple", icon: "apple.logo", color: .white, background: .black) { signIn("Apple") }
                .padding(.top, 4)
            wideButton("Continue with Google", icon: "g.circle.fill", color: .primaryText, background: .cardBackground) { signIn("Google") }

            HStack(spacing: 12) {
                VStack { Divider() }
                Text("OR EMAIL").font(.caption).foregroundColor(.secondaryText)
                VStack { Divider() }
            }
            .padding(.vertical, 4)

            fieldLabel("Email address")
            TextField("name@example.com", text: $email)
                .keyboardType(.emailAddress)
                .textContentType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.next)
                .focused($focus, equals: .email)
                .onSubmit { focus = .password }
                .modifier(FieldBox())

            fieldLabel("Password")
            SecureField("Password", text: $password)
                .textContentType(.password)
                .submitLabel(.go)
                .focused($focus, equals: .password)
                .onSubmit { signIn("Email") }
                .modifier(FieldBox())

            wideButton("Sign in", icon: nil, color: .white, background: .primaryPurple) { signIn("Email") }
                .padding(.top, 6)
        }
        .cardStyle()
    }

    private func fieldLabel(_ text: String) -> some View {
        Text(text)
            .font(.subheadline.weight(.medium))
            .foregroundColor(.primaryText)
            .padding(.bottom, -6)
            .accessibilityHidden(true)
    }

    private func wideButton(_ title: String, icon: String?, color: Color, background: Color,
                            action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                if let icon { Image(systemName: icon) }
                Text(title)
            }
            .font(.headline)
            .foregroundColor(color)
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(background)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.softLavender, lineWidth: background == .cardBackground ? 1 : 0))
        }
        .buttonStyle(.plain)
    }

    private func signIn(_ provider: String) {
        auth.signIn(email: email, provider: provider)
        dismiss()
    }
}

// Light box around a text field
struct FieldBox: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(.horizontal, 14)
            .frame(minHeight: 48)
            .background(Color.appBackground)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.softLavender, lineWidth: 1))
    }
}
