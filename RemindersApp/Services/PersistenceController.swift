import CoreData
import Foundation

struct PersistenceController {
    static let shared = PersistenceController()
    
    static var preview: PersistenceController = {
        let result = PersistenceController(inMemory: true)
        let viewContext = result.container.viewContext
        
        // Create sample data for previews
        let sampleCategory = ReminderCategory(context: viewContext)
        sampleCategory.id = UUID()
        sampleCategory.name = "Personal"
        sampleCategory.color = "blue"
        sampleCategory.icon = "person"
        sampleCategory.createdDate = Date()
        
        let sampleReminder = Reminder(context: viewContext)
        sampleReminder.id = UUID()
        sampleReminder.title = "Buy groceries"
        sampleReminder.notes = "Don't forget milk and bread"
        sampleReminder.dueDate = Calendar.current.date(byAdding: .hour, value: 2, to: Date())
        sampleReminder.isCompleted = false
        sampleReminder.priority = 2
        sampleReminder.createdDate = Date()
        sampleReminder.category = sampleCategory
        sampleReminder.tags = "shopping,food"
        sampleReminder.color = "blue"
        
        do {
            try viewContext.save()
        } catch {
            // Replace this implementation with code to handle the error appropriately.
            let nsError = error as NSError
            fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
        }
        return result
    }()
    
    let container: NSPersistentContainer
    
    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "RemindersApp")
        if inMemory {
            container.persistentStoreDescriptions.first!.url = URL(fileURLWithPath: "/dev/null")
        }
        
        container.persistentStoreDescriptions.first?.setOption(true as NSNumber, forKey: NSPersistentHistoryTrackingKey)
        container.persistentStoreDescriptions.first?.setOption(true as NSNumber, forKey: NSPersistentStoreRemoteChangeNotificationPostOptionKey)
        
        container.loadPersistentStores(completionHandler: { (storeDescription, error) in
            if let error = error as NSError? {
                // Replace this implementation with code to handle the error appropriately.
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
        
        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }
    
    func save() {
        let context = container.viewContext
        
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                let nsError = error as NSError
                fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
            }
        }
    }
    
    func deleteReminder(_ reminder: Reminder) {
        // Cancel notification if exists
        if let notificationID = reminder.notificationID {
            NotificationManager.shared.cancelNotification(identifier: notificationID)
        }
        
        container.viewContext.delete(reminder)
        save()
    }
    
    func deleteCategory(_ category: ReminderCategory) {
        // Delete all reminders in this category
        for reminder in category.reminderArray {
            deleteReminder(reminder)
        }
        
        container.viewContext.delete(category)
        save()
    }
}
