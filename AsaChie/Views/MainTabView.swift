import SwiftUI

struct MainTabView: View {
    @StateObject private var vm = WisdomViewModel()

    var body: some View {
        TabView {
            TodayView(vm: vm)
                .tabItem { Label("今日の知恵", systemImage: "sun.max") }

            CatalogView(vm: vm)
                .tabItem { Label("知恵袋一覧", systemImage: "book") }

            FavoritesView(vm: vm)
                .tabItem { Label("お気に入り", systemImage: "heart") }

            SettingsView(vm: vm)
                .tabItem { Label("設定", systemImage: "gearshape") }
        }
        .tint(Color(hex: AppDesign.warmBrown))
        .onAppear {
            vm.requestNotificationPermission()
        }
    }
}
