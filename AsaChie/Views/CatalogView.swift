import SwiftUI

struct CatalogView: View {
    @ObservedObject var vm: WisdomViewModel
    @State private var selectedCategory: String?
    @State private var searchText = ""

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: AppDesign.cream).ignoresSafeArea()

                List {
                    if selectedCategory == nil {
                        ForEach(vm.categories, id: \.self) { cat in
                            Button(action: { selectedCategory = cat }) {
                                HStack {
                                    Text("📖")
                                    VStack(alignment: .leading) {
                                        Text(cat)
                                            .font(.headline)
                                            .foregroundStyle(Color(hex: AppDesign.darkBrown))
                                        Text("\(vm.wisdoms(for: cat).count)個の知恵")
                                            .font(.caption)
                                            .foregroundStyle(Color(hex: AppDesign.textSecondary))
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .foregroundStyle(Color(hex: AppDesign.textSecondary))
                                }
                            }
                        }
                        .listRowBackground(Color(hex: AppDesign.cardBg))
                    } else {
                        let filtered = vm.wisdoms(for: selectedCategory!)
                            .filter { searchText.isEmpty || $0.title.contains(searchText) || $0.content.contains(searchText) }

                        ForEach(filtered) { wisdom in
                            WisdomRow(wisdom: wisdom, vm: vm)
                        }
                        .listRowBackground(Color(hex: AppDesign.cardBg))
                    }
                }
                .scrollContentBackground(.hidden)
                .searchable(text: $searchText, prompt: "知恵を検索")
            }
            .navigationTitle(selectedCategory ?? "知恵袋一覧")
            .toolbarColorScheme(.light, for: .navigationBar)
            .toolbar {
                if selectedCategory != nil {
                    ToolbarItem(placement: .topBarLeading) {
                        Button(action: { selectedCategory = nil; searchText = "" }) {
                            HStack {
                                Image(systemName: "chevron.left")
                                Text("カテゴリ")
                            }
                            .foregroundStyle(Color(hex: AppDesign.warmBrown))
                        }
                    }
                }
            }
        }
    }
}

struct WisdomRow: View {
    let wisdom: Wisdom
    @ObservedObject var vm: WisdomViewModel
    @State private var expanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(wisdom.title)
                    .font(.subheadline.bold())
                    .foregroundStyle(Color(hex: AppDesign.darkBrown))
                Spacer()
                Button(action: { vm.toggleFavorite(wisdom) }) {
                    Image(systemName: vm.isFavorite(wisdom) ? "heart.fill" : "heart")
                        .foregroundStyle(Color(hex: vm.isFavorite(wisdom) ? AppDesign.softRed : AppDesign.textSecondary))
                }
                .buttonStyle(.plain)
            }

            if expanded {
                Text(wisdom.content)
                    .font(.caption)
                    .foregroundStyle(Color(hex: AppDesign.textPrimary))
                    .lineSpacing(4)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { withAnimation { expanded.toggle() } }
    }
}
