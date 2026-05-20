import SwiftUI
import MaskedTextFieldSwiftUI

// MARK: - SignInView
// Root screen of the phone auth flow. Collects a Turkish phone number and sends an OTP.
struct SignInView: View {
    let onOTPSent: (String) -> Void

    @Environment(RootCoordinator.self) private var coordinator
    @State private var viewModel = SignInViewModel()
    @State private var maskedPhoneNumber = ""

    private let phoneMaskType = MaskType(
        maskString: "(###) ### ## ##",
        seperators: [
            .emptySpace,
            .customSeperator("("),
            .customSeperator(")")
        ]
    )

    private let phoneMaskConfig = MaskedTextFieldConfig(
        placeHolder: "(543) 459 94 99",
        keyboardType: .numberPad,
        autocorrectionType: .no,
        autocapitalizationType: .none
    )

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
                                    .frame(width: 92, height: 92)

                                Image(systemName: "person.crop.circle.badge.checkmark")
                                    .font(.system(size: 42, weight: .regular))
                                    .foregroundStyle(AppColors.primary)
                            }

                            Text("Hoş Geldin!")
                                .font(AppTypography.headlineMD)
                                .foregroundStyle(AppColors.textPrimary)

                            Text("Telefon numaranı gir, sana bir kod gönderelim.")
                                .font(AppTypography.bodyMD)
                                .foregroundStyle(AppColors.textSecondary)
                                .multilineTextAlignment(.center)
                        }

                        // ── Form ───────────────────────────────────────────────
                        PhoneMaskedInputField(
                            label: "Telefon Numarası",
                            rawText: $viewModel.phoneNumber,
                            maskedText: $maskedPhoneNumber,
                            maskType: phoneMaskType,
                            config: phoneMaskConfig,
                            errorMessage: viewModel.errorMessage
                        )

                        // ── CTA ────────────────────────────────────────────────
                        PrimaryButton("Devam Et", isLoading: viewModel.isLoading) {
                            Task {
                                if let phone = await viewModel.sendOTP(authManager: coordinator.container.authManager) {
                                    onOTPSent(phone)
                                }
                            }
                        }
                        .disabled(!viewModel.isPhoneValid || viewModel.isLoading)

                        // ── Legal ──────────────────────────────────────────────
                        Text("Devam ederek [Kullanım Koşulları](https://mahallemden.com) ve [Gizlilik Politikası](https://mahallemden.com)'nı kabul etmiş olursun.")
                            .font(AppTypography.bodySM)
                            .foregroundStyle(AppColors.textSecondary)
                            .multilineTextAlignment(.center)
                            .tint(AppColors.primary)
                            .padding(.horizontal, AppSpacing.md)
                    }

                    Spacer(minLength: 0)
                }
                .frame(minHeight: proxy.size.height)
                .padding(.horizontal, AppSpacing.screenPad)
            }
            .background(AppColors.background.ignoresSafeArea())
        }
        .navigationBarBackButtonHidden(true)
    }
}

private struct PhoneMaskedInputField: View {
    let label: String
    @Binding var rawText: String
    @Binding var maskedText: String
    let maskType: MaskType
    let config: MaskedTextFieldConfig
    var errorMessage: String?

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xs) {
            Text(label)
                .appLabelStyle()
                .foregroundStyle(AppColors.textSecondary)
                .textCase(.uppercase)

            HStack(spacing: 0) {
                MaskedTextField(
                    rawText: $rawText,
                    maskedText: $maskedText,
                    maskType: maskType,
                    config: config
                )

                Spacer(minLength: 0)
            }
            .padding(.horizontal, AppSpacing.md)
            .frame(height: 52)
            .background(AppColors.inputBackground)
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.base, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: AppRadius.base, style: .continuous)
                    .stroke(AppColors.inputBorder.opacity(0.4), lineWidth: 1)
            )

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
    }
}

#Preview {
    PreviewContainer {
        NavigationStack {
            SignInView { _ in }
                .environment(RootCoordinator())
        }
    }
}
