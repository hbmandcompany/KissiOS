import SwiftUI

// MARK: - Primary button

struct KPrimaryButton: View {
    let title: String
    var style: Style = .crimson
    var isLoading: Bool = false
    let action: () -> Void

    enum Style {
        case crimson
        case ghost
    }

    var body: some View {
        Button(action: {
            AppHaptics.light()
            action()
        }) {
            ZStack {
                if isLoading {
                    ProgressView()
                        .tint(AppColors.textPrimary)
                } else {
                    Text(title)
                        .font(AppTypography.headline(17, weight: .semibold))
                        .foregroundStyle(AppColors.textPrimary)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background {
                if style == .crimson {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(AppColors.gradientCrimson)
                        .overlay {
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(Color.white.opacity(0.12), lineWidth: 1)
                        }
                        .shadow(color: AppColors.crimson.opacity(0.35), radius: 18, y: 8)
                } else {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.white.opacity(0.18), lineWidth: 1)
                        .background {
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(Color.white.opacity(0.04))
                        }
                }
            }
        }
        .buttonStyle(.plain)
        .disabled(isLoading)
    }
}

// MARK: - Glass card

struct KGlowCard<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(16)
            .background {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(AppColors.graphite.opacity(0.92))
                    .overlay {
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .stroke(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(0.22),
                                        Color.white.opacity(0.06),
                                        AppColors.crimson.opacity(0.15)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    }
                    .shadow(color: Color.black.opacity(0.45), radius: 24, y: 14)
            }
    }
}

// MARK: - Skeleton

struct KSkeleton: View {
    @State private var phase: CGFloat = 0

    var body: some View {
        RoundedRectangle(cornerRadius: 14, style: .continuous)
            .fill(AppColors.steel.opacity(0.35))
            .overlay {
                LinearGradient(
                    colors: [
                        Color.white.opacity(0.0),
                        Color.white.opacity(0.08),
                        Color.white.opacity(0.0)
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .offset(x: phase)
                .mask { RoundedRectangle(cornerRadius: 14, style: .continuous) }
            }
            .onAppear {
                withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: false)) {
                    phase = 240
                }
            }
    }
}

// MARK: - Particle / mist background

struct KParticleBackground: View {
    @State private var t: Double = 0

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: false)) { timeline in
            Canvas { context, size in
                let time = timeline.date.timeIntervalSinceReferenceDate
                let count = 38
                for i in 0..<count {
                    let u = Double(i) / Double(count)
                    let x = size.width * (0.08 + 0.84 * (0.5 + 0.5 * sin(u * 6.2 + time * 0.35)))
                    let y = size.height * (0.12 + 0.76 * (0.5 + 0.5 * cos(u * 4.1 + time * 0.28)))
                    let r = 1.2 + 2.2 * (0.5 + 0.5 * sin(u * 10 + time))
                    var circle = Path(ellipseIn: CGRect(x: x, y: y, width: r, height: r))
                    context.fill(
                        circle,
                        with: .color(Color.white.opacity(0.035 + 0.05 * u))
                    )
                }
            }
            .blur(radius: 0.6)
        }
        .onAppear { t = 1 }
    }
}

// MARK: - Luxury text field

struct KLabeledField: View {
    let title: String
    @Binding var text: String
    var isSecure: Bool = false
    var keyboard: KeyboardType = .emailAddress

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title.uppercased())
                .font(AppTypography.caption(11, weight: .semibold))
                .foregroundStyle(AppColors.textTertiary)
                .tracking(1.2)

            Group {
                if isSecure {
                    SecureField("", text: $text)
                        .textContentType(.password)
                        .keyboardType(keyboard)
                } else {
                    TextField("", text: $text)
                        .textInputAutocapitalization(.never)
                        .keyboardType(keyboard)
                        .textContentType(.emailAddress)
                }
            }
            .font(AppTypography.body(16, weight: .medium))
            .foregroundStyle(AppColors.textPrimary)
            .padding(14)
            .background {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(AppColors.slate.opacity(0.65))
                    .overlay {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(Color.white.opacity(0.08), lineWidth: 1)
                    }
            }
        }
    }
}

// MARK: - Async image placeholder

struct KCandidateImage: View {
    let url: URL

    var body: some View {
        AsyncImage(url: url) { phase in
            switch phase {
            case .empty:
                KSkeleton()
            case .success(let image):
                image
                    .resizable()
                    .scaledToFill()
            case .failure:
                ZStack {
                    AppColors.steel
                    Image(systemName: "photo")
                        .foregroundStyle(AppColors.textTertiary)
                }
            @unknown default:
                KSkeleton()
            }
        }
    }
}
