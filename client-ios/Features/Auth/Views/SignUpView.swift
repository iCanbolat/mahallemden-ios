import SwiftUI

// MARK: - SignUpView
// Collects display name for users authenticating with an unregistered phone number.
struct SignUpView: View {
    let phoneNumber: String
    let otp: String
    let onComplete: () -> Void

    @Environment(RootCoordinator.self) private var coordinator
    @State private var viewModel: SignUpViewModel

    init(phoneNumber: String, otp: String, onComplete: @escaping () -> Void) {
        self.phoneNumber = phoneNumber
        self.otp = otp
        self.onComplete = onComplete
        _viewModel = State(initialValue: SignUpViewModel(phoneNumber: phoneNumber, otp: otp))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: AppSpacing.xl) {

                // ── Header ─────────────────────────────────────────────
                VStack(spacing: AppSpacing.md) {
                    ZStack {
                        Circle()
                            .fill(AppColors.secondary.opacity(0.12))
                            .frame(width: 80, height: 80)

                        Image(systemName: "person.badge.plus")
                            .font(.system(size: 36, weight: .light))
                            .foregroundStyle(AppColors.secondary)
                    }
                    .padding(.top, AppSpacing.xl)

                    Text("Hesap Oluştur")
                        .font(AppTypography.headlineMD)
                        .foregroundStyle(AppColors.textPrimary)

                    Text("Seni nasıl çağıralım?")
                        .font(AppTypography.bodyMD)
                        .foregroundStyle(AppColors.textSecondary)
                }

                // ── Form ───────────────────────────────────────────────
                AppTextField(
                    label: "Ad Soyad",
                    placeholder: "Adın ve soyadın",
                    text: $viewModel.displayName,
                    errorMessage: viewModel.errorMessage
                )

                // ── CTA ────────────────────────────────────────────────
                PrimaryButton("Kaydı Tamamla", isLoading: viewModel.isLoading) {
                    Task { await submitRegistration() }
                }
                .disabled(!viewModel.isFormValid || viewModel.isLoading)

                Spacer(minLength: AppSpacing.xl)
            }
            .padding(.horizontal, AppSpacing.screenPad)
        }
        .background(AppColors.background.ignoresSafeArea())
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
    }

    @MainActor
    private func submitRegistration() async {
        let success = await viewModel.register(authManager: coordinator.container.authManager)
        if success { onComplete() }
    }
}

#Preview {
    PreviewContainer {
        NavigationStack {
            SignUpView(phoneNumber: "+905551234567", otp: "123456", onComplete: {})
                .environment(RootCoordinator())
        }
    }
}
