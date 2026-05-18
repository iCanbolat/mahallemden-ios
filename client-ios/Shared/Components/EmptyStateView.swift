import SwiftUI

// MARK: - EmptyStateView
// Centered icon + title + body + optional CTA for empty list/screen states.
struct EmptyStateView: View {
    let systemImage: String
    let title: String
    let message: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: AppSpacing.lg) {
            Image(systemName: systemImage)
                .font(.system(size: 56, weight: .light))
                .foregroundStyle(AppColors.outline)

            VStack(spacing: AppSpacing.xs) {
                Text(title)
                    .font(AppTypography.headlineSM)
                    .foregroundStyle(AppColors.textPrimary)
                    .multilineTextAlignment(.center)

                Text(message)
                    .font(AppTypography.bodyMD)
                    .foregroundStyle(AppColors.textSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            if let actionTitle, let action {
                PrimaryButton(actionTitle, action: action)
                    .frame(maxWidth: 280)
            }
        }
        .padding(AppSpacing.xl)
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    EmptyStateView(
        systemImage: "bag",
        title: "Sepetiniz boş",
        message: "Sipariş vermek için restoranları keşfetmeye başlayın.",
        actionTitle: "Keşfet"
    ) { }
    .background(AppColors.background)
}
