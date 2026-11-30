import SwiftUI

/// Schermata di registrazione con validazione email, password match e conferma.
struct SignUpView: View {
    @Environment(AuthManager.self) private var authManager
    @Environment(LanguageManager.self) private var lang
    @Environment(\.dismiss) private var dismiss

    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var errorMessage: String?
    @State private var showError = false
    @State private var showSuccess = false
    @State private var isSubmitting = false
    @FocusState private var focusedField: Field?

    private enum Field { case email, password, confirm }

    private var isValidEmail: Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}"
        return email.range(of: emailRegex, options: .regularExpression) != nil
    }

    private var passwordsMatch: Bool {
        !password.isEmpty && password == confirmPassword
    }

    private var passwordValid: Bool {
        password.count >= 6
    }

    private var canSubmit: Bool {
        isValidEmail && passwordsMatch && passwordValid && !isSubmitting
    }

    var body: some View {
        ZStack {
            AppTheme.backgroundCream
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    Spacer().frame(height: 40)

                    Image(systemName: "person.crop.circle.badge.plus")
                        .font(.system(size: 56))
                        .foregroundStyle(AppTheme.primaryGreen)

                    Text(lang.auth.signUpTitle)
                        .font(.lora(28))
                        .foregroundStyle(AppTheme.textPrimary)

                    VStack(spacing: 16) {
                        VStack(alignment: .leading, spacing: 4) {
                            TextField("Email", text: $email)
                                .textContentType(.emailAddress)
                                .keyboardType(.emailAddress)
                                .autocapitalization(.none)
                                .autocorrectionDisabled()
                                .focused($focusedField, equals: .email)
                                .submitLabel(.next)
                                .onSubmit { focusedField = .password }
                                .padding()
                                .background(AppTheme.cardBackground)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(AppTheme.cardSecondaryWarm, lineWidth: 1))

                            if !email.isEmpty && !isValidEmail {
                                Text(lang.auth.emailInvalidError)
                                    .font(.caption)
                                    .foregroundStyle(.red)
                                    .padding(.leading, 4)
                            }
                        }

                        VStack(alignment: .leading, spacing: 4) {
                            SecureField("Password", text: $password)
                                .textContentType(.newPassword)
                                .focused($focusedField, equals: .password)
                                .submitLabel(.next)
                                .onSubmit { focusedField = .confirm }
                                .padding()
                                .background(AppTheme.cardBackground)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(AppTheme.cardSecondaryWarm, lineWidth: 1))

                            if !password.isEmpty && !passwordValid {
                                Text(lang.auth.passwordMinError)
                                    .font(.caption)
                                    .foregroundStyle(.red)
                                    .padding(.leading, 4)
                            }
                        }

                        VStack(alignment: .leading, spacing: 4) {
                            SecureField(lang.auth.confirmPasswordPlaceholder, text: $confirmPassword)
                                .textContentType(.newPassword)
                                .focused($focusedField, equals: .confirm)
                                .submitLabel(.go)
                                .onSubmit { if canSubmit { performSignUp() } }
                                .padding()
                                .background(AppTheme.cardBackground)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(AppTheme.cardSecondaryWarm, lineWidth: 1))

                            if !confirmPassword.isEmpty && !passwordsMatch {
                                Text(lang.auth.passwordMatchError)
                                    .font(.caption)
                                    .foregroundStyle(.red)
                                    .padding(.leading, 4)
                            }
                        }
                    }

                    Button(action: performSignUp) {
                        Group {
                            if isSubmitting {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Text(lang.auth.signUpButton)
                                    .fontWeight(.semibold)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(canSubmit ? AppTheme.primaryGreen : Color.gray)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 28))
                    }
                    .disabled(!canSubmit)

                    Button(action: { dismiss() }) {
                        Text(.init(lang.auth.loginLink))
                            .font(.dmSans(14))
                            .foregroundStyle(AppTheme.primaryGreen)
                    }

                    Spacer().frame(height: 40)
                }
                .padding(.horizontal, 24)
            }
        }
        .navigationTitle(lang.auth.signUpNavTitle)
        .navigationBarTitleDisplayMode(.inline)
        .alert(lang.auth.errorTitle, isPresented: $showError) {
            Button(lang.common.ok, role: .cancel) {}
        } message: {
            Text(errorMessage ?? lang.auth.errorUnknown)
        }
        .alert(lang.auth.registrationSuccessTitle, isPresented: $showSuccess) {
            Button(lang.common.ok, role: .cancel) { dismiss() }
        } message: {
            Text(lang.auth.registrationSuccessMessage)
        }
    }

    private func performSignUp() {
        guard canSubmit else { return }
        isSubmitting = true
        Task {
            defer { isSubmitting = false }
            do {
                try await authManager.signUp(email: email.trimmingCharacters(in: .whitespaces), password: password)
                showSuccess = true
            } catch {
                errorMessage = error.localizedDescription
                showError = true
            }
        }
    }
}

#Preview {
    NavigationStack {
        SignUpView()
            .environment(AuthManager.shared)
            .environment(LanguageManager.shared)
    }
}
