import SwiftUI

struct ContentView: View {
    @Environment(AuthManager.self) private var authManager
    @Environment(LanguageManager.self) private var lang

    var body: some View {
        Group {
            if authManager.isLoading {
                ProgressView(lang.common.loading)
                    .progressViewStyle(.circular)
            } else if !authManager.isAuthenticated {
                LoginView()
            } else {
                mainTabView
            }
        }
        .transition(.opacity)
        .animation(.easeInOut(duration: 0.3), value: authManager.isAuthenticated)
        .animation(.easeInOut(duration: 0.3), value: authManager.isLoading)
        .sheet(isPresented: Binding(
            get: { authManager.isPasswordRecovery },
            set: { if !$0 { authManager.isPasswordRecovery = false } }
        )) {
            NewPasswordSheet()
                .environment(authManager)
                .environment(lang)
                .interactiveDismissDisabled()
        }
    }

    @ViewBuilder
    private var mainTabView: some View {
        TabView {
            CalendarGridView()
                .tabItem {
                    Label(lang.tabs.calendar, systemImage: "calendar")
                }

            OrtoListView()
                .tabItem {
                    Label(lang.tabs.gardens, systemImage: "leaf")
                }

            DiagnosiView()
                .tabItem {
                    Label(lang.tabs.diagnosis, systemImage: "stethoscope")
                }

            CatalogoView()
                .tabItem {
                    Label(lang.tabs.plants, systemImage: "book")
                }
        }
        .tint(AppTheme.primaryGreen)
    }
}

/// Sheet mostrato dopo il link di recupero password: imposta la nuova password.
private struct NewPasswordSheet: View {
    @Environment(AuthManager.self) private var authManager
    @Environment(LanguageManager.self) private var lang
    @Environment(\.dismiss) private var dismiss

    @State private var newPassword = ""
    @State private var confirmPassword = ""
    @State private var isSubmitting = false
    @State private var errorMessage: String?
    @State private var done = false

    private var canSubmit: Bool {
        !isSubmitting && newPassword.count >= 6 && newPassword == confirmPassword
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    SecureField(lang.newPasswordField, text: $newPassword)
                        .textContentType(.newPassword)
                    SecureField(lang.newPasswordConfirmField, text: $confirmPassword)
                        .textContentType(.newPassword)
                } footer: {
                    if done {
                        Text(lang.newPasswordDone).foregroundStyle(AppTheme.primaryGreen)
                    } else if let errorMessage {
                        Text(errorMessage).foregroundStyle(.red)
                    } else if !confirmPassword.isEmpty && newPassword != confirmPassword {
                        Text(lang.auth.passwordMatchError).foregroundStyle(.red)
                    } else {
                        Text(lang.auth.passwordMinError)
                    }
                }

                Section {
                    if done {
                        Button(lang.common.ok) { dismiss() }
                    } else {
                        Button(action: submit) {
                            if isSubmitting {
                                ProgressView().frame(maxWidth: .infinity)
                            } else {
                                Text(lang.newPasswordSave).frame(maxWidth: .infinity)
                            }
                        }
                        .disabled(!canSubmit)
                    }
                }
            }
            .navigationTitle(lang.newPasswordTitle)
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func submit() {
        guard canSubmit else { return }
        isSubmitting = true
        errorMessage = nil
        Task {
            defer { isSubmitting = false }
            do {
                try await authManager.updatePassword(newPassword)
                done = true
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
}

private extension LanguageManager {
    var newPasswordTitle: String { language == .it ? "Nuova password" : "New password" }
    var newPasswordField: String { language == .it ? "Nuova password" : "New password" }
    var newPasswordConfirmField: String { language == .it ? "Conferma password" : "Confirm password" }
    var newPasswordSave: String { language == .it ? "Salva password" : "Save password" }
    var newPasswordDone: String { language == .it ? "Password aggiornata." : "Password updated." }
}
