import SwiftUI

struct CandidateSelectionView: View {
    @EnvironmentObject private var kiss: KissRepository
    let sessionID: UUID
    @ObservedObject var vm: CreationViewModel

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        let session = kiss.session(id: sessionID)
        let candidates = session?.candidates ?? []

        VStack(spacing: 16) {
            Text("Curate the field")
                .font(AppTypography.title(22, weight: .semibold))
                .foregroundStyle(AppColors.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)

            Text("Heart keepers, reject misfires. Swipe the carousel for a closer pass — then refine in the grid.")
                .font(AppTypography.body(15))
                .foregroundStyle(AppColors.textSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)

            if !candidates.isEmpty {
                TabView {
                    ForEach(candidates) { candidate in
                        carouselCard(candidate)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .automatic))
                .frame(height: 320)
            }

            ScrollView {
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(candidates) { candidate in
                        candidateCell(candidate)
                    }
                }
                .padding(.bottom, 12)
            }

            KPrimaryButton(title: "Continue to ranking") {
                AppHaptics.success()
                vm.goToRanking()
            }
        }
        .padding(22)
    }

    @ViewBuilder
    private func carouselCard(_ candidate: KissCandidate) -> some View {
        ZStack(alignment: .bottomLeading) {
            KCandidateImage(url: candidate.imageURL)
                .frame(maxWidth: .infinity)
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .stroke(Color.white.opacity(0.12), lineWidth: 1)
                }
                .opacity(candidate.isRejected ? 0.4 : 1)

            LinearGradient(
                colors: [Color.black.opacity(0.0), Color.black.opacity(0.72)],
                startPoint: .center,
                endPoint: .bottom
            )
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))

            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Match \(candidate.identityMatchPercent)%")
                        .font(AppTypography.caption(12, weight: .bold))
                        .foregroundStyle(AppColors.textPrimary)
                    Text(candidate.rankReason)
                        .font(AppTypography.caption(11, weight: .medium))
                        .foregroundStyle(AppColors.textSecondary)
                        .lineLimit(2)
                }
                Spacer()
                HStack(spacing: 8) {
                    Button {
                        AppHaptics.light()
                        vm.toggleFavorite(candidateID: candidate.id)
                    } label: {
                        Image(systemName: candidate.isFavorite ? "heart.fill" : "heart")
                            .foregroundStyle(candidate.isFavorite ? AppColors.crimsonGlow : AppColors.textPrimary)
                            .padding(10)
                            .background(.ultraThinMaterial, in: Circle())
                    }
                    Button {
                        AppHaptics.light()
                        vm.reject(candidateID: candidate.id)
                    } label: {
                        Image(systemName: candidate.isRejected ? "arrow.uturn.backward" : "xmark")
                            .foregroundStyle(AppColors.textPrimary)
                            .padding(10)
                            .background(.ultraThinMaterial, in: Circle())
                    }
                }
            }
            .padding(16)
        }
        .padding(.horizontal, 4)
    }

    @ViewBuilder
    private func candidateCell(_ candidate: KissCandidate) -> some View {
        ZStack(alignment: .topTrailing) {
            KCandidateImage(url: candidate.imageURL)
                .frame(height: 220)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                }
                .opacity(candidate.isRejected ? 0.35 : 1)

            HStack(spacing: 8) {
                Button {
                    AppHaptics.light()
                    vm.toggleFavorite(candidateID: candidate.id)
                } label: {
                    Image(systemName: candidate.isFavorite ? "heart.fill" : "heart")
                        .foregroundStyle(candidate.isFavorite ? AppColors.crimsonGlow : AppColors.textPrimary)
                        .padding(10)
                        .background(.ultraThinMaterial, in: Circle())
                }

                Button {
                    AppHaptics.light()
                    vm.reject(candidateID: candidate.id)
                } label: {
                    Image(systemName: candidate.isRejected ? "arrow.uturn.backward" : "xmark")
                        .foregroundStyle(AppColors.textPrimary)
                        .padding(10)
                        .background(.ultraThinMaterial, in: Circle())
                }
            }
            .padding(10)
        }
    }
}
