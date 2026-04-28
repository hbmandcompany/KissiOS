import SwiftUI

struct SplashView: View {
    @EnvironmentObject private var router: AppRouter

    @State private var logoScale: CGFloat = 0.82
    @State private var logoOpacity: Double = 0
    @State private var taglineOffset: CGFloat = 18
    @State private var taglineOpacity: Double = 0
    @State private var glowPulse: CGFloat = 0.55

    var body: some View {
        ZStack {
            AppColors.gradientLuxuryBackground.ignoresSafeArea()
            KParticleBackground()
                .opacity(0.9)
                .ignoresSafeArea()

            RadialGradient(
                colors: [
                    AppColors.crimson.opacity(0.22),
                    Color.clear
                ],
                center: .center,
                startRadius: 20,
                endRadius: 220
            )
            .blur(radius: 40)
            .scaleEffect(1.05 + glowPulse * 0.04)
            .opacity(0.85)

            VStack(spacing: 22) {
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    AppColors.crimson.opacity(0.35),
                                    AppColors.crimsonGlow.opacity(0.12),
                                    Color.clear
                                ],
                                center: .center,
                                startRadius: 4,
                                endRadius: 90
                            )
                        )
                        .frame(width: 160, height: 160)
                        .blur(radius: glowPulse * 22)

                    Text("K")
                        .font(AppTypography.display(64, weight: .medium))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [AppColors.silver, AppColors.textPrimary],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .shadow(color: AppColors.crimson.opacity(0.45), radius: 18, y: 6)
                }
                .scaleEffect(logoScale)
                .opacity(logoOpacity)

                VStack(spacing: 10) {
                    Text("Kiss.photography")
                        .font(AppTypography.title(26, weight: .semibold))
                        .foregroundStyle(AppColors.textPrimary)

                    Text("Your best self, predicted.")
                        .font(AppTypography.body(16, weight: .medium))
                        .foregroundStyle(AppColors.textSecondary)
                        .multilineTextAlignment(.center)
                        .offset(y: taglineOffset)
                        .opacity(taglineOpacity)
                }
                .padding(.horizontal, 32)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.9, dampingFraction: 0.78)) {
                logoScale = 1.0
                logoOpacity = 1
            }
            withAnimation(.easeOut(duration: 0.9).delay(0.35)) {
                taglineOffset = 0
                taglineOpacity = 1
            }
            withAnimation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true)) {
                glowPulse = 1
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 2.1) {
                AppHaptics.light()
                router.splashFinished()
            }
        }
    }
}
