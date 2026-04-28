import Foundation
import AuthenticationServices

@MainActor
final class AuthViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    @Published var name = ""
    @Published var resetEmail = ""

    @Published var isLoading = false
    @Published var errorMessage: String?

    func login(auth: AuthRepository) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            try await auth.login(email: email, password: password)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func signUp(auth: AuthRepository) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            try await auth.signUp(email: email, password: password, name: name)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func reset(auth: AuthRepository) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            try await auth.requestPasswordReset(email: resetEmail.isEmpty ? email : resetEmail)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func handleApple(credential: ASAuthorizationAppleIDCredential, auth: AuthRepository) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        let userId = credential.user
        let email = credential.email
        do {
            try await auth.signInWithApple(userIdentifier: userId, email: email)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
