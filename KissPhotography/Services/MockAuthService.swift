import Foundation

enum AuthError: LocalizedError {
    case invalidCredentials
    case networkSimulated
    case appleCancelled

    var errorDescription: String? {
        switch self {
        case .invalidCredentials: return "We couldn’t sign you in. Check your email and password."
        case .networkSimulated: return "Connection issue. Try again."
        case .appleCancelled: return "Sign in with Apple was cancelled."
        }
    }
}

/// Mock authentication — swap for `KissAuthAPI` + Keychain session tokens.
protocol AuthServiceProtocol: Sendable {
    func login(email: String, password: String) async throws -> UserProfile
    func signUp(email: String, password: String, name: String) async throws -> UserProfile
    func signInWithApple(userIdentifier: String, email: String?) async throws -> UserProfile
    func requestPasswordReset(email: String) async throws
}

final class MockAuthService: AuthServiceProtocol, @unchecked Sendable {
    func login(email: String, password: String) async throws -> UserProfile {
        try await Task.sleep(nanoseconds: 900_000_000)
        let normalized = email.lowercased().trimmingCharacters(in: .whitespaces)
        if normalized.isEmpty || password.count < 6 {
            throw AuthError.invalidCredentials
        }
        return UserProfile(
            id: UUID(),
            email: normalized,
            displayName: normalized.split(separator: "@").first.map(String.init) ?? "Creator",
            creditsRemaining: 24,
            photosGenerated: 128,
            profileScore: 86,
            subscriptionTier: .pro
        )
    }

    func signUp(email: String, password: String, name: String) async throws -> UserProfile {
        try await Task.sleep(nanoseconds: 1_000_000_000)
        let normalized = email.lowercased().trimmingCharacters(in: .whitespaces)
        guard !normalized.isEmpty, password.count >= 8 else {
            throw AuthError.invalidCredentials
        }
        return UserProfile(
            id: UUID(),
            email: normalized,
            displayName: name.isEmpty ? "New Voice" : name,
            creditsRemaining: 12,
            photosGenerated: 0,
            profileScore: 62,
            subscriptionTier: .free
        )
    }

    func signInWithApple(userIdentifier: String, email: String?) async throws -> UserProfile {
        try await Task.sleep(nanoseconds: 800_000_000)
        if userIdentifier.isEmpty { throw AuthError.appleCancelled }
        let inferredEmail = email ?? "\(userIdentifier.prefix(8))@privaterelay.appleid.com"
        return UserProfile(
            id: UUID(),
            email: inferredEmail,
            displayName: "Apple Member",
            creditsRemaining: 18,
            photosGenerated: 44,
            profileScore: 79,
            subscriptionTier: .pro
        )
    }

    func requestPasswordReset(email: String) async throws {
        try await Task.sleep(nanoseconds: 700_000_000)
        if email.isEmpty { throw AuthError.invalidCredentials }
    }
}
