import SwiftUI

struct SettingsView: View {
    @StateObject private var viewModel = ReminderViewModel()
    @StateObject private var notificationManager = NotificationManager.shared
    @State private var showingAddCategory = false
    @State private var showingCategoryDetail: ReminderCategory?
    @State private var showingClearCompletedAlert = false
    @State private var showingNotificationSettings = false
    
    var body: some View {
        NavigationView {
            List {
                // Notifications Section
                Section("Notifications") {
                    HStack {
                        Image(systemName: "bell")
                            .foregroundColor(.blue)
                        
                        VStack(alignment: .leading) {
                            Text("Notifications")
                                .font(.headline)
                            
                            Text(notificationManager.isAuthorized ? "Enabled" : "Disabled")
                                .font(.caption)
                                .foregroundColor(notificationManager.isAuthorized ? .green : .red)
                        }
                        
                        Spacer()
                        
                        if !notificationManager.isAuthorized {
                            Button("Enable") {
                                notificationManager.requestNotificationPermission()
                            }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.small)
                        }
                    }
                    
                    Button("Open Notification Settings") {
                        if let settingsUrl = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(settingsUrl)
                        }
                    }
                    .foregroundColor(.blue)
                }
                
                // Categories Section
                Section("Categories") {
                    if viewModel.categories.isEmpty {
                        Text("No categories created")
                            .foregroundColor(.gray)
                            .italic()
                    } else {
                        ForEach(viewModel.categories, id: \.id) { category in
                            CategoryRowView(category: category) {
                                showingCategoryDetail = category
                            }
                        }
                        .onDelete(perform: deleteCategories)
                    }
                    
                    Button("Add Category") {
                        showingAddCategory = true
                    }
                    .foregroundColor(.blue)
                }
                
                // Statistics Section
                Section("Statistics") {
                    StatisticRowView(
                        title: "Total Reminders",
                        value: "\(viewModel.reminders.count)",
                        icon: "checklist",
                        color: .blue
                    )
                    
                    StatisticRowView(
                        title: "Completed Today",
                        value: "\(getCompletedTodayCount())",
                        icon: "checkmark.circle",
                        color: .green
                    )
                    
                    StatisticRowView(
                        title: "Overdue",
                        value: "\(viewModel.getOverdueReminders().count)",
                        icon: "exclamationmark.triangle",
                        color: .red
                    )
                    
                    StatisticRowView(
                        title: "Due Today",
                        value: "\(viewModel.getRemindersDueToday().count)",
                        icon: "calendar",
                        color: .orange
                    )
                }
                
                // Data Management Section
                Section("Data Management") {
                    Button("Clear Completed Reminders") {
                        showingClearCompletedAlert = true
                    }
                    .foregroundColor(.red)
                    
                    Button("Export Data") {
                        exportData()
                    }
                    .foregroundColor(.blue)
                }
                
                // App Information Section
                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.gray)
                    }
                    
                    HStack {
                        Text("Build")
                        Spacer()
                        Text("1")
                            .foregroundColor(.gray)
                    }
                    
                    Button("Rate This App") {
                        // Open App Store rating
                        if let url = URL(string: "itms-apps://itunes.apple.com/app/id123456789?action=write-review") {
                            UIApplication.shared.open(url)
                        }
                    }
                    .foregroundColor(.blue)
                    
                    Button("Contact Support") {
                        // Open email
                        if let url = URL(string: "mailto:support@yourapp.com") {
                            UIApplication.shared.open(url)
                        }
                    }
                    .foregroundColor(.blue)
                }
            }
            .navigationTitle("Settings")
            .refreshable {
                viewModel.fetchReminders()
                viewModel.fetchCategories()
                notificationManager.checkAuthorizationStatus()
            }
            .sheet(isPresented: $showingAddCategory) {
                AddCategoryView(viewModel: viewModel)
            }
            .sheet(item: $showingCategoryDetail) { category in
                CategoryDetailView(category: category, viewModel: viewModel)
            }
            .alert("Clear Completed Reminders", isPresented: $showingClearCompletedAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Clear", role: .destructive) {
                    viewModel.clearCompletedReminders()
                }
            } message: {
                Text("This will permanently delete all completed reminders. This action cannot be undone.")
            }
            .onAppear {
                viewModel.fetchReminders()
                viewModel.fetchCategories()
                notificationManager.checkAuthorizationStatus()
            }
        }
    }
    
    private func deleteCategories(at offsets: IndexSet) {
        for offset in offsets {
            let category = viewModel.categories[offset]
            viewModel.deleteCategory(category)
        }
    }
    
    private func getCompletedTodayCount() -> Int {
        let calendar = Calendar.current
        let today = Date()
        let startOfDay = calendar.startOfDay(for: today)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!
        
        return viewModel.reminders.filter { reminder in
            guard let completedDate = reminder.completedDate else { return false }
            return completedDate >= startOfDay && completedDate < endOfDay
        }.count
    }
    
    private func exportData() {
        // Simple export functionality
        let remindersData = viewModel.reminders.map { reminder in
            [
                "title": reminder.wrappedTitle,
                "notes": reminder.wrappedNotes,
                "dueDate": reminder.dueDate?.ISO8601Format() ?? "",
                "isCompleted": reminder.isCompleted ? "Yes" : "No",
                "priority": reminder.priorityLevel.title,
                "category": reminder.category?.wrappedName ?? "",
                "tags": reminder.wrappedTags.joined(separator: ", ")
            ]
        }
        
        // In a real app, you would present a share sheet or save to files
        print("Export data: \(remindersData)")
    }
}

