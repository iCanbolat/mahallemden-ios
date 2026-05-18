import SwiftUI

// MARK: - DesignShowcaseView
// Scrollable visual inventory of Batch 01 design-system outputs.
// Navigate here from AppShellView during development to verify tokens & components.
struct DesignShowcaseView: View {
    @State private var email    = ""
    @State private var password = ""
    @State private var search   = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AppSpacing.xl) {
                    colorSection
                    typographySection
                    buttonSection
                    inputSection
                    stateSection
                    skeletonSection
                }
                .padding(AppSpacing.screenPad)
            }
            .background(AppColors.background)
            .navigationTitle("Design System")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    // MARK: Colors
    private var colorSection: some View {
        showcaseSection("Colors") {
            let swatches: [(String, Color)] = [
                ("primary",        AppColors.primary),
                ("secondary",      AppColors.secondary),
                ("background",     AppColors.background),
                ("surface",        AppColors.surface),
                ("surfaceVariant", AppColors.surfaceContainerHigh),
                ("error",          AppColors.error),
                ("outline",        AppColors.outline),
                ("outlineVariant", AppColors.outlineVariant),
                ("textPrimary",    AppColors.textPrimary),
                ("textSecondary",  AppColors.textSecondary),
            ]
            let columns = [GridItem(.adaptive(minimum: 80), spacing: AppSpacing.sm)]
            LazyVGrid(columns: columns, alignment: .leading, spacing: AppSpacing.sm) {
                ForEach(swatches, id: \.0) { name, color in
                    VStack(spacing: 4) {
                        RoundedRectangle(cornerRadius: AppRadius.sm)
                            .fill(color)
                            .frame(height: 56)
                            .overlay(
                                RoundedRectangle(cornerRadius: AppRadius.sm)
                                    .stroke(AppColors.outlineVariant, lineWidth: 0.5)
                            )
                        Text(name)
                            .font(.system(size: 9, weight: .regular))
                            .foregroundStyle(AppColors.textSecondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                }
            }
        }
    }

    // MARK: Typography
    private var typographySection: some View {
        showcaseSection("Typography") {
            VStack(alignment: .leading, spacing: AppSpacing.sm) {
                typeRow("displayXL · 40",     AppTypography.displayXL)
                typeRow("displayLG · 32",     AppTypography.displayLG)
                typeRow("headlineMD · 24",    AppTypography.headlineMD)
                typeRow("headlineSM · 20",    AppTypography.headlineSM)
                typeRow("headlineMobile · 28",AppTypography.headlineMobile)
                typeRow("bodyLG · 18",        AppTypography.bodyLG)
                typeRow("bodyMD · 16",        AppTypography.bodyMD)
                typeRow("bodySM · 14",        AppTypography.bodySM)
                HStack {
                    Text("LABEL MD · 12")
                        .appLabelStyle()
                        .foregroundStyle(AppColors.textSecondary)
                    Spacer()
                }
            }
        }
    }

    private func typeRow(_ label: String, _ font: Font) -> some View {
        Text(label)
            .font(font)
            .foregroundStyle(AppColors.textPrimary)
    }

    // MARK: Buttons
    private var buttonSection: some View {
        showcaseSection("Buttons") {
            VStack(spacing: AppSpacing.md) {
                PrimaryButton("Birincil Buton") { }
                PrimaryButton("Yükleniyor", isLoading: true) { }
                SecondaryButton("İkincil Buton") { }
                SecondaryButton("Yükleniyor", isLoading: true) { }
            }
        }
    }

    // MARK: Inputs
    private var inputSection: some View {
        showcaseSection("Inputs") {
            VStack(spacing: AppSpacing.md) {
                AppTextField(label: "E-posta", placeholder: "ornek@email.com",
                             text: $email, keyboardType: .emailAddress)
                AppTextField(label: "Şifre", placeholder: "••••••••",
                             text: $password, isSecure: true)
                AppTextField(label: "Hatalı alan", placeholder: "Giriş",
                             text: .constant("xyz"),
                             errorMessage: "Bu alan zorunludur")
                SearchBar(placeholder: "Restoran veya yemek ara...", text: $search)
            }
        }
    }

    // MARK: State views
    private var stateSection: some View {
        showcaseSection("State Views") {
            VStack(spacing: AppSpacing.xl) {
                EmptyStateView(
                    systemImage: "bag",
                    title: "Sepetiniz boş",
                    message: "Restoran listesine dönüp sipariş verin.",
                    actionTitle: "Keşfet"
                ) { }

                ErrorStateView(
                    message: "İnternet bağlantınızı kontrol edin."
                ) { }
            }
            .background(AppColors.surfaceContainerLowest)
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.lg))
        }
    }

    // MARK: Skeleton
    private var skeletonSection: some View {
        showcaseSection("Loading Skeleton") {
            LoadingSkeletonView()
            .background(AppColors.surfaceContainerLowest)
                .clipShape(RoundedRectangle(cornerRadius: AppRadius.lg))
                .padding(-AppSpacing.screenPad)
        }
    }

    // MARK: Helper
    private func showcaseSection<Content: View>(_ title: String,
                                                @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            Text(title)
                .appLabelStyle()
                .foregroundStyle(AppColors.textSecondary)
                .textCase(.uppercase)
            content()
        }
    }
}

#Preview {
    PreviewContainer {
        DesignShowcaseView()
    }
}
