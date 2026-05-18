import SwiftUI

// MARK: - SearchView
// Placeholder — full implementation in Batch 07 (Search ve Discovery).
struct SearchView: View {
    @State private var query = ""

    var body: some View {
        VStack(spacing: AppSpacing.md) {
            SearchBar(placeholder: "Restoran veya yemek ara...", text: $query)
                .padding(.horizontal, AppSpacing.screenPad)

            EmptyStateView(
                systemImage: "magnifyingglass",
                title: "Aramaya Başla",
                message: "Restoran veya yemek adı yazarak keşfetmeye başlayın."
            )
        }
        .background(AppColors.background)
        .navigationTitle("Keşfet")
        .navigationBarTitleDisplayMode(.large)
    }
}

#Preview {
    PreviewContainer {
        NavigationStack { SearchView() }
    }
}
