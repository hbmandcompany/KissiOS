import SwiftUI
import UIKit

struct GalleryView: View {
    @EnvironmentObject private var router: AppRouter
    @EnvironmentObject private var kiss: KissRepository

    @StateObject private var vm = GalleryViewModel()
    @State private var selected: KissSession?

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                AppColors.voidBlack.ignoresSafeArea()
                KParticleBackground().opacity(0.18).ignoresSafeArea()

                ScrollView {
                    if vm.completed.isEmpty {
                        empty
                    } else {
                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(vm.completed) { session in
                                masonryTile(session)
                            }
                        }
                        .padding(22)
                    }
                }
            }
            .navigationTitle("My Kisses")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        AppHaptics.light()
                        router.showCreationFlow = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .foregroundStyle(AppColors.crimsonGlow)
                    }
                }
            }
            .onAppear { vm.refresh(kiss: kiss) }
            .onChange(of: kiss.sessions) { _, _ in
                vm.refresh(kiss: kiss)
            }
            .sheet(item: $selected) { session in
                GalleryDetailSheet(session: session)
            }
        }
    }

    private var empty: some View {
        VStack(spacing: 16) {
            Spacer(minLength: 80)
            Image(systemName: "square.stack.3d.forward.dottedline")
                .font(.system(size: 42, weight: .thin))
                .foregroundStyle(AppColors.silver)
            Text("No packs yet")
                .font(AppTypography.title(22, weight: .semibold))
                .foregroundStyle(AppColors.textPrimary)
            Text("Complete a Kiss run to build your archive — every set stays in this vault.")
                .font(AppTypography.body(15))
                .foregroundStyle(AppColors.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            KPrimaryButton(title: "Start a Kiss") {
                router.showCreationFlow = true
            }
            .padding(.horizontal, 32)
            Spacer()
        }
    }

    private func masonryTile(_ session: KissSession) -> some View {
        let h: CGFloat = [180, 220, 260][abs(session.id.hashValue % 3)]
        return Button {
            AppHaptics.light()
            selected = session
        } label: {
            ZStack(alignment: .bottomLeading) {
                if let first = session.candidates.first {
                    KCandidateImage(url: first.imageURL)
                        .frame(height: h)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .stroke(Color.white.opacity(0.1), lineWidth: 1)
                        }
                }

                LinearGradient(
                    colors: [Color.black.opacity(0.0), Color.black.opacity(0.75)],
                    startPoint: .center,
                    endPoint: .bottom
                )
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                VStack(alignment: .leading, spacing: 4) {
                    Text(session.style.rawValue)
                        .font(AppTypography.caption(14, weight: .semibold))
                        .foregroundStyle(AppColors.textPrimary)
                    Text(session.createdAt.formatted(date: .abbreviated, time: .omitted))
                        .font(AppTypography.caption(11, weight: .medium))
                        .foregroundStyle(AppColors.textSecondary)
                }
                .padding(12)
            }
        }
        .buttonStyle(.plain)
    }
}

private struct GalleryDetailSheet: View {
    let session: KissSession
    @Environment(\.dismiss) private var dismiss
    @State private var showShare = false
    @State private var isSavingPack = false
    @State private var saveNotice: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("\(session.candidates.count) renders · \(session.context.rawValue)")
                        .font(AppTypography.caption(13, weight: .semibold))
                        .foregroundStyle(AppColors.textSecondary)

                    if let saveNotice {
                        Text(saveNotice)
                            .font(AppTypography.caption(13, weight: .medium))
                            .foregroundStyle(AppColors.silver)
                    }

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                        ForEach(session.candidates) { c in
                            KCandidateImage(url: c.imageURL)
                                .frame(height: 200)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                    }

                    HStack(spacing: 12) {
                        KPrimaryButton(title: "Save pack to Photos", isLoading: isSavingPack) {
                            Task { await savePackToLibrary() }
                        }
                        KPrimaryButton(title: "Share", style: .ghost) {
                            AppHaptics.light()
                            showShare = true
                        }
                    }
                }
                .padding(22)
            }
            .background(AppColors.voidBlack)
            .navigationTitle("Kiss pack")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                        .foregroundStyle(AppColors.silver)
                }
            }
            .sheet(isPresented: $showShare) {
                ActivityView(activityItems: shareActivityItems)
            }
        }
    }

    private var shareActivityItems: [Any] {
        let urls = session.candidates.map(\.imageURL)
        var items: [Any] = ["Kiss.photography — curated set (\(urls.count) images)"]
        items.append(contentsOf: urls)
        return items
    }

    private func savePackToLibrary() async {
        guard !isSavingPack else { return }
        isSavingPack = true
        saveNotice = nil
        defer { isSavingPack = false }

        let urls = session.candidates.map(\.imageURL)
        guard !urls.isEmpty else {
            saveNotice = "No images in this pack."
            return
        }

        do {
            let n = try await PhotoLibrarySaver.savePack(from: urls)
            AppHaptics.success()
            saveNotice = "Saved \(n) image\(n == 1 ? "" : "s") to your library."
        } catch {
            AppHaptics.medium()
            saveNotice = error.localizedDescription
        }
    }
}

private struct ActivityView: UIViewControllerRepresentable {
    let activityItems: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
