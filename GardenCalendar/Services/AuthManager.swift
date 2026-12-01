import Foundation
import Supabase
import Observation

@MainActor
@Observable
final class AuthManager {
    static let shared = AuthManager()

    private let client = SupabaseConfig.client

    var session: Session?
    var user: User?
    var isAuthenticated: Bool = false
    var isLoading: Bool = true
    var isAdmin: Bool = false
    /// True quando l'utente arriva dal link di recupero password: mostra il form nuova password.
    var isPasswordRecovery: Bool = false

    private var observationTask: Task<Void, Never>?

    private init() {}

    /// Osserva i cambi di stato auth (refresh token, signOut, scadenza sessione).
    /// Senza questo, una sessione persa a metà uso lascia `isAuthenticated = true`
    /// stale: l'UI mostra le tab ma il client invia richieste anon → RLS 42501.
    func startObserving() {
        guard observationTask == nil else { return }
        observationTask = Task { [weak self] in
            guard let self else { return }
            for await (event, session) in client.auth.authStateChanges {
                switch event {
                case .initialSession, .signedIn, .tokenRefreshed, .userUpdated:
                    self.applySession(session)
                case .passwordRecovery:
                    self.applySession(session)
                    self.isPasswordRecovery = true
                case .signedOut:
                    self.applySession(nil)
                    self.isPasswordRecovery = false
                default:
                    break
                }
                self.isLoading = false
            }
        }
    }

    /// Legge il flag admin da `app_metadata` (scrivibile solo dal server).
    private static func adminFlag(_ user: User?) -> Bool {
        guard let value = user?.appMetadata["is_admin"] else { return false }
        if let b = value.boolValue { return b }
        return value.stringValue?.lowercased() == "true"
    }

    private func applySession(_ session: Session?) {
        self.session = session
        self.user = session?.user
        self.isAuthenticated = session != nil
        self.isAdmin = Self.adminFlag(session?.user)
    }

    func checkSession() async {
        isLoading = true
        do {
            let currentSession = try await client.auth.session
            self.session = currentSession
            self.user = currentSession.user
            self.isAuthenticated = true
            self.isAdmin = Self.adminFlag(currentSession.user)
        } catch {
            session = nil
            user = nil
            isAuthenticated = false
            isAdmin = false
        }
        isLoading = false
    }

    func signIn(email: String, password: String) async throws {
        let result = try await client.auth.signIn(email: email, password: password)
        session = result
        user = result.user
        isAuthenticated = true
        isAdmin = Self.adminFlag(result.user)
    }

    func signUp(email: String, password: String) async throws {
        let response = try await client.auth.signUp(
            email: email,
            password: password,
            redirectTo: URL(string: "garden-calendar://auth-callback")
        )
        if let s = response.session {
            session = s
            user = s.user
            isAuthenticated = true
            isAdmin = Self.adminFlag(s.user)
        }
    }

    /// Chiave UserDefaults: reset password richiesto e link non ancora aperto.
    /// Serve perché col flusso PKCE (default di supabase-swift) l'evento `.passwordRecovery`
    /// non viene emesso: il link di recupero torna come `?code=` senza `type=recovery`.
    private static let pendingRecoveryKey = "pendingPasswordRecoveryAt"

    func handleDeepLink(url: URL) async {
        do {
            // Attende lo scambio del codice prima di leggere la sessione (handle(_:) è fire-and-forget).
            let newSession = try await client.auth.session(from: url)
            applySession(newSession)
            isLoading = false
            let defaults = UserDefaults.standard
            if let requestedAt = defaults.object(forKey: Self.pendingRecoveryKey) as? Date,
               Date().timeIntervalSince(requestedAt) < 24 * 3600 {
                isPasswordRecovery = true
            }
            defaults.removeObject(forKey: Self.pendingRecoveryKey)
        } catch {
            await checkSession()
        }
    }

    func signInWithApple(idToken: String, nonce: String) async throws {
        let result = try await client.auth.signInWithIdToken(credentials: .init(provider: .apple, idToken: idToken, nonce: nonce))
        session = result
        user = result.user
        isAuthenticated = true
        isAdmin = Self.adminFlag(result.user)
    }

    /// Accesso con Google, come Budget 365: il server verifica il token Google (audience,
    /// email verificata, nonce) e restituisce un token monouso; il client apre la sessione con esso.
    func signInWithGoogle(idToken: String, nonce: String) async throws {
        let response: GoogleSocialLoginResponse = try await client.functions.invoke(
            "social-login",
            options: FunctionInvokeOptions(body: GoogleSocialLoginRequest(idToken: idToken, nonce: nonce))
        )
        let result = try await client.auth.verifyOTP(tokenHash: response.tokenHash, type: .magiclink)
        session = result.session
        user = result.user
        isAuthenticated = true
        isAdmin = Self.adminFlag(result.user)
    }

    func signOut() async {
        try? await client.auth.signOut()
        GoogleSignInCoordinator.signOut()
        session = nil
        user = nil
        isAuthenticated = false
        isAdmin = false
        isPasswordRecovery = false
        NotificationManager.shared.cancelAll()
    }

    func resetPassword(email: String) async throws {
        try await client.auth.resetPasswordForEmail(
            email,
            redirectTo: URL(string: "garden-calendar://auth-callback")
        )
        UserDefaults.standard.set(Date(), forKey: Self.pendingRecoveryKey)
    }

    /// Imposta una nuova password per l'utente corrente (flusso recupero password).
    func updatePassword(_ newPassword: String) async throws {
        _ = try await client.auth.update(user: UserAttributes(password: newPassword))
        // Il flag isPasswordRecovery viene azzerato dalla sheet alla chiusura (dopo la conferma).
    }

    /// Elimina definitivamente l'account via edge function, poi pulisce lo stato locale.
    func deleteAccount() async throws {
        try await client.functions.invoke("delete-account")
        NotificationManager.shared.cancelAll()
        await signOut()
    }
}

/// Corpo inviato alla edge function `social-login` (replica di Budget 365).
struct GoogleSocialLoginRequest: Encodable {
    let idToken: String
    let nonce: String
}

/// Risposta della edge function: token monouso per aprire la sessione.
struct GoogleSocialLoginResponse: Decodable {
    let tokenHash: String
    let email: String

    enum CodingKeys: String, CodingKey {
        case tokenHash = "token_hash"
        case email
    }
}
