import SwiftUI

// MARK: - OnboardingFlowView
// Placeholder — full 3-screen onboarding implemented in Batch 05.
// Shows a single welcome card with a "Başla" CTA to reach AuthFlow.
struct OnboardingFlowView: View {
    @Environment(RootCoordinator.self) private var coordinator

    var body: some View {
        ZStack {
            AppColors.background.ignoresSafeArea()

            VStack(spacing: AppSpacing.xl) {
                Spacer()

                VStack(spacing: AppSpacing.lg) {
                    Image(systemName: "storefront.fill")
                        .font(.system(size: 64, weight: .light))
                        .foregroundStyle(AppColors.primary)

                    VStack(spacing: AppSpacing.sm) {
                        Text("Mahallemden'e\nHoş Geldin")
                            .font(AppTypography.headlineMD)
                            .foregroundStyle(AppColors.textPrimary)
                            .multilineTextAlignment(.center)

                        Text("Mahallendeki en iyi lezzetler kapına gelsin.")
                            .font(AppTypography.bodyMD)
                            .foregroundStyle(AppColors.textSecondary)
                            .multilineTextAlignment(.center)
                    }
                }

                Spacer()

                VStack(spacing: AppSpacing.md) {
                    PrimaryButton("Başla") {
                        coordinator.completeOnboarding()
                    }
                }
                .padding(.horizontal, AppSpacing.screenPad)
                .padding(.bottom, AppSpacing.xl)
            }
        }
    }
}

#Preview {
    PreviewContainer {
        OnboardingFlowView()
            .environment(RootCoordinator())
    }
}
