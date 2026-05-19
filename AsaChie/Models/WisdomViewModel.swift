import SwiftUI
import UserNotifications

@MainActor
class WisdomViewModel: ObservableObject {
    @Published var wisdoms: [Wisdom] = []
    @Published var todaysWisdom: Wisdom?
    @Published var favorites: Set<Int> = []
    @Published var notificationHour: Int = 7
    @Published var notificationMinute: Int = 0
    @Published var notificationsEnabled: Bool = true

    private let favKey = "asachie_favorites"
    private let hourKey = "asachie_hour"
    private let minuteKey = "asachie_minute"
    private let enabledKey = "asachie_enabled"
    private let lastDateKey = "asachie_last_date"
    private let lastIdKey = "asachie_last_id"

    init() {
        loadWisdoms()
        loadSettings()
        pickTodaysWisdom()
    }

    private func loadWisdoms() {
        guard let url = Bundle.main.url(forResource: "wisdom_data", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode([Wisdom].self, from: data)
        else { return }
        wisdoms = decoded
    }

    private func loadSettings() {
        let ud = UserDefaults.standard
        if let favData = ud.data(forKey: favKey),
           let saved = try? JSONDecoder().decode(Set<Int>.self, from: favData) {
            favorites = saved
        }
        notificationHour = ud.object(forKey: hourKey) as? Int ?? 7
        notificationMinute = ud.object(forKey: minuteKey) as? Int ?? 0
        notificationsEnabled = ud.object(forKey: enabledKey) as? Bool ?? true
    }

    func pickTodaysWisdom() {
        let today = dateString()
        let ud = UserDefaults.standard

        if ud.string(forKey: lastDateKey) == today, let lastId = ud.object(forKey: lastIdKey) as? Int {
            todaysWisdom = wisdoms.first { $0.id == lastId }
        } else {
            // Day-based deterministic pick (different each day, cycles through all 2000)
            let daysSinceEpoch = Calendar.current.dateComponents([.day], from: Date(timeIntervalSince1970: 0), to: Date()).day ?? 0
            let index = daysSinceEpoch % max(wisdoms.count, 1)
            todaysWisdom = wisdoms.isEmpty ? nil : wisdoms[index]
            ud.set(today, forKey: lastDateKey)
            ud.set(todaysWisdom?.id, forKey: lastIdKey)
        }
    }

    func toggleFavorite(_ wisdom: Wisdom) {
        if favorites.contains(wisdom.id) {
            favorites.remove(wisdom.id)
        } else {
            favorites.insert(wisdom.id)
        }
        saveFavorites()
    }

    func isFavorite(_ wisdom: Wisdom) -> Bool {
        favorites.contains(wisdom.id)
    }

    var favoriteWisdoms: [Wisdom] {
        wisdoms.filter { favorites.contains($0.id) }
    }

    var categories: [String] {
        Array(Set(wisdoms.map(\.category))).sorted()
    }

    func wisdoms(for category: String) -> [Wisdom] {
        wisdoms.filter { $0.category == category }
    }

    // MARK: - Notifications
    func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            DispatchQueue.main.async {
                self.notificationsEnabled = granted
                self.saveSettings()
                if granted { self.scheduleDailyNotification() }
            }
        }
    }

    func scheduleDailyNotification() {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ["asachie_daily"])

        guard notificationsEnabled else { return }

        // Pick tomorrow's wisdom
        let daysSinceEpoch = Calendar.current.dateComponents([.day], from: Date(timeIntervalSince1970: 0), to: Date()).day ?? 0
        let index = (daysSinceEpoch + 1) % max(wisdoms.count, 1)
        let wisdom = wisdoms.isEmpty ? nil : wisdoms[index]

        let content = UNMutableNotificationContent()
        content.title = "おばあちゃんの知恵袋"
        content.subtitle = wisdom?.title ?? "今日の知恵"
        content.body = wisdom?.content ?? ""
        content.sound = .default

        var dateComponents = DateComponents()
        dateComponents.hour = notificationHour
        dateComponents.minute = notificationMinute

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "asachie_daily", content: content, trigger: trigger)
        center.add(request)
    }

    func updateNotificationTime(hour: Int, minute: Int) {
        notificationHour = hour
        notificationMinute = minute
        saveSettings()
        scheduleDailyNotification()
    }

    private func saveFavorites() {
        if let data = try? JSONEncoder().encode(favorites) {
            UserDefaults.standard.set(data, forKey: favKey)
        }
    }

    private func saveSettings() {
        let ud = UserDefaults.standard
        ud.set(notificationHour, forKey: hourKey)
        ud.set(notificationMinute, forKey: minuteKey)
        ud.set(notificationsEnabled, forKey: enabledKey)
    }

    private func dateString() -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: Date())
    }
}
