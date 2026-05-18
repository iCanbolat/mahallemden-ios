import SwiftUI

// MARK: - ErrorStateView
// Centered icon + title + message + optional retry CTA.
// Use for network failure, server error, and offline states.
struct ErrorStateView: View {
    let message: String
    var retryAction: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: AppSpacing.lg) {
            Image(systemName: "wifi.exclamationmark")
                .font(.system(size: 52, weight: .light))
                .foregroundStyle(AppColors.error.opacity(0.7))

            VStack(spacing: AppSpacing.xs) {
                Text("Bir sorun oluştu")
                    .font(AppTypography.headlineSM)
                    .foregroundStyle(AppColors.textPrimary)

                Text(message)
                    .font(AppTypography.bodyMD)
                    .foregroundStyle(AppColors.textSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            if let retry = retryAction {
                PrimaryButton("Tekrar Dene", action: retry)
                    .frame(maxWidth: 280)
            }
        }
        .padding(AppSpacing.xl)
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    ErrorStateView(
        message: "İnternet bağlantınızı kontrol edin ve tekrar deneyin."
    ) { }
    .background(AppColors.background)
}
