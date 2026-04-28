import SwiftUI

struct PhotoCreationFlowView: View {
    let resumeSessionID: UUID?

    @EnvironmentObject private var kiss: KissRepository
    @EnvironmentObject private var auth: AuthRepository
    @EnvironmentObject private var router: AppRouter
    @Environment(\.dismiss) private var dismiss

    @StateObject private var vm = CreationViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                AppColors.voidBlack.ignoresSafeArea()
                KParticleBackground().opacity(0.2).ignoresSafeArea()

                Group {
                    switch vm.step {
                    case .upload:
                        PhotoUploadView(vm: vm)
                    case .processing:
                        if let id = vm.sessionID {
                            ProcessingView(sessionID: id)
                        } else {
                            ProgressView().tint(AppColors.crimsonGlow)
                        }
                    case .candidates:
                        if let id = vm.sessionID {
                            CandidateSelectionView(sessionID: id, vm: vm)
                        }
                    case .ranking:
                        if let id = vm.sessionID {
                            RankingView(sessionID: id) {
                                router.pendingRankingSessionID = nil
                                dismiss()
                            }
                        }
                    }
                }
            }
            .navigationTitle(navTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        AppHaptics.light()
                        router.pendingRankingSessionID = nil
                        dismiss()
                    }
                    .foregroundStyle(AppColors.silver)
                }
            }
        }
        .onAppear {
            vm.configure(kiss: kiss, auth: auth, resume: resumeSessionID)
        }
        .onChange(of: kiss.sessions) { _, _ in
            vm.syncProcessingIfNeeded(with: kiss)
        }
    }

    private var navTitle: String {
        switch vm.step {
        case .upload: return "New Kiss"
        case .processing: return "Synthesis"
        case .candidates: return "Candidates"
        case .ranking: return "Final ranking"
        }
    }
}