struct CategoryRowView: View {
    let category: ReminderCategory
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack {
                Image(systemName: category.wrappedIcon)
                    .foregroundColor(Color(category.wrappedColor))
                    .font(.title2)
                
                VStack(alignment: .leading) {
                    Text(category.wrappedName)
                        .font(.headline)
                    
                    Text("\(category.incompleteReminders.count) reminders")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.gray)
                    .font(.caption)
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct StatisticRowView: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(color)
                .font(.title2)
            
            Text(title)
                .font(.headline)
            
            Spacer()
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(color)
        }
    }
}

struct AddCategoryView: View {
    @ObservedObject var viewModel: ReminderViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var name = ""
    @State private var selectedColor = "blue"
    @State private var selectedIcon = "folder"
    
    private let colors = ["blue", "red", "green", "orange", "purple", "pink", "yellow", "gray"]
    private let icons = ["folder", "house", "briefcase", "cart", "heart", "star", "person", "gamecontroller", "book", "music.note", "car", "airplane"]
    
    var body: some View {
        NavigationView {
            Form {
                Section("Details") {
                    TextField("Category name", text: $name)
                        .font(.headline)
                }
                
                Section("Icon") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 6), spacing: 16) {
                        ForEach(icons, id: \.self) { icon in
                            Button(action: { selectedIcon = icon }) {
                                Image(systemName: icon)
                                    .font(.title2)
                                    .foregroundColor(selectedIcon == icon ? .white : Color(selectedColor))
                                    .frame(width: 40, height: 40)
                                    .background(selectedIcon == icon ? Color(selectedColor) : Color(selectedColor).opacity(0.2))
                                    .cornerRadius(8)
                            }
                        }
                    }
                    .padding(.vertical, 8)
                }
                
                Section("Color") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 16) {
                        ForEach(colors, id: \.self) { color in
                            Button(action: { selectedColor = color }) {
                                Circle()
                                    .fill(Color(color))
                                    .frame(width: 40, height: 40)
                                    .overlay(
                                        Circle()
                                            .stroke(selectedColor == color ? Color.black : Color.clear, lineWidth: 3)
                                    )
                            }
                        }
                    }
                    .padding(.vertical, 8)
                }
                
                Section("Preview") {
                    HStack {
                        Image(systemName: selectedIcon)
                            .foregroundColor(Color(selectedColor))
                            .font(.title2)
                        
                        Text(name.isEmpty ? "Category Name" : name)
                            .font(.headline)
                        
                        Spacer()
                    }
                    .padding()
                    .background(Color(selectedColor).opacity(0.1))
                    .cornerRadius(8)
                }
            }
            .navigationTitle("New Category")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveCategory()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .fontWeight(.semibold)
                }
            }
        }
    }
    
    private func saveCategory() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }
        
        viewModel.addCategory(name: trimmedName, color: selectedColor, icon: selectedIcon)
        dismiss()
    }
}

