import CryptoKit
import GoogleSignIn
import Security
import UIKit

/// Esegue il flusso "Accedi con Google" con l'SDK nativo GoogleSignIn-iOS e restituisce
/// idToken + nonce grezzo da inoltrare a Supabase `signInWithIdToken`.
/// Stesso schema di `AppleSignInCoordinator`: al provider si passa il nonce cifrato (SHA256),
/// a Supabase quello grezzo. Il client ID è quello iOS (identificativo pubblico, non un segreto):
/// nessun `serverClientID`, così l'`aud` del token resta il client iOS.
@MainActor
enum GoogleSignInCoordinator {
    /// Client OAuth di tipo iOS per il bundle `com.gardencalendar.app` (progetto Google Cloud `garden-calendar-516410`).
    static let iosClientID = "819496491414-8e56r6idajcf3v4tqqr6nnci44bmmfhl.apps.googleusercontent.com"

    enum GoogleSignInError: Error {
        case noPresentingController
        case missingIdToken
    }

    /// Restituisce `nil` se l'utente annulla il pannello Google: non è un errore da mostrare.
    static func signIn() async throws -> (idToken: String, nonce: String)? {
        GIDSignIn.sharedInstance.configuration = GIDConfiguration(clientID: iosClientID)

        guard let presenter = topViewController() else {
            throw GoogleSignInError.noPresentingController
        }

        let rawNonce = randomNonceString()
        do {
            let result = try await GIDSignIn.sharedInstance.signIn(
                withPresenting: presenter,
                hint: nil,
                additionalScopes: nil,
                nonce: sha256(rawNonce)
            )
            guard let idToken = result.user.idToken?.tokenString else {
                throw GoogleSignInError.missingIdToken
            }
            return (idToken, rawNonce)
        } catch let error as NSError where error.code == GIDSignInError.canceled.rawValue {
            return nil
        }
    }

    static func signOut() {
        GIDSignIn.sharedInstance.signOut()
    }

    /// Consuma l'URL di ritorno di Google, se appartiene al flusso di login. Restituisce `true` se l'ha gestito.
    static func handle(url: URL) -> Bool {
        GIDSignIn.sharedInstance.handle(url)
    }

    private static func topViewController() -> UIViewController? {
        let window = UIApplication.shared.connectedScenes
            .compactMap { ($0 as? UIWindowScene)?.keyWindow }
            .first
        var top = window?.rootViewController
        while let presented = top?.presentedViewController {
            top = presented
        }
        return top
    }

    private static func randomNonceString(length: Int = 32) -> String {
        var randomBytes = [UInt8](repeating: 0, count: length)
        let status = SecRandomCopyBytes(kSecRandomDefault, randomBytes.count, &randomBytes)
        precondition(status == errSecSuccess, "Impossibile generare nonce sicuro")
        let charset: [Character] = Array("0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._")
        return String(randomBytes.map { charset[Int($0) % charset.count] })
    }

    private static func sha256(_ input: String) -> String {
        SHA256.hash(data: Data(input.utf8))
            .compactMap { String(format: "%02x", $0) }
            .joined()
    }
}
