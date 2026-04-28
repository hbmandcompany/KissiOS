import SwiftUI
import PhotosUI
import UniformTypeIdentifiers

struct PhotoUploadView: View {
    @ObservedObject var vm: CreationViewModel
    @State private var isDropTargeted = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("Source light")
                    .font(AppTypography.title(26, weight: .semibold))
                    .foregroundStyle(AppColors.textPrimary)
                Text("Choose up to eight references, or drag images onto the drop zone (iPad & Mac). Mock pipeline uses counts only — production will stream pixels securely.")
                    .font(AppTypography.body(15))
                    .foregroundStyle(AppColors.textSecondary)

                dropZone

                styleSection
                contextSection

                if let err = vm.errorMessage {
                    Text(err)
                        .font(AppTypography.caption(14, weight: .medium))
                        .foregroundStyle(AppColors.crimsonGlow)
                }

                KPrimaryButton(title: "Begin synthesis") {
                    Task {
                        AppHaptics.medium()
                        await vm.startGeneration()
                    }
                }
                .disabled(!vm.hasReferences)
                .opacity(vm.hasReferences ? 1 : 0.45)
            }
            .padding(22)
        }
        .onChange(of: vm.selectedItems.count) { _, _ in
            vm.clampDroppedAfterPickerChange()
        }
    }

    private var dropZone: some View {
        PhotosPicker(
            selection: $vm.selectedItems,
            maxSelectionCount: 8,
            matching: .images,
            photoLibrary: .shared()
        ) {
            ZStack {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(isDropTargeted ? 0.32 : 0.14),
                                AppColors.crimson.opacity(isDropTargeted ? 0.45 : 0.25)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        style: StrokeStyle(lineWidth: isDropTargeted ? 1.6 : 1.2, dash: [10, 8])
                    )
                    .background {
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .fill(AppColors.graphite.opacity(isDropTargeted ? 0.78 : 0.65))
                    }
                    .frame(height: 220)

                VStack(spacing: 12) {
                    Image(systemName: "square.stack.3d.up.fill")
                        .font(.system(size: 36, weight: .thin))
                        .foregroundStyle(AppColors.silver)
                    Text(referenceHeadline)
                        .font(AppTypography.headline(17, weight: .semibold))
                        .foregroundStyle(AppColors.textPrimary)
                    Text(isDropTargeted ? "Release to add references" : "Tap to pick from Photos · Drag images here")
                        .font(AppTypography.caption(13, weight: .medium))
                        .foregroundStyle(AppColors.textTertiary)
                        .multilineTextAlignment(.center)
                }
                .padding(22)
            }
        }
        .buttonStyle(.plain)
        .onDrop(of: [.image], isTargeted: $isDropTargeted) { providers in
            handleImageProviders(providers)
        }
    }

    private var referenceHeadline: String {
        let n = vm.combinedReferenceCount
        if n == 0 { return "No references yet" }
        return "\(n) reference\(n == 1 ? "" : "s")"
    }

    private func handleImageProviders(_ providers: [NSItemProvider]) -> Bool {
        guard !providers.isEmpty else { return false }
        Task {
            var loaded = 0
            for provider in providers {
                if await loadImageSuccess(from: provider) {
                    loaded += 1
                }
            }
            await MainActor.run {
                if loaded > 0 {
                    AppHaptics.success()
                    vm.registerDroppedImages(loaded)
                }
            }
        }
        return true
    }

    private func loadImageSuccess(from provider: NSItemProvider) async -> Bool {
        await withCheckedContinuation { continuation in
            guard provider.canLoadObject(ofClass: UIImage.self) else {
                continuation.resume(returning: false)
                return
            }
            provider.loadObject(ofClass: UIImage.self) { object, _ in
                continuation.resume(returning: object is UIImage)
            }
        }
    }

    private var styleSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Style direction")
                .font(AppTypography.headline(18, weight: .semibold))
                .foregroundStyle(AppColors.textPrimary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(KissStyle.allCases) { style in
                        let selected = vm.selectedStyle == style
                        Button {
                            AppHaptics.selection()
                            vm.selectedStyle = style
                        } label: {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(style.rawValue)
                                    .font(AppTypography.caption(14, weight: .semibold))
                                    .foregroundStyle(AppColors.textPrimary)
                                Text(style.blurb)
                                    .font(AppTypography.caption(11, weight: .medium))
                                    .foregroundStyle(AppColors.textTertiary)
                                    .lineLimit(2)
                            }
                            .padding(14)
                            .frame(width: 220, alignment: .leading)
                            .background {
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(selected ? AppColors.crimson.opacity(0.22) : AppColors.slate.opacity(0.55))
                                    .overlay {
                                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                                            .stroke(selected ? AppColors.crimson.opacity(0.65) : Color.white.opacity(0.08), lineWidth: 1)
                                    }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var contextSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Optimize for")
                .font(AppTypography.headline(18, weight: .semibold))
                .foregroundStyle(AppColors.textPrimary)

            VStack(spacing: 10) {
                ForEach(ProfileContext.allCases) { ctx in
                    let selected = vm.selectedContext == ctx
                    Button {
                        AppHaptics.selection()
                        vm.selectedContext = ctx
                    } label: {
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: selected ? "largecircle.fill.circle" : "circle")
                                .foregroundStyle(selected ? AppColors.crimsonGlow : AppColors.textTertiary)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(ctx.rawValue)
                                    .font(AppTypography.body(16, weight: .semibold))
                                    .foregroundStyle(AppColors.textPrimary)
                                Text(ctx.subtitle)
                                    .font(AppTypography.caption(13, weight: .medium))
                                    .foregroundStyle(AppColors.textSecondary)
                            }
                            Spacer()
                        }
                        .padding(14)
                        .background {
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(selected ? AppColors.graphite : AppColors.slate.opacity(0.45))
                                .overlay {
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .stroke(Color.white.opacity(0.08), lineWidth: 1)
                                }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}
