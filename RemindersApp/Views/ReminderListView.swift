import SwiftUI

struct ReminderListView: View {
    @StateObject private var viewModel = ReminderViewModel()
    @State private var showingAddReminder = false
    @State private var showingSettings = false
    @State private var selectedReminder: Reminder?
    
    var body: some View {
        NavigationView {
            VStack {
                // Search and Filter Bar
                VStack(spacing: 8) {
                    SearchBar(text: $viewModel.searchText)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            // Filter buttons
                            ForEach(ReminderViewModel.FilterOption.allCases, id: \.rawValue) { filter in
                                FilterButton(
                                    title: filter.rawValue,
                                    isSelected: viewModel.filterBy == filter
                                ) {
                                    viewModel.filterBy = filter
                                    viewModel.fetchReminders()
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.top, 8)
                
                // Category Selector
                if !viewModel.categories.isEmpty {
                    CategorySelector(
                        categories: viewModel.categories,
                        selectedCategory: $viewModel.selectedCategory
                    ) {
                        viewModel.fetchReminders()
                    }
                }
                
                // Reminders List
                if viewModel.reminders.isEmpty {
                    EmptyStateView()
                } else {
                    List {
                        ForEach(viewModel.reminders, id: \.id) { reminder in
                            ReminderRowView(reminder: reminder) {
                                viewModel.toggleReminderCompletion(reminder)
                            }
                            .onTapGesture {
                                selectedReminder = reminder
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button("Delete", role: .destructive) {
                                    viewModel.deleteReminder(reminder)
                                }
                                
                                Button("Edit") {
                                    selectedReminder = reminder
                                }
                                .tint(.blue)
                            }
                        }
                    }
                    .listStyle(PlainListStyle())
                }
                
                Spacer()
            }
            .navigationTitle("Reminders")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Menu {
                        Picker("Sort by", selection: $viewModel.sortBy) {
                            ForEach(ReminderViewModel.SortOption.allCases, id: \.rawValue) { option in
                                Text(option.rawValue).tag(option)
                            }
                        }
                        
                        Toggle("Show Completed", isOn: $viewModel.showCompleted)
                    } label: {
                        Image(systemName: "line.horizontal.3.decrease.circle")
                    }
                    .onChange(of: viewModel.sortBy) { _ in
                        viewModel.fetchReminders()
                    }
                    .onChange(of: viewModel.showCompleted) { _ in
                        viewModel.fetchReminders()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddReminder = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddReminder) {
                AddReminderView(viewModel: viewModel)
            }
            .sheet(item: $selectedReminder) { reminder in
                ReminderDetailView(reminder: reminder, viewModel: viewModel)
            }
            .onAppear {
                viewModel.fetchReminders()
                viewModel.fetchCategories()
            }
        }
    }
}

struct SearchBar: View {
    @Binding var text: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
            
            TextField("Search reminders...", text: $text)
                .textFieldStyle(RoundedBorderTextFieldStyle())
        }
        .padding(.horizontal)
    }
}

struct FilterButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color.blue : Color.gray.opacity(0.2))
                .foregroundColor(isSelected ? .white : .primary)
                .cornerRadius(16)
        }
    }
}

struct CategorySelector: View {
    let categories: [ReminderCategory]
    @Binding var selectedCategory: ReminderCategory?
    let onSelectionChange: () -> Void
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                // All categories button
                Button(action: {
                    selectedCategory = nil
                    onSelectionChange()
                }) {
                    HStack {
                        Image(systemName: "tray")
                        Text("All")
                    }
                    .font(.caption)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(selectedCategory == nil ? Color.blue : Color.gray.opacity(0.2))
                    .foregroundColor(selectedCategory == nil ? .white : .primary)
                    .cornerRadius(20)
                }
                
                ForEach(categories, id: \.id) { category in
                    Button(action: {
                        selectedCategory = category
                        onSelectionChange()
                    }) {
                        HStack {
                            Image(systemName: category.wrappedIcon)
                            Text(category.wrappedName)
                        }
                        .font(.caption)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(selectedCategory == category ? Color(category.wrappedColor) : Color.gray.opacity(0.2))
                        .foregroundColor(selectedCategory == category ? .white : .primary)
                        .cornerRadius(20)
                    }
                }
            }
            .padding(.horizontal)
        }
    }
}

struct ReminderRowView: View {
    let reminder: Reminder
    let onToggleCompletion: () -> Void
    
    var body: some View {
        HStack {
            // Completion checkbox
            Button(action: onToggleCompletion) {
                Image(systemName: reminder.isCompleted ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(reminder.isCompleted ? .green : .gray)
                    .font(.title2)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                // Title
                Text(reminder.wrappedTitle)
                    .font(.headline)
                    .strikethrough(reminder.isCompleted)
                    .foregroundColor(reminder.isCompleted ? .gray : .primary)
                
                // Notes (if any)
                if !reminder.wrappedNotes.isEmpty {
                    Text(reminder.wrappedNotes)
                        .font(.caption)
                        .foregroundColor(.gray)
                        .lineLimit(2)
                }
                
                // Tags
                if !reminder.wrappedTags.isEmpty {
                    HStack {
                        ForEach(reminder.wrappedTags.prefix(3), id: \.self) { tag in
                            Text("#\(tag)")
                                .font(.caption2)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.blue.opacity(0.2))
                                .cornerRadius(8)
                        }
                    }
                }
                
                // Due date
                if let dueDate = reminder.dueDate {
                    HStack {
                        Image(systemName: "clock")
                            .font(.caption)
                        Text(dueDate.formatted())
                            .font(.caption)
                        
                        if dueDate < Date() && !reminder.isCompleted {
                            Text("OVERDUE")
                                .font(.caption2)
                                .foregroundColor(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.red)
                                .cornerRadius(8)
                        }
                    }
                    .foregroundColor(.gray)
                }
            }
            
            Spacer()
            
            // Priority indicator
            if reminder.priorityLevel != .none {
                Circle()
                    .fill(Color(reminder.priorityLevel.color))
                    .frame(width: 12, height: 12)
            }
            
            // Category indicator
            if let category = reminder.category {
                VStack {
                    Image(systemName: category.wrappedIcon)
                        .font(.caption)
                        .foregroundColor(Color(category.wrappedColor))
                }
            }
        }
        .padding(.vertical, 4)
    }
}

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "checklist")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("No Reminders")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.gray)
            
            Text("Tap the + button to add your first reminder")
                .font(.body)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
}

#Preview {
    ReminderListView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
