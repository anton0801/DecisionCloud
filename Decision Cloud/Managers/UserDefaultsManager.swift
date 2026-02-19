import Foundation

final class UserDefaultsManager {
    static let shared = UserDefaultsManager()
    private let decisionsKey = "decisions_v1"
    private let settingsKey = "settings_v1"
    private init() {}
    
    func saveDecisions(_ decisions: [Decision]) {
        if let data = try? JSONEncoder().encode(decisions) {
            UserDefaults.standard.set(data, forKey: decisionsKey)
        }
    }
    
    func loadDecisions() -> [Decision] {
        guard let data = UserDefaults.standard.data(forKey: decisionsKey),
              let decisions = try? JSONDecoder().decode([Decision].self, from: data)
        else { return [] }
        return decisions
    }
    
    func saveSettings(_ settings: AppSettings) {
        if let data = try? JSONEncoder().encode(settings) {
            UserDefaults.standard.set(data, forKey: settingsKey)
        }
    }
    
    func loadSettings() -> AppSettings {
        guard let data = UserDefaults.standard.data(forKey: settingsKey),
              let settings = try? JSONDecoder().decode(AppSettings.self, from: data)
        else { return AppSettings() }
        return settings
    }
}

struct AppSettings: Codable {
    var selectionMode: SelectionMode = .random
    var allowRepeat: Bool = true
    var confirmBeforeFix: Bool = true
    var notificationFrequency: NotificationFrequency = .standard
    var historyRetention: HistoryRetention = .forever
    
    enum SelectionMode: String, Codable { case random, balanced }
    enum NotificationFrequency: String, Codable { case rare, standard, off }
    enum HistoryRetention: String, Codable { case forever, monthly }
}
