import SwiftUI

// MARK: - HomeView
// Placeholder — full implementation in Batch 06 (Home Vertical Slice).
struct HomeView: View {
    var body: some View {
        ScrollView {
            LoadingSkeletonView()
        }
        .background(AppColors.background)
        .navigationTitle("Ana Sayfa")
        .navigationBarTitleDisplayMode(.large)
    }
}

#Preview {
    PreviewContainer {
        NavigationStack { HomeView() }
    }
}
