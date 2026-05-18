import SwiftUI

// MARK: - SecondaryButton
// Slate Teal 1px outline, transparent fill, 8px radius, 52pt tall.
struct SecondaryButton: View {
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
                    ProgressView().tint(AppColors.secondary)
                } else {
                    Text(title)
                        .font(AppTypography.bodyMD)
                        .fontWeight(.semibold)
                        .foregroundStyle(AppColors.secondary)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .overlay(
                RoundedRectangle(cornerRadius: AppRadius.base, style: .continuous)
                    .stroke(AppColors.secondary, lineWidth: 1)
            )
        }
        .disabled(isLoading)
        .buttonStyle(.plain)
    }
}

#Preview {
    VStack(spacing: AppSpacing.md) {
        SecondaryButton("Favorilere Ekle") { }
        SecondaryButton("Yükleniyor", isLoading: true) { }
    }
    .padding(AppSpacing.screenPad)
    .background(AppColors.background)
}
