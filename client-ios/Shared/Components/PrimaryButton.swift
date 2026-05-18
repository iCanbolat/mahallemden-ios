import SwiftUI

// MARK: - PrimaryButton
// Solid Terracotta fill, white text, 8px radius, 52pt tall (≥44pt touch target).
struct PrimaryButton: View {
    let title: String
    var isLoading: Bool = false
    let action: () -> Void

    init(_ title: String, isLoading: Bool = false, action: @escaping () -> Void) {
        self.title = title
        self.isLoading = isLoading
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            ZStack {
                if isLoading {
                    ProgressView().tint(AppColors.onPrimary)
                } else {
                    Text(title)
                        .font(AppTypography.bodyMD)
                        .fontWeight(.semibold)
                        .foregroundStyle(AppColors.onPrimary)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(AppColors.primary)
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.base, style: .continuous))
        }
        .disabled(isLoading)
        .buttonStyle(.plain)
    }
}

#Preview {
    VStack(spacing: AppSpacing.md) {
        PrimaryButton("Siparişi Tamamla") { }
        PrimaryButton("Yükleniyor", isLoading: true) { }
    }
    .padding(AppSpacing.screenPad)
    .background(AppColors.background)
}
