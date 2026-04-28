import SwiftUI

struct ProcessingView: View {
    @EnvironmentObject private var kiss: KissRepository
    let sessionID: UUID

    var body: some View {
        let session = kiss.session(id: sessionID)

        VStack(spacing: 26) {
            Spacer(minLength: 20)

            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.08), lineWidth: 10)
                    .frame(width: 140, height: 140)
                Circle()
                    .trim(from: 0, to: progressValue(for: session))
                    .stroke(
                        AppColors.gradientCrimson,
                        style: StrokeStyle(lineWidth: 10, lineCap: .round)
                    )
                    .frame(width: 140, height: 140)
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 0.35), value: progressValue(for: session))

                Image(systemName: "wand.and.stars")
                    .font(.system(size: 38, weight: .thin))
                    .foregroundStyle(AppColors.silver)
                    .symbolRenderingMode(.hierarchical)
            }

            VStack(spacing: 10) {
                Text(message(for: session))
                    .font(AppTypography.title(24, weight: .semibold))
                    .foregroundStyle(AppColors.textPrimary)
                    .multilineTextAlignment(.center)

                Text("Kiss mock pipeline — connect FLUX inference + identity embedding here.")
                    .font(AppTypography.body(15))
                    .foregroundStyle(AppColors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 12)
            }

            Spacer(minLength: 20)
        }
        .padding(22)
    }

    private func progressValue(for session: KissSession?) -> CGFloat {
        guard let session else { return 0.05 }
        if case .processing(let p, _) = session.status {
            return CGFloat(p)
        }
        return 1
    }

    private func message(for session: KissSession?) -> String {
        guard let session else { return "Preparing…" }
        if case .processing(_, let msg) = session.status {
            return msg
        }
        return "Finalizing…"
    }
}
