import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            ReminderListView()
                .tabItem {
                    Image(systemName: "checklist")
                    Text("Reminders")
                }
            
            SettingsView()
                .tabItem {
                    Image(systemName: "gear")
                    Text("Settings")
                }
        }
        .accentColor(.blue)
    }
}

#Preview {
    ContentView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
