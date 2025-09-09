import Foundation
import CoreData

@objc(ReminderCategory)
public class ReminderCategory: NSManagedObject {
    
}

extension ReminderCategory {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<ReminderCategory> {
        return NSFetchRequest<ReminderCategory>(entityName: "ReminderCategory")
    }
    
    @NSManaged public var id: UUID?
    @NSManaged public var name: String?
    @NSManaged public var color: String?
    @NSManaged public var icon: String?
    @NSManaged public var createdDate: Date?
    @NSManaged public var reminders: NSSet?
    
    public var wrappedName: String {
        name ?? "Unnamed Category"
    }
    
    public var wrappedColor: String {
        color ?? "blue"
    }
    
    public var wrappedIcon: String {
        icon ?? "folder"
    }
    
    public var reminderArray: [Reminder] {
        let set = reminders as? Set<Reminder> ?? []
        return set.sorted { $0.createdDate ?? Date() < $1.createdDate ?? Date() }
    }
    
    public var incompleteReminders: [Reminder] {
        reminderArray.filter { !$0.isCompleted }
    }
    
    public var completedReminders: [Reminder] {
        reminderArray.filter { $0.isCompleted }
    }
}

// MARK: Generated accessors for reminders
extension ReminderCategory {
    @objc(addRemindersObject:)
    @NSManaged public func addToReminders(_ value: Reminder)
    
    @objc(removeRemindersObject:)
    @NSManaged public func removeFromReminders(_ value: Reminder)
    
    @objc(addReminders:)
    @NSManaged public func addToReminders(_ values: NSSet)
    
    @objc(removeReminders:)
    @NSManaged public func removeFromReminders(_ values: NSSet)
}
