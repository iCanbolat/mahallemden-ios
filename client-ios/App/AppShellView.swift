import SwiftUI

struct AppShellView: View {
    var body: some View {
        NavigationStack {
            ZStack {
                AppBrand.background
                    .ignoresSafeArea()

                VStack(alignment: .leading, spacing: 24) {
                    Spacer(minLength: 24)

                    HStack {
                        Spacer()
                        Image("BrandLogo")
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: 280)
                            .accessibilityHidden(true)
                        Spacer()
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Mahallemden")
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .foregroundStyle(AppBrand.textPrimary)

                        Text("Native iOS temeli hazir. Launch asset'leri, build konfigurasyonlari ve branded app shell artik proje icinde bagli.")
                            .font(.system(size: 17, weight: .medium, design: .rounded))
                            .foregroundStyle(AppBrand.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)

                        BuildBadge(configuration: .current)
                    }
                    .padding(24)
                    .background(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .fill(AppBrand.surface)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .stroke(AppBrand.outline.opacity(0.18), lineWidth: 1)
                    )

                    VStack(spacing: 14) {
                        StatusRow(systemImage: "paintpalette.fill", text: "DESIGN.md icindeki warm minimalist renk dili temel shell'e yansitildi.")
                        StatusRow(systemImage: "app.badge.checkmark", text: "Logo launch screen ve ilk app entry ekranina baglandi.")
                        StatusRow(systemImage: "hammer.fill", text: "Debug, Staging ve Release konfigurasyonlari xcconfig ile ayrildi.")
                    }

                    Spacer()
                }
                .padding(24)
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

private struct BuildBadge: View {
    let configuration: AppBuildConfiguration

    var body: some View {
        Text(configuration.badgeTitle)
            .font(.system(size: 13, weight: .semibold, design: .rounded))
            .foregroundStyle(configuration.foregroundColor)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(configuration.backgroundColor)
            .clipShape(Capsule())
    }
}

private extension AppBuildConfiguration {
    var backgroundColor: Color {
        switch self {
        case .debug:
            return AppBrand.secondary.opacity(0.14)
        case .staging:
            return AppBrand.primary.opacity(0.14)
        case .release:
            return AppBrand.surface
        }
    }

    var foregroundColor: Color {
        switch self {
        case .debug:
            return AppBrand.secondary
        case .staging:
            return AppBrand.primary
        case .release:
            return AppBrand.textPrimary
        }
    }
}

private struct StatusRow: View {
    let systemImage: String
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: systemImage)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(AppBrand.primary)
                .frame(width: 20)

            Text(text)
                .font(.system(size: 15, weight: .medium, design: .rounded))
                .foregroundStyle(AppBrand.textSecondary)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 0)
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.white.opacity(0.88))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(AppBrand.outline.opacity(0.12), lineWidth: 1)
        )
    }
}

#Preview {
    AppShellView()
}