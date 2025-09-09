import Foundation
import CoreData
import SwiftUI

class ReminderViewModel: ObservableObject {
    private let persistenceController = PersistenceController.shared
    private let notificationManager = NotificationManager.shared
    
    @Published var reminders: [Reminder] = []
    @Published var categories: [ReminderCategory] = []
    @Published var selectedCategory: ReminderCategory?
    @Published var searchText = ""
    @Published var showCompleted = false
    @Published var sortBy: SortOption = .dueDate
    @Published var filterBy: FilterOption = .all
    
    private var context: NSManagedObjectContext {
        persistenceController.container.viewContext
    }
    
    enum SortOption: String, CaseIterable {
        case dueDate = "Due Date"
        case priority = "Priority"
        case title = "Title"
        case createdDate = "Created Date"
    }
    
    enum FilterOption: String, CaseIterable {
        case all = "All"
        case today = "Today"
        case thisWeek = "This Week"
        case overdue = "Overdue"
        case noDueDate = "No Due Date"
    }
    
    init() {
        fetchCategories()
        fetchReminders()
    }
    
    // MARK: - Fetch Methods
    
    func fetchReminders() {
        let request: NSFetchRequest<Reminder> = Reminder.fetchRequest()
        
        // Build predicates
        var predicates: [NSPredicate] = []
        
        // Search filter
        if !searchText.isEmpty {
            let searchPredicate = NSPredicate(
                format: "title CONTAINS[cd] %@ OR notes CONTAINS[cd] %@ OR tags CONTAINS[cd] %@",
                searchText, searchText, searchText
            )
            predicates.append(searchPredicate)
        }
        
        // Completion filter
        if !showCompleted {
            predicates.append(NSPredicate(format: "isCompleted == NO"))
        }
        
        // Category filter
        if let selectedCategory = selectedCategory {
            predicates.append(NSPredicate(format: "category == %@", selectedCategory))
        }
        
        // Date filter
        let calendar = Calendar.current
        let now = Date()
        
        switch filterBy {
        case .today:
            let startOfDay = calendar.startOfDay(for: now)
            let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!
            predicates.append(NSPredicate(format: "dueDate >= %@ AND dueDate < %@", startOfDay as NSDate, endOfDay as NSDate))
            
        case .thisWeek:
            let startOfWeek = calendar.dateInterval(of: .weekOfYear, for: now)?.start ?? now
            let endOfWeek = calendar.date(byAdding: .weekOfYear, value: 1, to: startOfWeek)!
            predicates.append(NSPredicate(format: "dueDate >= %@ AND dueDate < %@", startOfWeek as NSDate, endOfWeek as NSDate))
            
        case .overdue:
            predicates.append(NSPredicate(format: "dueDate < %@ AND isCompleted == NO", now as NSDate))
            
        case .noDueDate:
            predicates.append(NSPredicate(format: "dueDate == nil"))
            
        case .all:
            break
        }
        
        // Combine predicates
        if !predicates.isEmpty {
            request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: predicates)
        }
        
        // Sort descriptors
        switch sortBy {
        case .dueDate:
            request.sortDescriptors = [
                NSSortDescriptor(keyPath: \Reminder.dueDate, ascending: true),
                NSSortDescriptor(keyPath: \Reminder.createdDate, ascending: false)
            ]
        case .priority:
            request.sortDescriptors = [
                NSSortDescriptor(keyPath: \Reminder.priority, ascending: false),
                NSSortDescriptor(keyPath: \Reminder.dueDate, ascending: true)
            ]
        case .title:
            request.sortDescriptors = [NSSortDescriptor(keyPath: \Reminder.title, ascending: true)]
        case .createdDate:
            request.sortDescriptors = [NSSortDescriptor(keyPath: \Reminder.createdDate, ascending: false)]
        }
        
