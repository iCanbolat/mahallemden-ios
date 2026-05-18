import SwiftUI

// MARK: - AppTab
enum AppTab: Hashable {
    case home, search, orders, favorites, profile
}

// MARK: - MainTabView
// Root tab shell for authenticated users. Each tab hosts a NavigationStack
// so deep links and feature-level navigation stay independent.
struct MainTabView: View {
    @State private var selectedTab: AppTab = .home

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                HomeView()
            }
            .tabItem { Label("Ana Sayfa", systemImage: "house.fill") }
            .tag(AppTab.home)

            NavigationStack {
                SearchView()
            }
            .tabItem { Label("Keşfet", systemImage: "magnifyingglass") }
            .tag(AppTab.search)

            NavigationStack {
                OrdersView()
            }
            .tabItem { Label("Siparişler", systemImage: "bag.fill") }
            .tag(AppTab.orders)

            NavigationStack {
                FavoritesView()
            }
            .tabItem { Label("Favoriler", systemImage: "heart.fill") }
            .tag(AppTab.favorites)

            NavigationStack {
                ProfileView()
            }
            .tabItem { Label("Profil", systemImage: "person.fill") }
            .tag(AppTab.profile)
        }
        .tint(AppColors.primary)
    }
}

#Preview {
    PreviewContainer {
        MainTabView()
            .environment(RootCoordinator())
    }
}
