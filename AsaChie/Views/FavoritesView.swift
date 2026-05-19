import SwiftUI

struct FavoritesView: View {
    @ObservedObject var vm: WisdomViewModel

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: AppDesign.cream).ignoresSafeArea()

                if vm.favoriteWisdoms.isEmpty {
                    VStack(spacing: 12) {
                        Text("💝")
                            .font(.system(size: 50))
                        Text("お気に入りの知恵はまだありません")
                            .font(.subheadline)
                            .foregroundStyle(Color(hex: AppDesign.textSecondary))
                        Text("ハートを押して保存しよう")
                            .font(.caption)
                            .foregroundStyle(Color(hex: AppDesign.textSecondary))
                    }
                } else {
                    List {
                        ForEach(vm.favoriteWisdoms) { wisdom in
                            WisdomRow(wisdom: wisdom, vm: vm)
                        }
                        .listRowBackground(Color(hex: AppDesign.cardBg))
                    }
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("お気に入り")
            .toolbarColorScheme(.light, for: .navigationBar)
        }
    }
}
