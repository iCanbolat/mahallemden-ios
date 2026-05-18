import SwiftUI

// MARK: - ProfileView
// Placeholder — full implementation in Batch 13 (Profile, Favorites, Support).
// Includes a debug-only Sign Out button for navigation testing.
struct ProfileView: View {
    @Environment(RootCoordinator.self) private var coordinator

    var body: some View {
        List {
            Section {
                HStack(spacing: AppSpacing.md) {
                    Image(systemName: "person.circle.fill")
                        .font(.system(size: 48))
                        .foregroundStyle(AppColors.primary)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(PreviewFixtures.User.displayName)
                            .font(AppTypography.headlineSM)
                            .foregroundStyle(AppColors.textPrimary)
                        Text(PreviewFixtures.User.phone)
                            .font(AppTypography.bodySM)
                            .foregroundStyle(AppColors.textSecondary)
                    }
                }
                .padding(.vertical, AppSpacing.xs)
            }

            Section("Hesap") {
                Label("Adreslerim",         systemImage: "mappin.and.ellipse")
                Label("Ödeme Yöntemleri",   systemImage: "creditcard")
                Label("Kuponlarım",         systemImage: "ticket")
                Label("Bildirim Ayarları",  systemImage: "bell")
            }

            Section("Destek") {
                Label("Yardım Merkezi",     systemImage: "questionmark.circle")
                Label("Canlı Destek",       systemImage: "message")
            }

            Section {
                Button(role: .destructive) {
                    coordinator.signOut()
                } label: {
                    Label("Çıkış Yap", systemImage: "rectangle.portrait.and.arrow.right")
                }
            }

            #if DEBUG
            Section("Debug") {
                Button("Onboarding'e Sıfırla") {
                    coordinator.resetToOnboarding()
                }
                .foregroundStyle(AppColors.secondary)
            }
            #endif
        }
        .navigationTitle("Profil")
        .navigationBarTitleDisplayMode(.large)
    }
}

#Preview {
    PreviewContainer {
        NavigationStack {
            ProfileView()
                .environment(RootCoordinator())
        }
    }
}
