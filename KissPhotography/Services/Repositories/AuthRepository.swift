import Foundation
import Combine

@MainActor
final class AuthRepository: ObservableObject {
    @Published private(set) var currentUser: UserProfile?

    private let service: AuthServiceProtocol

    init(service: AuthServiceProtocol) {
        self.service = service
    }

    func login(email: String, password: String) async throws {
        currentUser = try await service.login(email: email, password: password)
    }

    func signUp(email: String, password: String, name: String) async throws {
        currentUser = try await service.signUp(email: email, password: password, name: name)
    }

    func signInWithApple(userIdentifier: String, email: String?) async throws {
        currentUser = try await service.signInWithApple(userIdentifier: userIdentifier, email: email)
    }

    func requestPasswordReset(email: String) async throws {
        try await service.requestPasswordReset(email: email)
    }

    /// Mock billing tick — production: server-authoritative credits after job completion.
    func applyMockCreditConsumption() {
        guard var user = currentUser else { return }
        user.creditsRemaining = max(0, user.creditsRemaining - 1)
        user.photosGenerated += 1
        currentUser = user
    }

    func clearLocalSession() {
        currentUser = nil
    }
}
