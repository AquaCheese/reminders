import Foundation
import CoreData

@objc(Reminder)
public class Reminder: NSManagedObject {
    
}

extension Reminder {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<Reminder> {
        return NSFetchRequest<Reminder>(entityName: "Reminder")
    }
    
    @NSManaged public var id: UUID?
    @NSManaged public var title: String?
    @NSManaged public var notes: String?
    @NSManaged public var dueDate: Date?
    @NSManaged public var isCompleted: Bool
    @NSManaged public var priority: Int16
    @NSManaged public var createdDate: Date?
    @NSManaged public var completedDate: Date?
    @NSManaged public var repeatType: String?
    @NSManaged public var repeatInterval: Int16
    @NSManaged public var reminderTime: Date?
    @NSManaged public var notificationID: String?
    @NSManaged public var category: ReminderCategory?
    @NSManaged public var tags: String?
    @NSManaged public var location: String?
    @NSManaged public var url: String?
    @NSManaged public var color: String?
    
    public var wrappedTitle: String {
        title ?? "Untitled Reminder"
    }
    
    public var wrappedNotes: String {
        notes ?? ""
    }
    
    public var wrappedTags: [String] {
        (tags ?? "").components(separatedBy: ",").filter { !$0.isEmpty }
    }
    
    public var priorityLevel: Priority {
        Priority(rawValue: Int(priority)) ?? .none
    }
    
    public var repeatFrequency: RepeatType {
        RepeatType(rawValue: repeatType ?? "none") ?? .none
    }
}

// MARK: - Enums
enum Priority: Int, CaseIterable, Identifiable {
    case none = 0
    case low = 1
    case medium = 2
    case high = 3
    
    var id: Int { rawValue }
    
    var title: String {
        switch self {
        case .none: return "None"
        case .low: return "Low"
        case .medium: return "Medium"
        case .high: return "High"
        }
    }
    
    var color: String {
        switch self {
        case .none: return "gray"
        case .low: return "blue"
        case .medium: return "orange"
        case .high: return "red"
        }
    }
}

enum RepeatType: String, CaseIterable, Identifiable {
    case none = "none"
    case daily = "daily"
    case weekly = "weekly"
    case monthly = "monthly"
    case yearly = "yearly"
    case custom = "custom"
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .none: return "Never"
        case .daily: return "Daily"
        case .weekly: return "Weekly"
        case .monthly: return "Monthly"
        case .yearly: return "Yearly"
        case .custom: return "Custom"
        }
    }
}
