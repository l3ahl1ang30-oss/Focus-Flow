//
//  AppDelegate.swift
//  FOCUSFLOW
//
//  Created by Leah Liang on 24/1/2568 BE.
//

import UserNotifications

struct NotificationManager {
    static func scheduleNotification(for title: String, description: String, date: Date) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = description
        content.sound = .default

        // schedule notification at the specified date and time
        let triggerDate = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: triggerDate, repeats: false)

        let identifier = "reminder-\(UUID().uuidString)" // unique identifier for the notification
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Failed to schedule notification: \(error.localizedDescription)")
            } else {
                print("Notification scheduled for \(title) at \(date)")
            }
        }
    }
}
