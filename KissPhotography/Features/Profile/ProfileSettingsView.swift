import SwiftUI
import UIKit

struct ProfileSettingsView: View {
    @EnvironmentObject private var router: AppRouter
    @EnvironmentObject private var auth: AuthRepository

    @StateObject private var vm = ProfileViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                AppColors.voidBlack.ignoresSafeArea()
                KParticleBackground().opacity(0.15).ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        KGlowCard {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Subscription")
                                    .font(AppTypography.caption(12, weight: .bold))
                                    .foregroundStyle(AppColors.textTertiary)
                                    .tracking(1.1)
                                HStack {
                                    Text(auth.currentUser?.subscriptionTier.title ?? "—")
                                        .font(AppTypography.title(26, weight: .semibold))
                                        .foregroundStyle(AppColors.textPrimary)
                                    Spacer()
                                    Text("Active")
                                        .font(AppTypography.caption(12, weight: .bold))
                                        .foregroundStyle(AppColors.voidBlack)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 6)
                                        .background(Capsule().fill(AppColors.crimsonGlow))
                                }
                                Text("Credits remaining: \(auth.currentUser?.creditsRemaining ?? 0)")
                                    .font(AppTypography.body(15, weight: .medium))
                                    .foregroundStyle(AppColors.textSecondary)
                            }
                        }

                        sectionTitle("Account")
                        KGlowCard {
                            VStack(alignment: .leading, spacing: 12) {
                                row("Email", auth.currentUser?.email ?? "—")
                                row("Display name", auth.currentUser?.displayName ?? "—")
                            }
                        }

                        sectionTitle("Experience")
                        KGlowCard {
                            VStack(alignment: .leading, spacing: 14) {
                                Text("Dark atelier only — light mode intentionally omitted for brand continuity.")
                                    .font(AppTypography.body(14))
                                    .foregroundStyle(AppColors.textSecondary)
                                Text("Production will add privacy controls, data export, and device management.")
                                    .font(AppTypography.caption(13, weight: .medium))
                                    .foregroundStyle(AppColors.textTertiary)
                            }
                        }

                        KPrimaryButton(title: "Sign out", style: .ghost) {
                            AppHaptics.medium()
                            vm.showSignOutConfirm = true
                        }

                        Button("Copy concierge email") {
                            AppHaptics.light()
                            vm.copySupportEmail()
                        }
                        .font(AppTypography.caption(14, weight: .semibold))
                        .foregroundStyle(AppColors.silver)
                    }
                    .padding(22)
                }
            }
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.large)
            .confirmationDialog("Sign out?", isPresented: $vm.showSignOutConfirm, titleVisibility: .visible) {
                Button("Sign out", role: .destructive) {
                    auth.clearLocalSession()
                    router.signOut()
                }
                Button("Cancel", role: .cancel) {}
            }
        }
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text.uppercased())
            .font(AppTypography.caption(11, weight: .bold))
            .foregroundStyle(AppColors.textTertiary)
            .tracking(1.2)
    }

    private func row(_ k: String, _ v: String) -> some View {
        HStack {
            Text(k)
                .font(AppTypography.body(15, weight: .medium))
                .foregroundStyle(AppColors.textSecondary)
            Spacer()
            Text(v)
                .font(AppTypography.body(15, weight: .semibold))
                .foregroundStyle(AppColors.textPrimary)
                .multilineTextAlignment(.trailing)
        }
    }
}
