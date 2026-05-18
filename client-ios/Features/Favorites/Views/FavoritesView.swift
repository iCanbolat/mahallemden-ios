import SwiftUI

// MARK: - FavoritesView
// Placeholder — full implementation in Batch 13 (Profile, Favorites, Support).
struct FavoritesView: View {
    var body: some View {
        EmptyStateView(
            systemImage: "heart",
            title: "Favori yok",
            message: "Beğendiğin restoranları favorilere ekleyerek hızla ulaş.",
            actionTitle: "Keşfet"
        ) { }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColors.background)
        .navigationTitle("Favoriler")
        .navigationBarTitleDisplayMode(.large)
    }
}

#Preview {
    PreviewContainer {
        NavigationStack { FavoritesView() }
    }
}
