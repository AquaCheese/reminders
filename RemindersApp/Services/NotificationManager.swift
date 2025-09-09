import Foundation
import UserNotifications
import UIKit

class NotificationManager: NSObject, ObservableObject {
    static let shared = NotificationManager()
    
    @Published var isAuthorized = false
    
    override init() {
        super.init()
        checkAuthorizationStatus()
    }
    
    func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            DispatchQueue.main.async {
                self.isAuthorized = granted
            }
            
            if granted {
                print("Notification permission granted")
            } else if let error = error {
                print("Notification permission error: \(error.localizedDescription)")
            }
        }
    }
    
    func checkAuthorizationStatus() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                self.isAuthorized = settings.authorizationStatus == .authorized
            }
        }
    }
    
    func scheduleNotification(for reminder: Reminder) {
        guard isAuthorized, let dueDate = reminder.dueDate else { return }
        
        // Cancel existing notification if any
        if let existingID = reminder.notificationID {
            cancelNotification(identifier: existingID)
        }
        
        let content = UNMutableNotificationContent()
        content.title = "Reminder"
        content.body = reminder.wrappedTitle
        content.sound = .default
        content.badge = 1
        
        // Add subtitle if notes exist
        if !reminder.wrappedNotes.isEmpty {
            content.subtitle = reminder.wrappedNotes
        }
        
        // Set category for actions
        content.categoryIdentifier = "REMINDER_CATEGORY"
        
        // Add user info for handling
        content.userInfo = [
            "reminderID": reminder.id?.uuidString ?? "",
            "title": reminder.wrappedTitle
        ]
        
        // Calculate trigger date
        let triggerDate = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: dueDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: triggerDate, repeats: false)
        
        // Create unique identifier
        let identifier = UUID().uuidString
        reminder.notificationID = identifier
        
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling notification: \(error.localizedDescription)")
            } else {
                print("Notification scheduled for: \(dueDate)")
            }
        }
        
        // Schedule recurring notifications if needed
        if reminder.repeatFrequency != .none {
            scheduleRecurringNotifications(for: reminder)
        }
    }
    
    private func scheduleRecurringNotifications(for reminder: Reminder) {
        guard let dueDate = reminder.dueDate else { return }
        
        let calendar = Calendar.current
        var nextDate = dueDate
        
        // Schedule up to 10 future notifications
        for _ in 1...10 {
            switch reminder.repeatFrequency {
            case .daily:
                nextDate = calendar.date(byAdding: .day, value: Int(reminder.repeatInterval), to: nextDate) ?? nextDate
            case .weekly:
                nextDate = calendar.date(byAdding: .weekOfYear, value: Int(reminder.repeatInterval), to: nextDate) ?? nextDate
            case .monthly:
                nextDate = calendar.date(byAdding: .month, value: Int(reminder.repeatInterval), to: nextDate) ?? nextDate
            case .yearly:
                nextDate = calendar.date(byAdding: .year, value: Int(reminder.repeatInterval), to: nextDate) ?? nextDate
            default:
                break
            }
            
            let content = UNMutableNotificationContent()
            content.title = "Recurring Reminder"
            content.body = reminder.wrappedTitle
            content.sound = .default
            content.badge = 1
            content.categoryIdentifier = "REMINDER_CATEGORY"
            
            if !reminder.wrappedNotes.isEmpty {
                content.subtitle = reminder.wrappedNotes
            }
            
            content.userInfo = [
                "reminderID": reminder.id?.uuidString ?? "",
                "title": reminder.wrappedTitle,
                "isRecurring": true
            ]
            
            let triggerDate = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: nextDate)
            let trigger = UNCalendarNotificationTrigger(dateMatching: triggerDate, repeats: false)
            
            let identifier = UUID().uuidString
            let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
            
            UNUserNotificationCenter.current().add(request) { error in
                if let error = error {
                    print("Error scheduling recurring notification: \(error.localizedDescription)")
                }
            }
        }
    }
    
    func cancelNotification(identifier: String) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier])
        UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [identifier])
    }
    
    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
    }
    
    func setupNotificationCategories() {
        // Complete action
        let completeAction = UNNotificationAction(
            identifier: "COMPLETE_ACTION",
            title: "Mark Complete",
            options: []
        )
        
        // Snooze action
        let snoozeAction = UNNotificationAction(
            identifier: "SNOOZE_ACTION",
            title: "Snooze 10 min",
            options: []
        )
        
        // View action
        let viewAction = UNNotificationAction(
            identifier: "VIEW_ACTION",
            title: "View",
            options: [.foreground]
        )
        
        let category = UNNotificationCategory(
            identifier: "REMINDER_CATEGORY",
            actions: [completeAction, snoozeAction, viewAction],
            intentIdentifiers: [],
            options: []
        )
        
        UNUserNotificationCenter.current().setNotificationCategories([category])
    }
    
    func handleNotificationAction(response: UNNotificationResponse) {
        let userInfo = response.notification.request.content.userInfo
        guard let reminderIDString = userInfo["reminderID"] as? String,
              let reminderID = UUID(uuidString: reminderIDString) else { return }
        
        switch response.actionIdentifier {
        case "COMPLETE_ACTION":
            markReminderComplete(id: reminderID)
        case "SNOOZE_ACTION":
            snoozeReminder(id: reminderID, minutes: 10)
        case "VIEW_ACTION":
            // Handle opening the app to specific reminder
            break
        default:
            break
        }
    }
    
    private func markReminderComplete(id: UUID) {
        let context = PersistenceController.shared.container.viewContext
        let request: NSFetchRequest<Reminder> = Reminder.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        
        do {
            let reminders = try context.fetch(request)
            if let reminder = reminders.first {
                reminder.isCompleted = true
                reminder.completedDate = Date()
                try context.save()
            }
        } catch {
            print("Error marking reminder complete: \(error)")
        }
    }
    
    private func snoozeReminder(id: UUID, minutes: Int) {
        let context = PersistenceController.shared.container.viewContext
        let request: NSFetchRequest<Reminder> = Reminder.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        
        do {
            let reminders = try context.fetch(request)
            if let reminder = reminders.first {
                reminder.dueDate = Calendar.current.date(byAdding: .minute, value: minutes, to: Date())
                try context.save()
                scheduleNotification(for: reminder)
            }
        } catch {
            print("Error snoozing reminder: \(error)")
        }
    }
    
    func getPendingNotifications(completion: @escaping ([UNNotificationRequest]) -> Void) {
        UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
            DispatchQueue.main.async {
                completion(requests)
            }
        }
    }
}
