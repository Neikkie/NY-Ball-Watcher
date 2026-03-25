//
//  NotificationManager.swift
//  NY Powerball
//
//  Created by Shanique Beckford on 3/11/26.
//

import Foundation
import UserNotifications
import Combine

class NotificationManager: ObservableObject {
    @Published var isEnabled: Bool {
        didSet {
            UserDefaults.standard.set(isEnabled, forKey: "notificationsEnabled")
            if isEnabled {
                requestPermission()
                scheduleDrawingReminders()
            } else {
                cancelAllNotifications()
            }
        }
    }
    
    @Published var reminderTime: Int {
        didSet {
            UserDefaults.standard.set(reminderTime, forKey: "reminderTime")
            if isEnabled {
                scheduleDrawingReminders()
            }
        }
    }
    
    init() {
        self.isEnabled = UserDefaults.standard.bool(forKey: "notificationsEnabled")
        self.reminderTime = UserDefaults.standard.integer(forKey: "reminderTime")
        
        // Default to 1 hour before if not set
        if reminderTime == 0 {
            reminderTime = 60
        }
    }
    
    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            DispatchQueue.main.async {
                if !granted {
                    self.isEnabled = false
                }
            }
        }
    }
    
    func scheduleDrawingReminders() {
        cancelAllNotifications()
        
        guard isEnabled else { return }
        
        // Get next drawing dates
        let nextDrawings = NextDrawingHelper.getNextDrawings()
        
        for drawingDate in nextDrawings.prefix(5) {
            // Schedule notification before the drawing
            let reminderDate = Calendar.current.date(byAdding: .minute, value: -reminderTime, to: drawingDate)
            
            guard let reminderDate = reminderDate, reminderDate > Date() else { continue }
            
            let content = UNMutableNotificationContent()
            content.title = "Powerball Drawing Soon!"
            content.body = "The next Powerball drawing is in \(reminderTime) minutes"
            content.sound = .default
            content.badge = 1
            
            let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: reminderDate)
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            
            let request = UNNotificationRequest(identifier: "drawing-\(drawingDate.timeIntervalSince1970)", content: content, trigger: trigger)
            
            UNUserNotificationCenter.current().add(request) { error in
                if let error = error {
                    print("Error scheduling notification: \(error)")
                }
            }
        }
    }
    
    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
    
    func checkPermissionStatus(completion: @escaping (Bool) -> Void) {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                completion(settings.authorizationStatus == .authorized)
            }
        }
    }
}
