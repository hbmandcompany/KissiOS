import SwiftUI

struct RootView: View {
    @EnvironmentObject private var router: AppRouter
    @EnvironmentObject private var kiss: KissRepository

    var body: some View {
        ZStack {
            AppColors.voidBlack.ignoresSafeArea()

            switch router.phase {
            case .splash:
                SplashView()
                    .transition(.opacity.combined(with: .scale(0.98)))
            case .onboarding:
                OnboardingView()
                    .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .opacity))
            case .auth:
                LoginView()
                    .transition(.opacity)
            case .main:
                MainTabView()
                    .transition(.opacity)
            }
        }
        .animation(.spring(response: 0.55, dampingFraction: 0.88), value: router.phase)
        .onAppear {
            kiss.seedDemoSessionsIfEmpty()
        }
    }
}
