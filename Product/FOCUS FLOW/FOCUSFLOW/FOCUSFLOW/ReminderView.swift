//
//  reminderview.swift
//  FOCUSFLOW
//
//  Created by Leah Liang on 27/8/2567 BE.
//

import SwiftUI
import Foundation
import UserNotifications

struct Reminder: Identifiable, Codable {
    let id: Int
    var title: String
    var date: Date // the main date when the reminder is supposed to happen
    var alertTime: Date? // optional alert time (when the notification should go off)
    
    enum CodingKeys: String, CodingKey {
        case id = "id"
        case title = "title"
        case date = "date"
        case alertTime = "alertTime"
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(Int.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        
        // decoding the main reminder date (backend gives it as a string)
        let dateString = try container.decode(String.self, forKey: .date)
        let dateFormatter = DateFormatter()
        dateFormatter.calendar = Calendar(identifier: .gregorian)
        dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss" // matches backend datetime format
        dateFormatter.timeZone = TimeZone(identifier: "Asia/Kuala_Lumpur") // making sure the timezone is correct
        
        if let parsedDate = dateFormatter.date(from: dateString) {
            date = parsedDate
        } else {
            throw DecodingError.dataCorruptedError(forKey: .date, in: container, debugDescription: "bro the date format is messed up")
        }
        
        // decoding the alert time (optional, so we need to be careful)
        if let notifiedDateString = try? container.decode(String.self, forKey: .alertTime) {
            let dateFormatter = DateFormatter()
            dateFormatter.calendar = Calendar(identifier: .gregorian)
            dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss" // same format as before
            dateFormatter.timeZone = TimeZone(identifier: "Asia/Kuala_Lumpur")
            
            if let parsedNotifiedDate = dateFormatter.date(from: notifiedDateString) {
                alertTime = parsedNotifiedDate
            } else {
                alertTime = nil // if parsing fails, just assume there's no alert time
            }
        } else {
            alertTime = nil // if the backend doesn’t send an alert time, just leave it nil
        }
    }
}

struct ReminderView: View {
    @State private var selectedDate = Date() // keeps track of what date the user picked
    @State private var currentWeekStart = Calendar(identifier: .gregorian).date(from: Calendar(identifier: .gregorian).dateComponents([.yearForWeekOfYear, .weekOfYear], from: Date())) ?? Date()
    @State private var reminders: [Reminder] = [] // holds all the reminders fetched from the server
    @State private var showCreateReminderView = false // whether to show the "create reminder" screen
    @State private var reminderToEdit: Reminder? = nil // the reminder that's currently being edited (if any)
    @State private var showEditReminderView = false // whether to show the "edit reminder" screen