        do {
            reminders = try context.fetch(request)
        } catch {
            print("Error fetching reminders: \(error)")
        }
    }
    
    func fetchCategories() {
        let request: NSFetchRequest<ReminderCategory> = ReminderCategory.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \ReminderCategory.name, ascending: true)]
        
        do {
            categories = try context.fetch(request)
        } catch {
            print("Error fetching categories: \(error)")
        }
    }
    
    // MARK: - CRUD Operations
    
    func addReminder(
        title: String,
        notes: String = "",
        dueDate: Date? = nil,
        priority: Priority = .none,
        category: ReminderCategory? = nil,
        tags: [String] = [],
        repeatType: RepeatType = .none,
        repeatInterval: Int = 1,
        color: String = "blue"
    ) {
        let reminder = Reminder(context: context)
        reminder.id = UUID()
        reminder.title = title
        reminder.notes = notes
        reminder.dueDate = dueDate
        reminder.priority = Int16(priority.rawValue)
        reminder.createdDate = Date()
        reminder.isCompleted = false
        reminder.category = category
        reminder.tags = tags.joined(separator: ",")
        reminder.repeatType = repeatType.rawValue
        reminder.repeatInterval = Int16(repeatInterval)
        reminder.color = color
        
        save()
        
        // Schedule notification if due date is set
        if dueDate != nil {
            notificationManager.scheduleNotification(for: reminder)
        }
        
        fetchReminders()
    }
    
    func updateReminder(
        _ reminder: Reminder,
        title: String,
        notes: String,
        dueDate: Date?,
        priority: Priority,
        category: ReminderCategory?,
        tags: [String],
        repeatType: RepeatType,
        repeatInterval: Int,
        color: String
    ) {
        reminder.title = title
        reminder.notes = notes
        reminder.dueDate = dueDate
        reminder.priority = Int16(priority.rawValue)
        reminder.category = category
        reminder.tags = tags.joined(separator: ",")
        reminder.repeatType = repeatType.rawValue
        reminder.repeatInterval = Int16(repeatInterval)
        reminder.color = color
        
        save()
        
        // Update notification
        if let dueDate = dueDate {
            notificationManager.scheduleNotification(for: reminder)
        } else if let notificationID = reminder.notificationID {
            notificationManager.cancelNotification(identifier: notificationID)
            reminder.notificationID = nil
        }
        
        fetchReminders()
    }
    
    func toggleReminderCompletion(_ reminder: Reminder) {
        reminder.isCompleted.toggle()
        reminder.completedDate = reminder.isCompleted ? Date() : nil
        
        // Cancel notification if completed
        if reminder.isCompleted, let notificationID = reminder.notificationID {
            notificationManager.cancelNotification(identifier: notificationID)
        } else if !reminder.isCompleted && reminder.dueDate != nil {
            notificationManager.scheduleNotification(for: reminder)
        }
        
        save()
        fetchReminders()
    }
    
    func deleteReminder(_ reminder: Reminder) {
        persistenceController.deleteReminder(reminder)
        fetchReminders()
    }
    
    func addCategory(name: String, color: String, icon: String) {
        let category = ReminderCategory(context: context)
        category.id = UUID()
        category.name = name
        category.color = color
        category.icon = icon
        category.createdDate = Date()
        
        save()
        fetchCategories()
    }
    
    func updateCategory(_ category: ReminderCategory, name: String, color: String, icon: String) {
        category.name = name
        category.color = color
        category.icon = icon
        
        save()
        fetchCategories()
    }
    
    func deleteCategory(_ category: ReminderCategory) {
        persistenceController.deleteCategory(category)
        fetchCategories()
        fetchReminders()
    }
    
    private func save() {
        persistenceController.save()
    }
    
    // MARK: - Helper Methods
    
    func getRemindersDueToday() -> [Reminder] {
        let calendar = Calendar.current
        let today = Date()
        let startOfDay = calendar.startOfDay(for: today)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!
        
        return reminders.filter { reminder in
            guard let dueDate = reminder.dueDate else { return false }
            return dueDate >= startOfDay && dueDate < endOfDay && !reminder.isCompleted
        }
    }
    
    func getOverdueReminders() -> [Reminder] {
        let now = Date()
        return reminders.filter { reminder in
            guard let dueDate = reminder.dueDate else { return false }
            return dueDate < now && !reminder.isCompleted
        }
    }
    
    func getUpcomingReminders() -> [Reminder] {
        let calendar = Calendar.current
        let now = Date()
        let weekFromNow = calendar.date(byAdding: .weekOfYear, value: 1, to: now)!
        
        return reminders.filter { reminder in
            guard let dueDate = reminder.dueDate else { return false }
            return dueDate > now && dueDate <= weekFromNow && !reminder.isCompleted
        }
    }
    
    func getCategoryCount(_ category: ReminderCategory) -> Int {
        return category.incompleteReminders.count
    }
    
    func clearCompletedReminders() {
        let completedReminders = reminders.filter { $0.isCompleted }
        for reminder in completedReminders {
            deleteReminder(reminder)
        }
    }
}
