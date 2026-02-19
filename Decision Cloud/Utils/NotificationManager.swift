import UserNotifications

final class NotificationManager {
    static let shared = NotificationManager()
    private init() {}
    
    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }
    
    func scheduleZeusReminder(frequency: AppSettings.NotificationFrequency) {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        guard frequency != .off else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "Zeus reminds…"
        content.body = "You have open decisions awaiting your fate."
        content.sound = .default
        
        let hours: Int = frequency == .rare ? 72 : 24
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: TimeInterval(hours * 3600), repeats: true)
        let request = UNNotificationRequest(identifier: "zeus_reminder", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }
}
