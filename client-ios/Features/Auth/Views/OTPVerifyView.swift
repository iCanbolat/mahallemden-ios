import SwiftUI

// MARK: - OTPVerifyView
// Displays six digit boxes backed by a hidden system text field.
// Auto-verifies as soon as all six digits are entered.
struct OTPVerifyView: View {
    let phoneNumber: String
    let onSuccess: () -> Void
    let onNewUser: (String) -> Void

    @Environment(RootCoordinator.self) private var coordinator
    @State private var viewModel: OTPVerifyViewModel

    init(phoneNumber: String, onSuccess: @escaping () -> Void, onNewUser: @escaping (String) -> Void) {
        self.phoneNumber = phoneNumber
        self.onSuccess = onSuccess
        self.onNewUser = onNewUser
        _viewModel = State(initialValue: OTPVerifyViewModel(phoneNumber: phoneNumber))
    }

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack {
                    Spacer(minLength: 0)

                    VStack(spacing: AppSpacing.xl) {

                        // ── Header ─────────────────────────────────────────────
                        VStack(spacing: AppSpacing.md) {
                            ZStack {
                                Circle()
                                    .fill(AppColors.primary.opacity(0.1))
                                    .frame(width: 80, height: 80)

                                Image(systemName: "lock.shield.fill")
                                    .font(.system(size: 36, weight: .light))
                                    .foregroundStyle(AppColors.primary)
                            }

                            Text("Doğrulama Kodu")
                                .font(AppTypography.headlineMD)
                                .foregroundStyle(AppColors.textPrimary)

                            VStack(spacing: 4) {
                                Text("Kodu şu numaraya gönderdik:")
                                    .font(AppTypography.bodyMD)
                                    .foregroundStyle(AppColors.textSecondary)

                                Text(phoneNumber)
                                    .font(AppTypography.bodyMD.weight(.semibold))
                                    .foregroundStyle(AppColors.textPrimary)
                            }
                        }

                        // ── OTP input ──────────────────────────────────────────
                        OTPInputView(code: $viewModel.otpCode)
                            .onChange(of: viewModel.otpCode) { _, newValue in
                                if Validators.isValidOTP(newValue, length: 6) {
                                    Task { await submitOTP() }
                                }
                            }

                        // ── Error message ──────────────────────────────────────
                        if let error = viewModel.errorMessage {
                            HStack(spacing: 6) {
                                Image(systemName: "exclamationmark.circle.fill")
                                    .font(.subheadline)
                                Text(error)
                                    .font(AppTypography.bodySM)
                            }
                            .foregroundStyle(AppColors.error)
                            .transition(.opacity.combined(with: .move(edge: .top)))
                        }

                        // ── Manual verify ──────────────────────────────────────
                        PrimaryButton("Doğrula", isLoading: viewModel.isLoading) {
                            Task { await submitOTP() }
                        }
                        .disabled(!viewModel.isOTPComplete || viewModel.isLoading)

                        // ── Resend ─────────────────────────────────────────────
                        Button {
                            Task {
                                await viewModel.resendOTP(authManager: coordinator.container.authManager)
                            }
                        } label: {
                            Text("Kodu tekrar gönder")
                                .font(AppTypography.bodyMD)
                                .foregroundStyle(AppColors.primary)
                        }
                        .disabled(viewModel.isLoading)
                    }

                    Spacer(minLength: 0)
                }
                .frame(minHeight: proxy.size.height)
                .padding(.horizontal, AppSpacing.screenPad)
            }
            .background(AppColors.background.ignoresSafeArea())
            .animation(.easeInOut(duration: 0.2), value: viewModel.errorMessage)
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    @MainActor
    private func submitOTP() async {
        let success = await viewModel.verify(authManager: coordinator.container.authManager)
        if success { onSuccess() }
    }
}

#Preview {
    PreviewContainer {
        NavigationStack {
            OTPVerifyView(phoneNumber: "+905551234567", onSuccess: {}, onNewUser: { _ in })
                .environment(RootCoordinator())
        }
    }
}
