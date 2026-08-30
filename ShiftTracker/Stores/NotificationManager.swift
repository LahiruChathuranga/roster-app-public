import Foundation
import UserNotifications

/// Schedules a local reminder the evening before each duty date, so she
/// gets a heads-up about tomorrow's shift. Everything happens on-device —
/// no accounts, no server, no push setup.
enum NotificationManager {
    private static let reminderHour = 20 // 8 PM the day before
    private static let reminderMinute = 0

    static func requestAuthorizationIfNeeded() {
        let center = UNUserNotificationCenter.current()
        center.getNotificationSettings { settings in
            guard settings.authorizationStatus == .notDetermined else { return }
            center.requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
        }
    }

    static func scheduleReminder(for date: Date, shift: ShiftType) {
        let calendar = Calendar.current
        guard let dayBefore = calendar.date(byAdding: .day, value: -1, to: date) else { return }

        var components = calendar.dateComponents([.year, .month, .day], from: dayBefore)
        components.hour = reminderHour
        components.minute = reminderMinute

        guard let triggerDate = calendar.date(from: components), triggerDate > Date() else {
            cancelReminder(for: date)
            return
        }

        let content = UNMutableNotificationContent()
        content.title = "Tomorrow: \(shift.code) — \(shift.name)"
        content.body = "Just a heads-up about your shift tomorrow 💕"
        content.sound = .default

        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(identifier: identifier(for: date), content: content, trigger: trigger)

        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [identifier(for: date)])
        center.add(request)
    }

    static func cancelReminder(for date: Date) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier(for: date)])
    }

    private static func identifier(for date: Date) -> String {
        "shift-reminder-\(DutyStore.dateFormatter.string(from: date))"
    }
}
