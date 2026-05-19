import SwiftUI

struct SettingsView: View {
    @ObservedObject var vm: WisdomViewModel
    @State private var selectedHour: Int = 7
    @State private var selectedMinute: Int = 0

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: AppDesign.cream).ignoresSafeArea()

                List {
                    // Notification settings
                    Section {
                        Toggle(isOn: $vm.notificationsEnabled) {
                            HStack {
                                Image(systemName: "bell")
                                    .foregroundStyle(Color(hex: AppDesign.warmBrown))
                                Text("毎朝の通知")
                            }
                        }
                        .onChange(of: vm.notificationsEnabled) { _, newVal in
                            if newVal {
                                vm.requestNotificationPermission()
                            } else {
                                vm.scheduleDailyNotification()
                            }
                        }

                        if vm.notificationsEnabled {
                            HStack {
                                Image(systemName: "clock")
                                    .foregroundStyle(Color(hex: AppDesign.warmBrown))
                                Text("通知時刻")
                                Spacer()
                                Picker("時", selection: $selectedHour) {
                                    ForEach(4..<12, id: \.self) { h in
                                        Text("\(h)時").tag(h)
                                    }
                                }
                                .pickerStyle(.menu)
                                Text(":")
                                Picker("分", selection: $selectedMinute) {
                                    ForEach([0, 15, 30, 45], id: \.self) { m in
                                        Text(String(format: "%02d分", m)).tag(m)
                                    }
                                }
                                .pickerStyle(.menu)
                            }
                            .onChange(of: selectedHour) { _, h in vm.updateNotificationTime(hour: h, minute: selectedMinute) }
                            .onChange(of: selectedMinute) { _, m in vm.updateNotificationTime(hour: selectedHour, minute: m) }
                        }
                    } header: {
                        Text("通知")
                    }
                    .listRowBackground(Color(hex: AppDesign.cardBg))

                    // Info
                    Section {
                        HStack {
                            Text("知恵袋の数")
                            Spacer()
                            Text("\(vm.wisdoms.count)個")
                                .foregroundStyle(Color(hex: AppDesign.textSecondary))
                        }
                        HStack {
                            Text("カテゴリ数")
                            Spacer()
                            Text("\(vm.categories.count)")
                                .foregroundStyle(Color(hex: AppDesign.textSecondary))
                        }
                        HStack {
                            Text("お気に入り数")
                            Spacer()
                            Text("\(vm.favorites.count)個")
                                .foregroundStyle(Color(hex: AppDesign.textSecondary))
                        }
                    } header: {
                        Text("データ")
                    }
                    .listRowBackground(Color(hex: AppDesign.cardBg))

                    // About
                    Section {
                        Text("毎朝おばあちゃんの知恵を1つお届けします。日本に古くから伝わる生活の知恵2,000個を収録。")
                            .font(.caption)
                            .foregroundStyle(Color(hex: AppDesign.textSecondary))
                    } header: {
                        Text("このアプリについて")
                    }
                    .listRowBackground(Color(hex: AppDesign.cardBg))
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("設定")
            .toolbarColorScheme(.light, for: .navigationBar)
            .onAppear {
                selectedHour = vm.notificationHour
                selectedMinute = vm.notificationMinute
            }
        }
    }
}
