import SwiftUI

private struct OnboardingPage: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let symbol: String
}

struct OnboardingView: View {
    @EnvironmentObject private var router: AppRouter
    @State private var page = 0

    private let pages: [OnboardingPage] = [
        OnboardingPage(
            title: "Predict your peak",
            subtitle: "Generative reconstruction ranks the strongest versions of you — tuned for the platforms that matter.",
            symbol: "sparkles"
        ),
        OnboardingPage(
            title: "Identity-safe enhancement",
            subtitle: "Mock pipeline simulates embeddings and consistency checks. Production will wire FLUX-class inference + ranking.",
            symbol: "face.smiling"
        ),
        OnboardingPage(
            title: "Profile-grade polish",
            subtitle: "Dating, LinkedIn, Instagram contexts rebalance lighting, expression, and background salience automatically.",
            symbol: "camera.aperture"
        ),
        OnboardingPage(
            title: "Curate with intention",
            subtitle: "Heart, reject, and reorder. Your final set is engineered to feel expensive, confident, and unmistakably you.",
            symbol: "heart.text.square"
        )
    ]

    var body: some View {
        ZStack {
            AppColors.voidBlack.ignoresSafeArea()
            KParticleBackground().opacity(0.35).ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    Text("Kiss")
                        .font(AppTypography.title(22, weight: .bold))
                        .foregroundStyle(AppColors.textPrimary)
                    Text(".photography")
                        .font(AppTypography.title(22, weight: .regular))
                        .foregroundStyle(AppColors.textSecondary)
                    Spacer()
                    Text("0\(page + 1)")
                        .font(AppTypography.mono(12, weight: .semibold))
                        .foregroundStyle(AppColors.textTertiary)
                }
                .padding(.horizontal, 22)
                .padding(.top, 12)

                TabView(selection: $page) {
                    ForEach(Array(pages.enumerated()), id: \.offset) { index, item in
                        OnboardingPageView(page: item)
                            .tag(index)
                            .padding(.horizontal, 22)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.spring(response: 0.5, dampingFraction: 0.86), value: page)

                HStack(spacing: 8) {
                    ForEach(0..<pages.count, id: \.self) { i in
                        Capsule()
                            .fill(i == page ? AppColors.crimson : AppColors.steel.opacity(0.5))
                            .frame(width: i == page ? 28 : 8, height: 8)
                            .animation(.spring(response: 0.45, dampingFraction: 0.82), value: page)
                    }
                }
                .padding(.bottom, 12)

                KPrimaryButton(title: page == pages.count - 1 ? "Enter the atelier" : "Continue") {
                    AppHaptics.selection()
                    if page < pages.count - 1 {
                        withAnimation { page += 1 }
                    } else {
                        AppHaptics.success()
                        router.finishOnboarding()
                    }
                }
                .padding(.horizontal, 22)
                .padding(.bottom, 28)
            }
        }
    }
}

private struct OnboardingPageView: View {
    let page: OnboardingPage

    var body: some View {
        VStack(spacing: 26) {
            Spacer(minLength: 20)

            KGlowCard {
                VStack(spacing: 18) {
                    Image(systemName: page.symbol)
                        .font(.system(size: 44, weight: .thin))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [AppColors.silver, AppColors.crimsonGlow.opacity(0.9)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .symbolRenderingMode(.hierarchical)
                        .padding(.top, 6)

                    VStack(alignment: .leading, spacing: 12) {
                        Text(page.title)
                            .font(AppTypography.title(30, weight: .semibold))
                            .foregroundStyle(AppColors.textPrimary)
                            .fixedSize(horizontal: false, vertical: true)

                        Text(page.subtitle)
                            .font(AppTypography.body(16, weight: .regular))
                            .foregroundStyle(AppColors.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }

            Spacer(minLength: 20)
        }
    }
}
