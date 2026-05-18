import SwiftUI

// MARK: - AuthFlowView
// Placeholder — full sign-in / sign-up / OTP / forgot-password stack implemented in Batch 05.
// Provides a mock "Giriş Yap" CTA and a debug-only reset button for navigation testing.
struct AuthFlowView: View {
    @Environment(RootCoordinator.self) private var coordinator

    var body: some View {
        ZStack {
            AppColors.background.ignoresSafeArea()

            VStack(spacing: AppSpacing.xl) {
                Spacer()

                VStack(spacing: AppSpacing.lg) {
                    Image(systemName: "person.circle")
                        .font(.system(size: 64, weight: .light))
                        .foregroundStyle(AppColors.primary)

                    VStack(spacing: AppSpacing.sm) {
                        Text("Giriş Yap")
                            .font(AppTypography.headlineMD)
                            .foregroundStyle(AppColors.textPrimary)

                        Text("Auth ekranları Batch 05'te tamamlanacak.")
                            .font(AppTypography.bodyMD)
                            .foregroundStyle(AppColors.textSecondary)
                            .multilineTextAlignment(.center)
                    }
                }

                Spacer()

                VStack(spacing: AppSpacing.md) {
                    PrimaryButton("Giriş Yap (Mock)") {
                        coordinator.completeAuth()
                    }

                    #if DEBUG
                    SecondaryButton("Onboarding'e Sıfırla") {
                        coordinator.resetToOnboarding()
                    }
                    #endif
                }
                .padding(.horizontal, AppSpacing.screenPad)
                .padding(.bottom, AppSpacing.xl)
            }
        }
    }
}

#Preview {
    PreviewContainer {
        AuthFlowView()
            .environment(RootCoordinator())
    }
}
