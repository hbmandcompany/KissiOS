import SwiftUI
import Combine

/// Central navigation + session state (MVVM-friendly router).
@MainActor
final class AppRouter: ObservableObject {
    enum RootPhase: Equatable {
        case splash
        case onboarding
        case auth
        case main
    }

    enum AuthSheet: Identifiable {
        case signUp
        case forgotPassword

        var id: String {
            switch self {
            case .signUp: return "signUp"
            case .forgotPassword: return "forgot"
            }
        }
    }

    @Published var phase: RootPhase = .splash
    @Published var hasCompletedOnboarding: Bool {
        didSet { UserDefaults.standard.set(hasCompletedOnboarding, forKey: Keys.onboarding) }
    }

    @Published var isSignedIn: Bool {
        didSet { UserDefaults.standard.set(isSignedIn, forKey: Keys.signedIn) }
    }

    @Published var authSheet: AuthSheet?

    @Published var selectedTab: MainTab = .home
    @Published var showCreationFlow = false
    @Published var pendingRankingSessionID: UUID?

    private enum Keys {
        static let onboarding = "kiss.onboarding.done"
        static let signedIn = "kiss.auth.signedIn"
    }

    init() {
        self.hasCompletedOnboarding = UserDefaults.standard.bool(forKey: Keys.onboarding)
        self.isSignedIn = UserDefaults.standard.bool(forKey: Keys.signedIn)
    }

    func splashFinished() {
        withAnimation(.spring(response: 0.55, dampingFraction: 0.88)) {
            if !hasCompletedOnboarding {
                phase = .onboarding
            } else if !isSignedIn {
                phase = .auth
            } else {
                phase = .main
            }
        }
    }

    func finishOnboarding() {
        hasCompletedOnboarding = true
        withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) {
            phase = isSignedIn ? .main : .auth
        }
    }

    func signedInSuccess() {
        isSignedIn = true
        withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) {
            phase = .main
        }
    }

    func signOut() {
        isSignedIn = false
        withAnimation(.easeInOut(duration: 0.35)) {
            phase = .auth
        }
    }

    func openRanking(for sessionID: UUID) {
        pendingRankingSessionID = sessionID
    }
}

enum MainTab: Hashable {
    case home
    case gallery
    case profile
}
