import SwiftUI

// MARK: - AppTextField
// Light gray background, Stone Gray border at rest, Terracotta on focus.
// Supports secure input and inline validation error display.
struct AppTextField: View {
    let label: String
    let placeholder: String
    @Binding var text: String
    var keyboardType: UIKeyboardType = .default
    var isSecure: Bool = false
    var errorMessage: String? = nil

    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xs) {
            // Label
            Text(label)
                .appLabelStyle()
                .foregroundStyle(AppColors.textSecondary)
                .textCase(.uppercase)

            // Input field
            Group {
                if isSecure {
                    SecureField(placeholder, text: $text)
                } else {
                    TextField(placeholder, text: $text)
                        .keyboardType(keyboardType)
                }
            }
            .font(AppTypography.bodyMD)
            .foregroundStyle(AppColors.textPrimary)
            .padding(.horizontal, AppSpacing.md)
            .frame(height: 52)
            .background(AppColors.inputBackground)
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.base, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: AppRadius.base, style: .continuous)
                    .stroke(
                        isFocused ? AppColors.inputFocusBorder : AppColors.inputBorder.opacity(0.4),
                        lineWidth: 1
                    )
            )
            .focused($isFocused)
            .animation(.easeInOut(duration: 0.15), value: isFocused)

            // Inline error
            if let error = errorMessage {
                HStack(spacing: 4) {
                    Image(systemName: "exclamationmark.circle.fill")
                        .font(.caption)
                    Text(error)
                        .font(AppTypography.bodySM)
                }
                .foregroundStyle(AppColors.error)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .animation(.easeInOut(duration: 0.15), value: errorMessage != nil)
    }
}

#Preview {
    @Previewable @State var email    = ""
    @Previewable @State var password = ""
    @Previewable @State var phone    = "abc"

    VStack(spacing: AppSpacing.md) {
        AppTextField(label: "E-posta",   placeholder: "ornek@email.com", text: $email, keyboardType: .emailAddress)
        AppTextField(label: "Şifre",     placeholder: "••••••••",         text: $password, isSecure: true)
        AppTextField(label: "Telefon",   placeholder: "+90 555 000 0000", text: $phone,    errorMessage: "Geçersiz numara formatı")
    }
    .padding(AppSpacing.screenPad)
    .background(AppColors.background)
}
