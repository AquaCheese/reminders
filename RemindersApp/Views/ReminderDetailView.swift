import SwiftUI

struct ReminderDetailView: View {
    let reminder: Reminder
    @ObservedObject var viewModel: ReminderViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var isEditing = false
    @State private var title = ""
    @State private var notes = ""
    @State private var dueDate = Date()
    @State private var hasDueDate = false
    @State private var priority = Priority.none
    @State private var selectedCategory: ReminderCategory?
    @State private var tags = ""
    @State private var repeatType = RepeatType.none
    @State private var repeatInterval = 1
    @State private var selectedColor = "blue"
    @State private var showingDeleteAlert = false
    
    private let colors = ["blue", "red", "green", "orange", "purple", "pink", "yellow", "gray"]
    
    var body: some View {
        NavigationView {
            if isEditing {
                editingView
            } else {
                detailView
            }
        }
        .onAppear {
            loadReminderData()
        }
    }
    
    private var detailView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Button(action: {
                            viewModel.toggleReminderCompletion(reminder)
                        }) {
                            Image(systemName: reminder.isCompleted ? "checkmark.circle.fill" : "circle")
                                .font(.title)
                                .foregroundColor(reminder.isCompleted ? .green : .gray)
                        }
                        
                        Text(reminder.wrappedTitle)
                            .font(.title2)
                            .fontWeight(.bold)
                            .strikethrough(reminder.isCompleted)
                            .foregroundColor(reminder.isCompleted ? .gray : .primary)
                        
                        Spacer()
                        