    var body: some View {
        VStack(spacing: -5) {
            ZStack {
                HStack(spacing: -40) {
                    ForEach(["s", "m", "t", "w", "t", "f", "s"], id: \.self) { day in
                        Text(day)
                            .font(.system(size: 18, weight: .bold))
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(.horizontal)
                HStack {
                    Button(action: { goToPreviousWeek() }) {
                        Image(systemName: "chevron.left.circle.fill")
                            .font(.system(size: 32))
                            .foregroundColor(Color("AccentColor2"))
                    }
                    Spacer()
                    Button(action: { goToNextWeek() }) {
                        Image(systemName: "chevron.right.circle.fill")
                            .font(.system(size: 32))
                            .foregroundColor(Color("AccentColor2"))
                    }
                }
                .offset(y: 20)
            }
            VStack(spacing: -10) {
                HStack(spacing: 5) {
                    ForEach(0..<7, id: \.self) { dayOffset in
                        let currentDate = Calendar(identifier: .gregorian).date(byAdding: .day, value: dayOffset, to: currentWeekStart) ?? Date()
                        VStack {
                            Text(getDayOfMonth(from: currentDate))
                                .font(.system(size: 22, weight: selectedDate == currentDate ? .bold : .regular))
                                .foregroundColor(.black)
                                .frame(width: 33, height: 33)
                                .background(selectedDate == currentDate ? Color("AccentColor") : Color.clear)
                                .cornerRadius(20)
                                .onTapGesture {
                                    selectedDate = currentDate
                                    print("Selected Date: \(selectedDate)")
                                    fetchReminders()
                                }
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding(.horizontal, 40)
            }

            Text(getFullFormattedDate(from: selectedDate))
                .font(.title2)
                .foregroundColor(.black)
                .padding()

            ScrollView {
                VStack(spacing: 20) {
                    ForEach(reminders) { reminder in
                        HStack(alignment: .top, spacing: 15) {
                            Text(getTime(from: reminder.alertTime ?? reminder.date))
                                .onAppear {
                                    print("Displayed time for reminder \(reminder.title): \(getTime(from: reminder.alertTime ?? reminder.date))")
                                }
                                .font(.system(size: 14, weight: .bold))
                                .padding(10)
                                .background(Color("AccentColor"))
                                .cornerRadius(10)
                                .foregroundColor(.white)
                                .frame(width: 70, height: 40, alignment: .center)
                                
                            VStack(alignment: .leading, spacing: 5) {
                                Text(reminder.title)
                                    .font(.headline)
                                    .foregroundColor(.black)
                            }

                            Spacer()
                        }
                        .onTapGesture {
                            reminderToEdit = reminder
                            showEditReminderView = true
                        }
                        .padding(.vertical, 8)
                        .background(Color("Grey").opacity(0.1))
                        .cornerRadius(8)
                        .padding(.horizontal)
                    }

                }
            }

            Spacer()
        }
        .onAppear {
            fetchReminders()
            testNotification()
        }
        .sheet(isPresented: $showEditReminderView) {
            if let reminderToEdit = reminderToEdit {
                EditReminderView(
                    reminder: reminderToEdit,
                    onSave: { updatedReminder in
                        if let index = reminders.firstIndex(where: { $0.id == updatedReminder.id }) {
                            reminders[index] = updatedReminder
                        }
                        updateReminder(reminder: updatedReminder)

                        // schedule notification for the updated reminder
                        if let alertTime = updatedReminder.alertTime, alertTime > Date() {
                            ReminderNotificationHelper.checkForPermissionAndDispatch(reminder: updatedReminder)
                        }
                        showEditReminderView = false
                    },

                    onDelete: { reminderId in
                        reminders.removeAll { $0.id == reminderId }
                        deleteReminder(reminderId: reminderId)
                        showEditReminderView = false
                    }
                )
            } else {
                Text("No reminder to edit.")
            }
        }


        .sheet(isPresented: $showCreateReminderView) {
            CreateReminderView()
        }
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Reminders").font(.title)
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showCreateReminderView.toggle() }) {
                    Image(systemName: "plus")
                        .foregroundColor(Color("AccentColor"))
                        .font(.system(size: 20))
                }
            }
        }
    }


    func fetchReminders() {
        let dateFormatter = DateFormatter()
        dateFormatter.calendar = Calendar(identifier: .gregorian)
        dateFormatter.dateFormat = "yyyy-MM-dd"
        let formattedDate = dateFormatter.string(from: selectedDate)

        guard let userID = UserDefaults.standard.value(forKey: "user_ID") as? Int else {
            print("User ID not found.")
            return
        }

        guard let url = URL(string: "http://127.0.0.1:5000/list_reminders?date=\(formattedDate)&user_ID=\(userID)") else {
            print("Invalid URL.")
            return
        }

        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                print("Error fetching reminders: \(error.localizedDescription)")
                return
            }

            if let data = data {
                do {
                    let fetchedReminders = try JSONDecoder().decode([Reminder].self, from: data)
                    DispatchQueue.main.async {
                        self.reminders = fetchedReminders

                        for reminder in fetchedReminders {
                            if let alertTime = reminder.alertTime, alertTime > Date() {
                                ReminderNotificationHelper.checkForPermissionAndDispatch(reminder: reminder)
                            }
                        }
                    }
                } catch {
                    print("Failed to decode reminders: \(error.localizedDescription)")
                }
            }
        }.resume()
    }

    // handles notification permission and scheduling
    struct ReminderNotificationHelper {
        static func checkForPermissionAndDispatch(reminder: Reminder) {
            let notificationCenter = UNUserNotificationCenter.current()
            
            // check notification settings
            notificationCenter.getNotificationSettings { settings in
                switch settings.authorizationStatus {
                case .authorized:
                    self.dispatchNotification(for: reminder)
                case .denied:
                    print("Notifications are denied by the user.")
                case .notDetermined:
                    // ask for permission
                    notificationCenter.requestAuthorization(options: [.alert, .sound]) { didAllow, error in
                        if didAllow {
                            self.dispatchNotification(for: reminder)
                        } else {
                            print("User denied notification permissions.")
                        }
                    }
                default:
                    return
                }
            }
        }

        static private func dispatchNotification(for reminder: Reminder) {
            guard let alertTime = reminder.alertTime else {
                print("No alert time specified for reminder.")
                return
            }

            let content = UNMutableNotificationContent()
            content.title = reminder.title
            content.body = "focusflow reminder!"
            content.sound = .default

            let dateComponents = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: alertTime)
            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)

