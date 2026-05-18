import SwiftUI

// MARK: - SearchBar
// Pill-shaped, light gray background, Terracotta focus ring.
struct SearchBar: View {
    let placeholder: String
    @Binding var text: String
    var onSubmit: (() -> Void)? = nil

    @FocusState private var isFocused: Bool

    var body: some View {
        HStack(spacing: AppSpacing.sm) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(AppColors.outline)

            TextField(placeholder, text: $text)
                .font(AppTypography.bodyMD)
                .foregroundStyle(AppColors.textPrimary)
                .submitLabel(.search)
                .onSubmit { onSubmit?() }
                .focused($isFocused)

            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(AppColors.outline)
                }
                .transition(.scale.combined(with: .opacity))
            }
        }
        .padding(.horizontal, AppSpacing.md)
        .frame(height: 48)
        .background(AppColors.inputBackground)
        .clipShape(Capsule())
        .overlay(
            Capsule().stroke(
                isFocused ? AppColors.inputFocusBorder.opacity(0.7) : AppColors.outlineVariant,
                lineWidth: 1
            )
        )
        .animation(.easeInOut(duration: 0.15), value: isFocused)
        .animation(.easeInOut(duration: 0.15), value: text.isEmpty)
    }
}

#Preview {
    @Previewable @State var query = ""

    SearchBar(placeholder: "Restoran veya yemek ara...", text: $query)
        .padding(AppSpacing.screenPad)
        .background(AppColors.background)
}
