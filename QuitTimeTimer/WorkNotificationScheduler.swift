import Foundation
import UserNotifications

enum WorkNotificationScheduler {
    static func requestPermission() async {
        _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
    }

    static func scheduleWeekdayNotifications() {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ["quit-time-lunch", "quit-time-home"])

        for (id, hour, title, body) in [
            ("quit-time-lunch", 12, "Nghỉ trưa thôi anh ơi", "Đã 12:00 rồi."),
            ("quit-time-home", 17, "Dọn đồ về thôi anh ơi", "Đã 17:00 rồi.")
        ] {
            let content = UNMutableNotificationContent()
            content.title = title
            content.body = body
            content.sound = .default
            for weekday in 2...6 {
                var components = DateComponents()
                components.hour = hour
                components.minute = 0
                components.weekday = weekday
                let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
                center.add(UNNotificationRequest(identifier: "\(id)-\(weekday)", content: content, trigger: trigger))
            }
        }
    }
}