            let identifier = "reminder-\(reminder.id)"
            let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)

            UNUserNotificationCenter.current().add(request) { error in
                if let error = error {
                    print("Error scheduling notification: \(error.localizedDescription)")
                } else {
                    print("Notification scheduled for \(reminder.title) at \(alertTime)")
                }
            }
        }
    }

    func goToPreviousWeek() {
        currentWeekStart = Calendar(identifier: .gregorian).date(byAdding: .day, value: -7, to: currentWeekStart) ?? currentWeekStart
        fetchReminders()
    }

    func goToNextWeek() {
        currentWeekStart = Calendar(identifier: .gregorian).date(byAdding: .day, value: 7, to: currentWeekStart) ?? currentWeekStart
        fetchReminders()
    }

    func getDayOfMonth(from date: Date) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.calendar = Calendar(identifier: .gregorian) // use Gregorian calendar
        dateFormatter.dateFormat = "d"
        return dateFormatter.string(from: date)
    }
    // format date as as string
    func getFullFormattedDate(from date: Date) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.calendar = Calendar(identifier: .gregorian)
        dateFormatter.dateFormat = "EEEE, d MMMM yyyy"
        return dateFormatter.string(from: date)
    }

    func getTime(from date: Date) -> String {
        let timeFormatter = DateFormatter()
        timeFormatter.calendar = Calendar(identifier: .gregorian)
        timeFormatter.timeZone = TimeZone.current // Use local timezone
        timeFormatter.dateFormat = "HH:mm" // Correct format for hours and minutes
        return timeFormatter.string(from: date)
    }


    
    func updateReminder(reminder: Reminder) {
        guard let url = URL(string: "http://127.0.0.1:5000/update_reminder_details") else {
            print("Invalid URL")
            return
        }
        let alertTimeValue: Any = reminder.alertTime != nil ? formatDateTimeForMySQL(reminder.alertTime!) : NSNull()
        
        let reminderData: [String: Any] = [
            "id": reminder.id,
            "title": reminder.title,
            "date": formatDateForMySQL(reminder.date),
            "alertTime": alertTimeValue
        ]

        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONSerialization.data(withJSONObject: reminderData)

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("Failed to update reminder: \(error.localizedDescription)")
            } else {
                print("Reminder updated successfully!")
            }
        }.resume()
    }
    func formatDateForMySQL(_ date: Date) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.calendar = Calendar(identifier: .gregorian)
        dateFormatter.dateFormat = "yyyy-MM-dd"
        return dateFormatter.string(from: date)
    }
    func deleteReminder(reminderId: Int) {
        guard let url = URL(string: "http://127.0.0.1:5000/delete_reminder") else {
            print("Invalid URL")
            return
        }

        let reminderData: [String: Any] = ["id": reminderId]

        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONSerialization.data(withJSONObject: reminderData)

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("Failed to delete reminder: \(error.localizedDescription)")
            } else {
                print("Reminder deleted successfully!")
            }
        }.resume()
    }
    func formatDateTimeForMySQL(_ date: Date) -> String {
        let dateTimeFormatter = DateFormatter()
        dateTimeFormatter.calendar = Calendar(identifier: .gregorian)
        dateTimeFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss" // datetime format in MySQL
        return dateTimeFormatter.string(from: date)
    }
    func scheduleNotifications(for reminders: [Reminder]) {
        let notificationCenter = UNUserNotificationCenter.current()

        for reminder in reminders {
            guard let alertTime = reminder.alertTime, alertTime > Date() else {
                print("Skipping reminder \(reminder.title): No valid alertTime or it's in the past.")
                continue
            }

            let content = UNMutableNotificationContent()
            content.title = reminder.title
            content.body = "It's time for your reminder!"
            content.sound = .default

            let dateComponents = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: alertTime)
            print("Scheduling notification for reminder \(reminder.title) at \(alertTime) with date components: \(dateComponents)")

            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)

            let identifier = "reminder-\(reminder.id)"
            let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)

            notificationCenter.add(request) { error in
                if let error = error {
                    print("Error scheduling notification for \(reminder.title): \(error.localizedDescription)")
                } else {
                    print("Notification scheduled for \(reminder.title) at \(alertTime)")
                }
            }
        }
    }
    func testNotification() {
        let content = UNMutableNotificationContent()
        content.title = "Test Notification"
        content.body = "This is a test notification."
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 10, repeats: false) // Trigger in 10 seconds

        let request = UNNotificationRequest(identifier: "test-notification", content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Failed to schedule test notification: \(error.localizedDescription)")
            } else {
                print("Test notification scheduled.")
            }
        }
    }




}

struct ReminderView_Previews: PreviewProvider {
    static var previews: some View {
        ReminderView()
    }
}
