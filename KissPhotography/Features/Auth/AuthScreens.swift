import SwiftUI
import AuthenticationServices

struct LoginView: View {
    @EnvironmentObject private var router: AppRouter
    @EnvironmentObject private var auth: AuthRepository

    @StateObject private var vm = AuthViewModel()
    @State private var showSignUp = false
    @State private var showForgot = false

    var body: some View {
        NavigationStack {
            ZStack {
                AppColors.gradientLuxuryBackground.ignoresSafeArea()
                KParticleBackground().opacity(0.4).ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Welcome back")
                                .font(AppTypography.title(32, weight: .semibold))
                                .foregroundStyle(AppColors.textPrimary)
                            Text("Sign in to continue sculpting your presence.")
                                .font(AppTypography.body(16))
                                .foregroundStyle(AppColors.textSecondary)
                        }
                        .padding(.top, 8)

                        KGlowCard {
                            VStack(spacing: 16) {
                                KLabeledField(title: "Email", text: $vm.email, isSecure: false, keyboard: .emailAddress)
                                KLabeledField(title: "Password", text: $vm.password, isSecure: true, keyboard: .default)

                                if let err = vm.errorMessage {
                                    Text(err)
                                        .font(AppTypography.caption(13, weight: .medium))
                                        .foregroundStyle(AppColors.crimsonGlow)
                                        .fixedSize(horizontal: false, vertical: true)
                                }

                                KPrimaryButton(title: "Sign in", isLoading: vm.isLoading) {
                                    Task {
                                        await vm.login(auth: auth)
                                        if auth.currentUser != nil {
                                            AppHaptics.success()
                                            router.signedInSuccess()
                                        }
                                    }
                                }

                                Button("Forgot password?") {
                                    AppHaptics.selection()
                                    showForgot = true
                                }
                                .font(AppTypography.caption(14, weight: .semibold))
                                .foregroundStyle(AppColors.silver)
                                .frame(maxWidth: .infinity, alignment: .center)

                                HStack {
                                    Rectangle().fill(Color.white.opacity(0.08)).frame(height: 1)
                                    Text("or")
                                        .font(AppTypography.caption(12, weight: .semibold))
                                        .foregroundStyle(AppColors.textTertiary)
                                    Rectangle().fill(Color.white.opacity(0.08)).frame(height: 1)
                                }
                                .padding(.vertical, 4)

                                SignInWithAppleButton(.signIn) { request in
                                    request.requestedScopes = [.fullName, .email]
                                } onCompletion: { result in
                                    switch result {
                                    case .success(let authorization):
                                        if let credential = authorization.credential as? ASAuthorizationAppleIDCredential {
                                            Task {
                                                await vm.handleApple(credential: credential, auth: auth)
                                                if auth.currentUser != nil {
                                                    AppHaptics.success()
                                                    router.signedInSuccess()
                                                }
                                            }
                                        }
                                    case .failure(let error):
                                        vm.errorMessage = error.localizedDescription
                                    }
                                }
                                .signInWithAppleButtonStyle(.whiteOutline)
                                .frame(height: 52)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .overlay {
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .stroke(Color.white.opacity(0.12), lineWidth: 1)
                                }

                                HStack(spacing: 6) {
                                    Text("New here?")
                                        .foregroundStyle(AppColors.textSecondary)
                                    Button("Create account") {
                                        AppHaptics.light()
                                        showSignUp = true
                                    }
                                    .font(AppTypography.body(15, weight: .semibold))
                                    .foregroundStyle(AppColors.crimsonGlow)
                                }
                                .font(AppTypography.body(15))
                                .padding(.top, 4)
                            }
                        }
                    }
                    .padding(22)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    HStack(spacing: 0) {
                        Text("Kiss").font(AppTypography.headline(16, weight: .bold)).foregroundStyle(AppColors.textPrimary)
                        Text(".photography")
                            .font(AppTypography.headline(16, weight: .regular))
                            .foregroundStyle(AppColors.textSecondary)
                    }
                }
            }
            .sheet(isPresented: $showSignUp) {
                SignUpView()
                    .environmentObject(auth)
                    .environmentObject(router)
            }
            .sheet(isPresented: $showForgot) {
                ForgotPasswordView()
                    .environmentObject(auth)
            }
        }
    }
}

struct SignUpView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var router: AppRouter
    @EnvironmentObject private var auth: AuthRepository

    @StateObject private var vm = AuthViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                AppColors.voidBlack.ignoresSafeArea()
                KParticleBackground().opacity(0.25).ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        Text("Create your Kiss key")
                            .font(AppTypography.title(28, weight: .semibold))
                            .foregroundStyle(AppColors.textPrimary)

                        KGlowCard {
                            VStack(spacing: 14) {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("DISPLAY NAME")
                                        .font(AppTypography.caption(11, weight: .semibold))
                                        .foregroundStyle(AppColors.textTertiary)
                                        .tracking(1.2)
                                    TextField("", text: $vm.name)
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
                                        .textContentType(.name)
                                }

                                KLabeledField(title: "Email", text: $vm.email, isSecure: false, keyboard: .emailAddress)
                                KLabeledField(title: "Password", text: $vm.password, isSecure: true, keyboard: .default)

                                if let err = vm.errorMessage {
                                    Text(err)
                                        .font(AppTypography.caption(13, weight: .medium))
                                        .foregroundStyle(AppColors.crimsonGlow)
                                }

                                KPrimaryButton(title: "Sign up", isLoading: vm.isLoading) {
                                    Task {
                                        await vm.signUp(auth: auth)
                                        if auth.currentUser != nil {
                                            AppHaptics.success()
                                            dismiss()
                                            router.signedInSuccess()
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .padding(22)
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                        .foregroundStyle(AppColors.silver)
                }
            }
        }
    }
}

struct ForgotPasswordView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var auth: AuthRepository
    @StateObject private var vm = AuthViewModel()
    @State private var sent = false

    var body: some View {
        NavigationStack {
            ZStack {
                AppColors.voidBlack.ignoresSafeArea()
                VStack(alignment: .leading, spacing: 16) {
                    Text("Reset access")
                        .font(AppTypography.title(26, weight: .semibold))
                        .foregroundStyle(AppColors.textPrimary)
                    Text("We’ll email a secure link (mock). Use any non-empty email.")
                        .font(AppTypography.body(15))
                        .foregroundStyle(AppColors.textSecondary)

                    KLabeledField(title: "Email", text: $vm.resetEmail, isSecure: false, keyboard: .emailAddress)

                    if sent {
                        Text("If that email exists in Kiss, you’ll receive next steps.")
                            .font(AppTypography.caption(14, weight: .medium))
                            .foregroundStyle(AppColors.silver)
                    }

                    if let err = vm.errorMessage {
                        Text(err)
                            .font(AppTypography.caption(13, weight: .medium))
                            .foregroundStyle(AppColors.crimsonGlow)
                    }

                    KPrimaryButton(title: sent ? "Done" : "Send link", isLoading: vm.isLoading) {
                        Task {
                            if sent {
                                dismiss()
                                return
                            }
                            await vm.reset(auth: auth)
                            if vm.errorMessage == nil {
                                AppHaptics.success()
                                sent = true
                            }
                        }
                    }
                }
                .padding(22)
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                        .foregroundStyle(AppColors.silver)
                }
            }
        }
    }
}
