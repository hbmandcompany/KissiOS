import SwiftUI

struct RankingView: View {
    @EnvironmentObject private var kiss: KissRepository
    let sessionID: UUID
    let onDone: () -> Void

    @StateObject private var vm = RankingViewModel()
    @State private var context: ProfileContext = .dating
    @State private var showDetail = false
    @State private var editMode: EditMode = .active

    var body: some View {
        Group {
            if let session = kiss.session(id: sessionID) {
                rankingContent(session: session)
            } else {
                Text("This Kiss session is no longer available.")
                    .font(AppTypography.body(16))
                    .foregroundStyle(AppColors.textSecondary)
                    .padding(22)
            }
        }
    }

    @ViewBuilder
    private func rankingContent(session: KissSession) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Final profile set")
                .font(AppTypography.title(24, weight: .semibold))
                .foregroundStyle(AppColors.textPrimary)

            Text("Drag to reorder. Context toggles rebalance mock scores — wire real ranking engine later.")
                .font(AppTypography.body(15))
                .foregroundStyle(AppColors.textSecondary)

            Picker("Context", selection: $context) {
                ForEach(ProfileContext.allCases) { ctx in
                    Text(ctx.rawValue).tag(ctx)
                }
            }
            .pickerStyle(.segmented)
            .onChange(of: context) { _, newValue in
                AppHaptics.selection()
                kiss.updateContext(sessionID: sessionID, context: newValue)
            }

            List {
                Section {
                    ForEach(vm.favoritesOrdered) { candidate in
                        Button {
                            AppHaptics.light()
                            vm.selected = candidate
                            showDetail = true
                        } label: {
                            HStack(spacing: 14) {
                                KCandidateImage(url: candidate.imageURL)
                                    .frame(width: 64, height: 80)
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                                VStack(alignment: .leading, spacing: 6) {
                                    Text("Aesthetic \(candidate.aestheticScore)")
                                        .font(AppTypography.caption(13, weight: .semibold))
                                        .foregroundStyle(AppColors.textSecondary)
                                    Text(candidate.rankReason)
                                        .font(AppTypography.caption(12, weight: .medium))
                                        .foregroundStyle(AppColors.textTertiary)
                                        .lineLimit(2)
                                }
                                Spacer()
                                Image(systemName: "line.3.horizontal")
                                    .foregroundStyle(AppColors.textTertiary)
                            }
                        }
                        .listRowBackground(AppColors.graphite.opacity(0.85))
                    }
                    .onMove { source, destination in
                        AppHaptics.selection()
                        vm.move(from: source, to: destination)
                    }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .environment(\.editMode, $editMode)

            KPrimaryButton(title: "Save Kiss pack") {
                let merged = vm.mergedOrdering(session: session)
                kiss.completeSession(sessionID: sessionID, orderedCandidates: merged)
                AppHaptics.success()
                onDone()
            }
        }
        .padding(22)
        .onAppear {
            context = session.context
            vm.load(from: session)
        }
        .onChange(of: kiss.sessions) { _, _ in
            if let refreshed = kiss.session(id: sessionID) {
                vm.load(from: refreshed)
            }
        }
        .sheet(isPresented: $showDetail) {
            if let c = vm.selected {
                RankingDetailSheet(candidate: c, context: session.context)
            }
        }
    }
}

private struct RankingDetailSheet: View {
    let candidate: KissCandidate
    let context: ProfileContext
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    KCandidateImage(url: candidate.imageURL)
                        .frame(height: 360)
                        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))

                    metricRow("Identity match", value: "\(candidate.identityMatchPercent)%")
                    metricRow("Aesthetic score", value: "\(candidate.aestheticScore)/100")
                    metricRow("Predicted engagement", value: "\(candidate.predictedEngagement)/100")

                    Text("Why this ranks high")
                        .font(AppTypography.headline(16, weight: .semibold))
                        .foregroundStyle(AppColors.textPrimary)
                    Text(candidate.rankReason)
                        .font(AppTypography.body(15))
                        .foregroundStyle(AppColors.textSecondary)

                    Text("Context: \(context.rawValue)")
                        .font(AppTypography.caption(13, weight: .medium))
                        .foregroundStyle(AppColors.textTertiary)
                }
                .padding(22)
            }
            .background(AppColors.voidBlack)
            .navigationTitle("Insight")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                        .foregroundStyle(AppColors.silver)
                }
            }
        }
    }

    private func metricRow(_ title: String, value: String) -> some View {
        KGlowCard {
            HStack {
                Text(title)
                    .font(AppTypography.body(15, weight: .medium))
                    .foregroundStyle(AppColors.textSecondary)
                Spacer()
                Text(value)
                    .font(AppTypography.headline(16, weight: .semibold))
                    .foregroundStyle(AppColors.textPrimary)
            }
        }
    }
}
