import SwiftUI

struct AddReminderView: View {
    @ObservedObject var viewModel: ReminderViewModel
    @Environment(\.dismiss) private var dismiss
    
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
    @State private var reminderTime = Date()
    @State private var hasReminderTime = false
    
    private let colors = ["blue", "red", "green", "orange", "purple", "pink", "yellow", "gray"]
    
    var body: some View {
        NavigationView {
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
            .navigationTitle("New Reminder")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveReminder()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .fontWeight(.semibold)
                }
            }
        }
    }
    
    private func saveReminder() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty else { return }
        
        let tagArray = tags.components(separatedBy: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        
        viewModel.addReminder(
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
        
        dismiss()
    }
}

struct TagPreview: View {
    let tags: [String]
    
    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 80))], spacing: 8) {
            ForEach(tags, id: \.self) { tag in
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

#Preview {
    AddReminderView(viewModel: ReminderViewModel())
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
