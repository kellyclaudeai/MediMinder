import Foundation
import UserNotifications

class NotificationManager {
    static let shared = NotificationManager()
    
    private init() {}
    
    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if granted {
                print("Notification permission granted")
            } else if let error = error {
                print("Notification permission error: \(error)")
            }
        }
    }
    
    func scheduleReminders(for medication: Medication) {
        let calendar = Calendar.current
        
        for timeComponent in medication.times {
            guard let hour = timeComponent.hour, let minute = timeComponent.minute else { continue }
            
            var dateComponents = DateComponents()
            dateComponents.hour = hour
            dateComponents.minute = minute
            
            let content = UNMutableNotificationContent()
            content.title = "Time for \(medication.name)"
            content.body = "Take \(medication.dosage)"
            content.sound = .default
            content.categoryIdentifier = "MEDICATION_REMINDER"
            content.userInfo = ["medicationId": medication.id.uuidString]
            
            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
            let identifier = "\(medication.id.uuidString)-\(hour)-\(minute)"
            let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
            
            UNUserNotificationCenter.current().add(request) { error in
                if let error = error {
                    print("Error scheduling notification: \(error)")
                }
            }
        }
    }
    
    func cancelReminders(for medicationId: UUID) {
        UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
            let identifiers = requests
                .filter { $0.content.userInfo["medicationId"] as? String == medicationId.uuidString }
                .map { $0.identifier }
            
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: identifiers)
        }
    }
    
    func setupNotificationActions() {
        let takenAction = UNNotificationAction(identifier: "TAKEN", title: "Taken", options: [])
        let skipAction = UNNotificationAction(identifier: "SKIP", title: "Skip", options: [])
        let category = UNNotificationCategory(identifier: "MEDICATION_REMINDER",
                                             actions: [takenAction, skipAction],
                                             intentIdentifiers: [],
                                             options: [])
        
        UNUserNotificationCenter.current().setNotificationCategories([category])
    }
}
