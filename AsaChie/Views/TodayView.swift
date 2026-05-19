import SwiftUI

struct TodayView: View {
    @ObservedObject var vm: WisdomViewModel

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: AppDesign.cream).ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        // Date header
                        Text(dateDisplay())
                            .font(.subheadline)
                            .foregroundStyle(Color(hex: AppDesign.textSecondary))
                            .padding(.top, 8)

                        if let wisdom = vm.todaysWisdom {
                            // Wisdom card
                            VStack(spacing: 16) {
                                Text("👵")
                                    .font(.system(size: 60))

                                Text(wisdom.title)
                                    .font(.title2.bold())
                                    .foregroundStyle(Color(hex: AppDesign.darkBrown))
                                    .multilineTextAlignment(.center)

                                Divider()
                                    .overlay(Color(hex: AppDesign.tatami).opacity(0.5))

                                Text(wisdom.content)
                                    .font(.body)
                                    .foregroundStyle(Color(hex: AppDesign.textPrimary))
                                    .lineSpacing(6)
                                    .multilineTextAlignment(.leading)

                                // Category badge
                                Text(wisdom.category)
                                    .font(.caption.bold())
                                    .foregroundStyle(Color(hex: AppDesign.warmBrown))
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 5)
                                    .background(Color(hex: AppDesign.tatami).opacity(0.2))
                                    .clipShape(Capsule())

                                // Favorite button
                                Button(action: { vm.toggleFavorite(wisdom) }) {
                                    HStack {
                                        Image(systemName: vm.isFavorite(wisdom) ? "heart.fill" : "heart")
                                        Text(vm.isFavorite(wisdom) ? "お気に入り済み" : "お気に入りに追加")
                                    }
                                    .font(.subheadline)
                                    .foregroundStyle(Color(hex: vm.isFavorite(wisdom) ? AppDesign.softRed : AppDesign.warmBrown))
                                    .padding(.horizontal, 20)
                                    .padding(.vertical, 10)
                                    .background(
                                        RoundedRectangle(cornerRadius: 20)
                                            .stroke(Color(hex: vm.isFavorite(wisdom) ? AppDesign.softRed : AppDesign.warmBrown).opacity(0.4), lineWidth: 1)
                                    )
                                }
                            }
                            .padding(24)
                            .background(Color(hex: AppDesign.cardBg))
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color(hex: AppDesign.borderColor), lineWidth: 1)
                            )
                            .shadow(color: Color(hex: AppDesign.tatami).opacity(0.15), radius: 8, y: 4)
                            .padding(.horizontal)

                            // Share button
                            ShareLink(item: "【おばあちゃんの知恵袋】\n\(wisdom.title)\n\n\(wisdom.content)") {
                                HStack {
                                    Image(systemName: "square.and.arrow.up")
                                    Text("この知恵をシェア")
                                }
                                .font(.subheadline)
                                .foregroundStyle(Color(hex: AppDesign.warmBrown))
                            }
                        }
                    }
                    .padding(.bottom, 20)
                }
            }
            .navigationTitle("朝の知恵袋")
            .toolbarColorScheme(.light, for: .navigationBar)
        }
    }

    private func dateDisplay() -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ja_JP")
        f.dateFormat = "yyyy年M月d日（E）"
        return f.string(from: Date())
    }
}
