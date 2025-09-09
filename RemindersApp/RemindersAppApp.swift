import SwiftUI
import UserNotifications

@main
struct RemindersAppApp: App {
    let persistenceController = PersistenceController.shared
    
    init() {
        // Request notification permissions when app launches
        NotificationManager.shared.requestNotificationPermission()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