struct CategoryDetailView: View {
    let category: ReminderCategory
    @ObservedObject var viewModel: ReminderViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var isEditing = false
    @State private var name = ""
    @State private var selectedColor = "blue"
    @State private var selectedIcon = "folder"
    @State private var showingDeleteAlert = false
    
    private let colors = ["blue", "red", "green", "orange", "purple", "pink", "yellow", "gray"]
    private let icons = ["folder", "house", "briefcase", "cart", "heart", "star", "person", "gamecontroller", "book", "music.note", "car", "airplane"]
    
    var body: some View {
        NavigationView {
            if isEditing {
                editingView
            } else {
                detailView
            }
        }
        .onAppear {
            loadCategoryData()
        }
    }
    
    private var detailView: some View {
        List {
            Section {
                HStack {
                    Image(systemName: category.wrappedIcon)
                        .foregroundColor(Color(category.wrappedColor))
                        .font(.title)
                    
                    VStack(alignment: .leading) {
                        Text(category.wrappedName)
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Text("\(category.incompleteReminders.count) active reminders")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    
                    Spacer()
                }
                .padding(.vertical, 8)
            }
            
            Section("Reminders") {
                if category.reminderArray.isEmpty {
                    Text("No reminders in this category")
                        .foregroundColor(.gray)
                        .italic()
                } else {
                    ForEach(category.reminderArray, id: \.id) { reminder in
                        HStack {
                            Image(systemName: reminder.isCompleted ? "checkmark.circle.fill" : "circle")
                                .foregroundColor(reminder.isCompleted ? .green : .gray)
                            
                            VStack(alignment: .leading) {
                                Text(reminder.wrappedTitle)
                                    .strikethrough(reminder.isCompleted)
                                
                                if let dueDate = reminder.dueDate {
                                    Text(dueDate.formatted(.dateTime.weekday().month().day().hour().minute()))
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                            }
                            
                            Spacer()
                            
                            if reminder.priorityLevel != .none {
                                Circle()
                                    .fill(Color(reminder.priorityLevel.color))
                                    .frame(width: 8, height: 8)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Category Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Close") {
                    dismiss()
                }
            }
            
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button("Edit") {
                        isEditing = true
                    }
                    
                    Button("Delete", role: .destructive) {
                        showingDeleteAlert = true
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .alert("Delete Category", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                viewModel.deleteCategory(category)
                dismiss()
            }
        } message: {
            Text("Are you sure you want to delete this category and all its reminders? This action cannot be undone.")
        }
    }
    
    private var editingView: some View {
        Form {
            Section("Details") {
                TextField("Category name", text: $name)
                    .font(.headline)
            }
            
            Section("Icon") {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 6), spacing: 16) {
                    ForEach(icons, id: \.self) { icon in
                        Button(action: { selectedIcon = icon }) {
                            Image(systemName: icon)
                                .font(.title2)
                                .foregroundColor(selectedIcon == icon ? .white : Color(selectedColor))
                                .frame(width: 40, height: 40)
                                .background(selectedIcon == icon ? Color(selectedColor) : Color(selectedColor).opacity(0.2))
                                .cornerRadius(8)
                        }
                    }
                }
                .padding(.vertical, 8)
            }
            
            Section("Color") {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 16) {
                    ForEach(colors, id: \.self) { color in
                        Button(action: { selectedColor = color }) {
                            Circle()
                                .fill(Color(color))
                                .frame(width: 40, height: 40)
                                .overlay(
                                    Circle()
                                        .stroke(selectedColor == color ? Color.black : Color.clear, lineWidth: 3)
                                )
                        }
                    }
                }
                .padding(.vertical, 8)
            }
        }
        .navigationTitle("Edit Category")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Cancel") {
                    isEditing = false
                    loadCategoryData()
                }
            }
            
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Save") {
                    saveChanges()
                }
                .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .fontWeight(.semibold)
            }
        }
    }
    
    private func loadCategoryData() {
        name = category.wrappedName
        selectedColor = category.wrappedColor
        selectedIcon = category.wrappedIcon
    }
    
    private func saveChanges() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }
        
        viewModel.updateCategory(category, name: trimmedName, color: selectedColor, icon: selectedIcon)
        isEditing = false
    }
}

#Preview {
    SettingsView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
