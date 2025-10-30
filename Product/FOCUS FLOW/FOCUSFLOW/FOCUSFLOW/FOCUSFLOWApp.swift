//
//  FOCUSFLOWApp.swift
//  FOCUSFLOW
//
//  Created by Leah Liang on 22/8/2567 BE.
//

import SwiftUI
import UserNotifications

@main
struct FocusFlowApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @State private var isActive = false  // controls whether the splash screen is showing
    @State private var isUserCreated = false  // tracks if the user has been created or logged in
    @State private var userEmail: String? = nil  // stores the logged-in user's email
    @State private var user_ID: Int? = nil  // stores the logged-in user's ID

    var body: some Scene {
        WindowGroup {
            if isActive {
                if isUserCreated {
                    ContentView()  // main content if user is authenticated
                } else {
                    CreateUserView(isAuthenticated: $isUserCreated, userEmail: $userEmail, user_ID: $user_ID)
                }
            } else {
                SplashScreenView()
                    .onAppear {
                        // show the splash screen for 3 seconds
                        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                            withAnimation {
                                self.isActive = true
                            }
                        }
                    }
            }
        }
    }
}


class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    func testNotification() {
        let content = UNMutableNotificationContent()
        content.title = "Test Notification"
        content.body = "This is a test notification."
        content.sound = .default
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 10, repeats: false)
        
        let request = UNNotificationRequest(identifier: "test-notification", content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Failed to schedule test notification: \(error.localizedDescription)")
            } else {
                print("Test notification scheduled.")
            }
        }
    }
    
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if granted {
                print("Notification permission granted.")
            } else if let error = error {
                print("Failed to request notification permission: \(error.localizedDescription)")
            }
        }
        return true
    }
}

