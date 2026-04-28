import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var router: AppRouter
    @EnvironmentObject private var auth: AuthRepository
    @EnvironmentObject private var kiss: KissRepository

    @StateObject private var vm = HomeViewModel()
    @State private var showCommandPalette = false

    var body: some View {
        NavigationStack {
            ZStack {
                AppColors.voidBlack.ignoresSafeArea()
                KParticleBackground().opacity(0.22).ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        header

                        statsRow

                        KPrimaryButton(title: "Create New Kiss") {
                            AppHaptics.medium()
                            router.showCreationFlow = true
                        }

                        Text("Your Recent Kisses")
                            .font(AppTypography.title(22, weight: .semibold))
                            .foregroundStyle(AppColors.textPrimary)
                            .padding(.top, 8)

                        if vm.recentSessions.isEmpty {
                            emptyRecent
                        } else {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 14) {
                                    ForEach(vm.recentSessions) { session in
                                        RecentKissCard(session: session) {
                                            AppHaptics.selection()
                                            if case .completed = session.status {
                                                router.selectedTab = .gallery
                                            } else {
                                                router.openRanking(for: session.id)
                                                router.showCreationFlow = true
                                            }
                                        }
                                    }
                                }
                                .padding(.vertical, 4)
                            }
                        }
                    }
                    .padding(22)
                    .padding(.bottom, 28)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    VStack(spacing: 2) {
                        HStack(spacing: 0) {
                            Text("Kiss").font(AppTypography.headline(16, weight: .bold))
                            Text(".photography").font(AppTypography.headline(16, weight: .regular))
                        }
                        .foregroundStyle(AppColors.textPrimary)
                        Text("Your best self, predicted.")
                            .font(AppTypography.caption(11, weight: .medium))
                            .foregroundStyle(AppColors.textTertiary)
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        AppHaptics.light()
                        showCommandPalette = true
                    } label: {
                        Image(systemName: "command")
                            .foregroundStyle(AppColors.silver)
                    }
                    .accessibilityLabel("Command palette")
                }
            }
            .onAppear { vm.refresh(kiss: kiss) }
            .onChange(of: kiss.sessions) { _, _ in
                vm.refresh(kiss: kiss)
            }
            .sheet(isPresented: $showCommandPalette) {
                CommandPaletteView(isPresented: $showCommandPalette)
                    .environmentObject(router)
                    .environmentObject(kiss)
            }
            .background {
                Button {
                    showCommandPalette = true
                } label: {
                    Color.clear.frame(width: 1, height: 1)
                }
                .keyboardShortcut("k", modifiers: .command)
                .accessibilityLabel("Open command palette")
                .accessibilityHint("Keyboard shortcut Command K")
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(greeting)
                .font(AppTypography.display(34, weight: .medium))
                .foregroundStyle(AppColors.textPrimary)

            Text("Tonight, we sculpt signal from noise.")
                .font(AppTypography.body(16))
                .foregroundStyle(AppColors.textSecondary)
        }
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        let name = auth.currentUser?.displayName ?? "Creator"
        switch hour {
        case 5..<12: return "Good morning,\n\(name)."
        case 12..<17: return "Good afternoon,\n\(name)."
        case 17..<22: return "Good evening,\n\(name)."
        default: return "Welcome back,\n\(name)."
        }
    }

    private var statsRow: some View {
        HStack(spacing: 12) {
            statPill(
                title: "Generated",
                value: "\(auth.currentUser?.photosGenerated ?? 0)",
                subtitle: "photos"
            )
            statPill(
                title: "Profile score",
                value: "\(auth.currentUser?.profileScore ?? 0)",
                subtitle: "/100"
            )
            statPill(
                title: "Credits",
                value: "\(auth.currentUser?.creditsRemaining ?? 0)",
                subtitle: "left"
            )
        }
    }

    private func statPill(title: String, value: String, subtitle: String) -> some View {
        KGlowCard {
            VStack(alignment: .leading, spacing: 6) {
                Text(title.uppercased())
                    .font(AppTypography.caption(10, weight: .bold))
                    .foregroundStyle(AppColors.textTertiary)
                    .tracking(1.1)
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(value)
                        .font(AppTypography.title(22, weight: .bold))
                        .foregroundStyle(AppColors.textPrimary)
                    Text(subtitle)
                        .font(AppTypography.caption(12, weight: .medium))
                        .foregroundStyle(AppColors.textSecondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity)
    }

    private var emptyRecent: some View {
        KGlowCard {
            VStack(alignment: .leading, spacing: 10) {
                Text("No kisses yet")
                    .font(AppTypography.headline(18, weight: .semibold))
                    .foregroundStyle(AppColors.textPrimary)
                Text("Your first generation will appear here — cinematic, ranked, and ready to deploy.")
                    .font(AppTypography.body(15))
                    .foregroundStyle(AppColors.textSecondary)
            }
        }
    }
}

private struct RecentKissCard: View {
    let session: KissSession
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 10) {
                ZStack(alignment: .bottomLeading) {
                    if let first = session.candidates.first {
                        KCandidateImage(url: first.imageURL)
                            .frame(width: 220, height: 280)
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                            .overlay {
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
                            }
                    } else {
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(AppColors.slate)
                            .frame(width: 220, height: 280)
                    }

                    Text(statusLabel)
                        .font(AppTypography.caption(11, weight: .bold))
                        .foregroundStyle(AppColors.textPrimary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(.ultraThinMaterial, in: Capsule())
                        .padding(12)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(session.style.rawValue)
                        .font(AppTypography.headline(16, weight: .semibold))
                        .foregroundStyle(AppColors.textPrimary)
                    Text(session.context.rawValue)
                        .font(AppTypography.caption(13, weight: .medium))
                        .foregroundStyle(AppColors.textSecondary)
                }
            }
        }
        .buttonStyle(.plain)
    }

    private var statusLabel: String {
        switch session.status {
        case .draft: return "Draft"
        case .processing: return "Processing"
        case .selecting: return "Selecting"
        case .ranking: return "Ranking"
        case .completed: return "Completed"
        }
    }
}
