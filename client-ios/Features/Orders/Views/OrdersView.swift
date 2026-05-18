import SwiftUI

// MARK: - OrdersView
// Placeholder — full implementation in Batch 12 (Orders ve Tracking).
struct OrdersView: View {
    var body: some View {
        EmptyStateView(
            systemImage: "bag",
            title: "Henüz sipariş yok",
            message: "İlk siparişini verdikten sonra buradan takip edebilirsin."
        )
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColors.background)
        .navigationTitle("Siparişler")
        .navigationBarTitleDisplayMode(.large)
    }
}

#Preview {
    PreviewContainer {
        NavigationStack { OrdersView() }
    }
}
