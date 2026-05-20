import SwiftUI

// MARK: - AuthMethodSheet
// Bottom drawer presented from the last onboarding page.
// Offers Apple, Google, phone and guest authentication paths.
// Apple and Google flows are mocked in Batch 05; real OAuth integration comes later.
struct AuthMethodSheet: View {
    /// Called when the user selects "Telefon ile devam et".
    /// The caller is responsible for dismissing the sheet and transitioning routes.
    let onPhoneSelected: () -> Void

    @Environment(RootCoordinator.self) private var coordinator

    @State private var isLoadingApple = false
    @State private var isLoadingGoogle = false

    var body: some View {
        VStack(spacing: 0) {

            // ── Header ─────────────────────────────────────────────────
            VStack(spacing: AppSpacing.sm) {
                Image("BrandLogo")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 44)

                Text("Hadi Başlayalım!")
                    .font(AppTypography.headlineSM)
                    .foregroundStyle(AppColors.textPrimary)

                Text("Devam etmek için bir yöntem seç.")
                    .font(AppTypography.bodyMD)
                    .foregroundStyle(AppColors.textSecondary)
            }
            .padding(.top, AppSpacing.lg)
            .padding(.bottom, AppSpacing.lg)

            // ── Auth buttons ────────────────────────────────────────────
            VStack(spacing: AppSpacing.md) {
                AppleAuthButton(isLoading: isLoadingApple) {
                    Task { await handleApple() }
                }

                GoogleAuthButton(isLoading: isLoadingGoogle) {
                    Task { await handleGoogle() }
                }

                PhoneAuthButton {
                    onPhoneSelected()
                }
            }
            .padding(.horizontal, AppSpacing.screenPad)

            // ── Divider ─────────────────────────────────────────────────
            HStack(spacing: AppSpacing.md) {
                Rectangle()
                    .fill(AppColors.outlineVariant)
                    .frame(height: 1)
                Text("veya")
                    .font(AppTypography.bodySM)
                    .foregroundStyle(AppColors.textSecondary)
                    .fixedSize()
                Rectangle()
                    .fill(AppColors.outlineVariant)
                    .frame(height: 1)
            }
            .padding(.horizontal, AppSpacing.screenPad)
            .padding(.vertical, AppSpacing.lg)

            // ── Guest link ───────────────────────────────────────────────
            Button("Misafir olarak devam et") {
                coordinator.continueAsGuest()
            }
            .font(AppTypography.bodyMD)
            .foregroundStyle(AppColors.textSecondary)
            .padding(.bottom, AppSpacing.xl)
        }
        .frame(maxWidth: .infinity)
        .background(AppColors.surface)
        .presentationDetents([.height(520)])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(AppRadius.xl)
    }

    // MARK: - Handlers

    @MainActor
    private func handleApple() async {
        guard !isLoadingApple, !isLoadingGoogle else { return }
        isLoadingApple = true
        defer { isLoadingApple = false }
        // Batch 05 – simulates Apple auth latency before completing with mock session.
        // Real ASAuthorizationAppleIDProvider flow wired in a later batch.
        try? await Task.sleep(for: .milliseconds(700))
        coordinator.completeAuth()
    }

    @MainActor
    private func handleGoogle() async {
        guard !isLoadingApple, !isLoadingGoogle else { return }
        isLoadingGoogle = true
        defer { isLoadingGoogle = false }
        // Batch 05 – simulates Google auth latency before completing with mock session.
        // Real Google Sign-In SDK integration wired in a later batch.
        try? await Task.sleep(for: .milliseconds(700))
        coordinator.completeAuth()
    }
}

// MARK: - Private button subviews

private struct AppleAuthButton: View {
    let isLoading: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                if isLoading {
                    ProgressView().tint(.white)
                } else {
                    HStack(spacing: 10) {
                        Image(systemName: "apple.logo")
                            .font(.system(size: 20, weight: .medium))
                        Text("Apple ile devam et")
                            .font(AppTypography.bodyMD.weight(.semibold))
                    }
                    .foregroundStyle(.white)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(Color.black)
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.base, style: .continuous))
        }
        .disabled(isLoading)
    }
}

private struct GoogleAuthButton: View {
    let isLoading: Bool
    let action: () -> Void

    // Google brand blue used for the solo "G" letter
    private let googleBlue = Color(red: 0.259, green: 0.522, blue: 0.957)

    var body: some View {
        Button(action: action) {
            ZStack {
                if isLoading {
                    ProgressView().tint(AppColors.textPrimary)
                } else {
                    HStack(spacing: 10) {
                        Text("G")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundStyle(googleBlue)
                        Text("Google ile devam et")
                            .font(AppTypography.bodyMD.weight(.semibold))
                            .foregroundStyle(AppColors.textPrimary)
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(AppColors.surface)
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.base, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: AppRadius.base, style: .continuous)
                    .stroke(AppColors.outlineVariant, lineWidth: 1)
            )
        }
        .disabled(isLoading)
    }
}

private struct PhoneAuthButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: "phone.fill")
                    .font(.system(size: 16, weight: .medium))
                Text("Telefon ile devam et")
                    .font(AppTypography.bodyMD.weight(.semibold))
            }
            .foregroundStyle(AppColors.textPrimary)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(AppColors.surfaceContainerHigh)
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.base, style: .continuous))
        }
    }
}

#Preview {
    PreviewContainer {
        Color.gray.opacity(0.3)
            .ignoresSafeArea()
            .sheet(isPresented: .constant(true)) {
                AuthMethodSheet(onPhoneSelected: {})
                    .environment(RootCoordinator())
            }
    }
}