                        // Priority indicator
                        if reminder.priorityLevel != .none {
                            Circle()
                                .fill(Color(reminder.priorityLevel.color))
                                .frame(width: 16, height: 16)
                        }
                    }
                    
                    if reminder.isCompleted, let completedDate = reminder.completedDate {
                        Text("Completed on \(completedDate.formatted())")
                            .font(.caption)
                            .foregroundColor(.green)
                    }
                }
                .padding()
                .background(Color(reminder.color ?? "blue").opacity(0.1))
                .cornerRadius(12)
                
                // Details
                VStack(alignment: .leading, spacing: 16) {
                    // Notes
                    if !reminder.wrappedNotes.isEmpty {
                        DetailSection(title: "Notes", icon: "note.text") {
                            Text(reminder.wrappedNotes)
                                .font(.body)
                        }
                    }
                    
                    // Due Date
                    if let dueDate = reminder.dueDate {
                        DetailSection(title: "Due Date", icon: "calendar") {
                            HStack {
                                Text(dueDate.formatted())
                                    .font(.body)
                                
                                if dueDate < Date() && !reminder.isCompleted {
                                    Spacer()
                                    Text("OVERDUE")
                                        .font(.caption)
                                        .fontWeight(.bold)
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(Color.red)
                                        .cornerRadius(8)
                                }
                            }
                        }
                    }
                    
                    // Priority
                    if reminder.priorityLevel != .none {
                        DetailSection(title: "Priority", icon: "exclamationmark.triangle") {
                            HStack {
                                Circle()
                                    .fill(Color(reminder.priorityLevel.color))
                                    .frame(width: 12, height: 12)
                                Text(reminder.priorityLevel.title)
                                    .font(.body)
                            }
                        }
                    }
                    
                    // Category
                    if let category = reminder.category {
                        DetailSection(title: "Category", icon: "folder") {
                            HStack {
                                Image(systemName: category.wrappedIcon)
                                    .foregroundColor(Color(category.wrappedColor))
                                Text(category.wrappedName)
                                    .font(.body)
                            }
                        }
                    }
                    
                    // Tags
                    if !reminder.wrappedTags.isEmpty {
                        DetailSection(title: "Tags", icon: "tag") {
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 80))], spacing: 8) {
                                ForEach(reminder.wrappedTags, id: \.self) { tag in
                                    Text("#\(tag)")
                                        .font(.caption)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(Color.blue.opacity(0.2))
                                        .cornerRadius(12)
                                }
                            }
                        }
                    }
                    
                    // Repeat
                    if reminder.repeatFrequency != .none {
                        DetailSection(title: "Repeat", icon: "repeat") {
                            Text(getRepeatDescription())
                                .font(.body)
                        }
                    }
                    
                    // Created Date
                    if let createdDate = reminder.createdDate {
                        DetailSection(title: "Created", icon: "clock") {
                            Text(createdDate.formatted())
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    }
                }
                .padding()
            }
            .padding()
        }
        .navigationTitle("Reminder Details")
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
        .alert("Delete Reminder", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                viewModel.deleteReminder(reminder)
                dismiss()
            }
        } message: {
            Text("Are you sure you want to delete this reminder? This action cannot be undone.")
        }
    }
    
    private var editingView: some View {
        Form {
            // Basic Information
            Section("Details") {
                TextField("Reminder title", text: $title)
                    .font(.headline)
                
                TextField("Notes (optional)", text: $notes, axis: .vertical)
                    .lineLimit(3...6)
            }
            
            // Due Date
            Section("Due Date") {
                Toggle("Set due date", isOn: $hasDueDate)
                
                if hasDueDate {
                    DatePicker("Due date", selection: $dueDate, displayedComponents: [.date, .hourAndMinute])
                        .datePickerStyle(.compact)
                }
            }
            
            // Priority
            Section("Priority") {
                Picker("Priority", selection: $priority) {
                    ForEach(Priority.allCases) { priority in
                        HStack {
                            Circle()
                                .fill(Color(priority.color))
                                .frame(width: 12, height: 12)
                            Text(priority.title)
                        }
                        .tag(priority)
                    }
                }
                .pickerStyle(.segmented)
            }
            
            // Category
            Section("Category") {
                if viewModel.categories.isEmpty {
                    Text("No categories available")
                        .foregroundColor(.gray)
                } else {
                    Picker("Category", selection: $selectedCategory) {
                        Text("None").tag(nil as ReminderCategory?)
                        
                        ForEach(viewModel.categories, id: \.id) { category in
                            HStack {
                                Image(systemName: category.wrappedIcon)
                                    .foregroundColor(Color(category.wrappedColor))
                                Text(category.wrappedName)
                            }
                            .tag(category as ReminderCategory?)
                        }
                    }
                    .pickerStyle(.menu)
                }
            }
            
            // Tags
            Section("Tags") {
                TextField("Enter tags separated by commas", text: $tags)
                
                if !tags.isEmpty {
                    TagPreview(tags: tags.components(separatedBy: ",").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty })
                }
            }
            
            // Repeat
            Section("Repeat") {
                Picker("Repeat", selection: $repeatType) {
                    ForEach(RepeatType.allCases) { type in
                        Text(type.title).tag(type)
                    }
                }
                .pickerStyle(.menu)
                
                if repeatType != .none && repeatType != .custom {
                    HStack {
                        Text("Every")
                        Stepper("\(repeatInterval)", value: $repeatInterval, in: 1...99)
                        Text(repeatType == .daily ? (repeatInterval == 1 ? "day" : "days") :
                             repeatType == .weekly ? (repeatInterval == 1 ? "week" : "weeks") :
                             repeatType == .monthly ? (repeatInterval == 1 ? "month" : "months") :
                             repeatType == .yearly ? (repeatInterval == 1 ? "year" : "years") : "")
                    }
                }
            }
            
            // Color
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
        .navigationTitle("Edit Reminder")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Cancel") {
                    isEditing = false
                    loadReminderData()
                }
            }
            
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Save") {
                    saveChanges()
                }
                .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .fontWeight(.semibold)
            }
        }
    }
    
    private func loadReminderData() {
        title = reminder.wrappedTitle
        notes = reminder.wrappedNotes
        dueDate = reminder.dueDate ?? Date()
        hasDueDate = reminder.dueDate != nil
        priority = reminder.priorityLevel
        selectedCategory = reminder.category
        tags = reminder.wrappedTags.joined(separator: ", ")
        repeatType = reminder.repeatFrequency
        repeatInterval = Int(reminder.repeatInterval)
        selectedColor = reminder.color ?? "blue"
    }
    
    private func saveChanges() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty else { return }
        
        let tagArray = tags.components(separatedBy: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        
        viewModel.updateReminder(
            reminder,
            title: trimmedTitle,
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines),
            dueDate: hasDueDate ? dueDate : nil,
            priority: priority,
            category: selectedCategory,
            tags: tagArray,
            repeatType: repeatType,
            repeatInterval: repeatInterval,
            color: selectedColor
        )
        
        isEditing = false
    }
    
    private func getRepeatDescription() -> String {
        let interval = Int(reminder.repeatInterval)
        let intervalText = interval > 1 ? "\(interval) " : ""
        
        switch reminder.repeatFrequency {
        case .daily:
            return "Every \(intervalText)\(interval == 1 ? "day" : "days")"
        case .weekly:
            return "Every \(intervalText)\(interval == 1 ? "week" : "weeks")"
        case .monthly:
            return "Every \(intervalText)\(interval == 1 ? "month" : "months")"
        case .yearly:
            return "Every \(intervalText)\(interval == 1 ? "year" : "years")"
        default:
            return "Never"
        }
    }
}

struct DetailSection<Content: View>: View {
    let title: String
    let icon: String
    let content: Content
    
    init(title: String, icon: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.icon = icon
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(.blue)
                    .font(.caption)
                
                Text(title)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.gray)
            }
            
            content
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
}

#Preview {
    ReminderDetailView(reminder: PersistenceController.preview.container.viewContext.registeredObjects.first(where: { $0 is Reminder }) as! Reminder, viewModel: ReminderViewModel())
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
