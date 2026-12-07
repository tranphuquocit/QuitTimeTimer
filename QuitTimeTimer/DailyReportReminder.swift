import AppKit
import UserNotifications

final class DailyReportReminder: NSObject, NSApplicationDelegate, UNUserNotificationCenterDelegate {
    private let notificationID = "daily-report"
    private let confirmationActionID = "daily-report-ok"
    private let reportDateKey = "daily-report-date"
    private let lastReminderKey = "daily-report-last-reminder"
    private let confirmedReportKey = "daily-report-confirmed"
    private let defaults = UserDefaults.standard
    private var timer: Timer?

    func applicationWillFinishLaunching(_ notification: Notification) {
        let center = UNUserNotificationCenter.current()
        center.delegate = self
        let confirm = UNNotificationAction(identifier: confirmationActionID, title: "OK")
        let category = UNNotificationCategory(identifier: notificationID,
                                              actions: [confirm], intentIdentifiers: [])
        center.setNotificationCategories([category])
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        Task {
            await WorkNotificationScheduler.requestPermission()
            WorkNotificationScheduler.scheduleWeekdayNotifications()
            updateReminder()
        }
    }

    static func nextReminder(at now: Date, lastReminder: Date?, confirmedReport: Date?,
                             calendar: Calendar) -> Date {
        let today = calendar.date(bySettingHour: 16, minute: 0, second: 0, of: now)!
        let nextWorkday = WorkSchedule.nextWorkday(after: now, calendar: calendar)
        let nextWorkdayReminder = calendar.date(bySettingHour: 16, minute: 0, second: 0, of: nextWorkday)!

        guard WorkSchedule.isWorkday(now, calendar: calendar),
              !calendar.isDate(now, inSameDayAs: confirmedReport ?? .distantPast) else {
            return nextWorkdayReminder
        }

        let earliest = max(now, today)
        guard let lastReminder, lastReminder >= today,
              calendar.isDate(lastReminder, inSameDayAs: now) else {
            return earliest
        }

        let next = max(earliest, lastReminder.addingTimeInterval(5 * 60))
        return calendar.isDate(next, inSameDayAs: now) ? next : nextWorkdayReminder
    }

    private func updateReminder() {
        let now = Date()
        let calendar = Calendar.current
        let confirmedReport = defaults.object(forKey: confirmedReportKey) as? Date
        var lastReminder = defaults.object(forKey: lastReminderKey) as? Date
        var next = Self.nextReminder(at: now, lastReminder: lastReminder,
                                     confirmedReport: confirmedReport, calendar: calendar)
        if next <= now {
            sendReminder(at: now)
            lastReminder = now
            next = Self.nextReminder(at: now, lastReminder: lastReminder,
                                     confirmedReport: confirmedReport, calendar: calendar)
        }

        timer?.invalidate()
        let nextTimer = Timer(fire: next, interval: 0, repeats: false) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.updateReminder()
            }
        }
        RunLoop.main.add(nextTimer, forMode: .common)
        timer = nextTimer
    }

    private func sendReminder(at now: Date) {
        defaults.set(now, forKey: lastReminderKey)
        let content = UNMutableNotificationContent()
        content.title = "Hãy báo cáo công việc hàng ngày đi."
        content.sound = .default
        content.categoryIdentifier = notificationID
        content.userInfo = [reportDateKey: now.timeIntervalSinceReferenceDate]

        let center = UNUserNotificationCenter.current()
        center.removeDeliveredNotifications(withIdentifiers: [notificationID])
        center.add(UNNotificationRequest(identifier: notificationID, content: content, trigger: nil))
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        if notification.request.identifier == notificationID,
           let confirmedReport = defaults.object(forKey: confirmedReportKey) as? Date,
           let reportDate = reportDate(for: notification),
           Calendar.current.isDate(confirmedReport, inSameDayAs: reportDate) {
            return []
        }
        return [.banner, .list, .sound]
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse) async {
        let notification = response.notification
        guard response.actionIdentifier == confirmationActionID,
              notification.request.identifier == notificationID,
              let reportDate = reportDate(for: notification),
              Calendar.current.isDateInToday(reportDate) else { return }

        defaults.set(reportDate, forKey: confirmedReportKey)
        center.removePendingNotificationRequests(withIdentifiers: [notificationID])
        center.removeDeliveredNotifications(withIdentifiers: [notificationID])
        updateReminder()
    }

    private func reportDate(for notification: UNNotification) -> Date? {
        guard let timestamp = notification.request.content.userInfo[reportDateKey] as? TimeInterval else {
            return nil
        }
        return Date(timeIntervalSinceReferenceDate: timestamp)
    }
}
