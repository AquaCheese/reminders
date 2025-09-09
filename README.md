# RemindersApp - Advanced iOS Reminders Application

A comprehensive, customizable reminders app for iOS devices built with SwiftUI, Core Data, and local notifications.

## Features

### 🎯 Core Functionality
- **Create & Manage Reminders**: Add detailed reminders with titles, notes, due dates, and priorities
- **Smart Notifications**: Receive notifications at the exact date and time you specify
- **Categories**: Organize reminders into custom categories with icons and colors
- **Priority Levels**: Set priority levels (None, Low, Medium, High) with color-coded indicators
- **Recurring Reminders**: Set up daily, weekly, monthly, or yearly recurring reminders
- **Tags**: Add multiple tags to reminders for better organization

### 📱 User Interface
- **Modern SwiftUI Design**: Clean, intuitive interface following iOS design guidelines
- **Dark Mode Support**: Fully compatible with iOS dark mode
- **Search & Filter**: Powerful search and filtering capabilities
- **Sorting Options**: Sort by due date, priority, title, or creation date
- **Swipe Actions**: Quick actions for editing and deleting reminders
- **Tab-based Navigation**: Easy access to reminders and settings

### 🔔 Notifications
- **Local Notifications**: Reliable notification system that works without internet
- **Interactive Notifications**: Mark complete, snooze, or view directly from notifications
- **Notification Actions**: Quick actions available from lock screen and notification center
- **Permission Management**: Intelligent permission requests and settings guidance

### 🎨 Customization
- **Color Themes**: Choose from 8 different color themes for reminders and categories
- **Custom Categories**: Create unlimited categories with custom names, icons, and colors
- **Flexible Layouts**: Optimized for both iPhone and iPad
- **Accessibility**: Full VoiceOver and accessibility support

### 📊 Organization & Management
- **Smart Views**: Quick access to today's reminders, overdue items, and upcoming tasks
- **Statistics**: Track completed reminders and productivity metrics
- **Data Export**: Export your reminder data for backup or analysis
- **Bulk Operations**: Clear completed reminders, manage categories

## Technical Architecture

### 🏗️ Tech Stack
- **SwiftUI**: Modern declarative UI framework
- **Core Data**: Robust data persistence and management
- **UserNotifications**: Local notification scheduling and handling
- **MVVM Architecture**: Clean separation of concerns with ViewModels
- **Combine**: Reactive programming for data binding

### 📁 Project Structure
```
RemindersApp/
├── Models/
│   ├── Reminder.swift              # Core reminder data model
│   └── ReminderCategory.swift      # Category data model
├── Views/
│   ├── ReminderListView.swift      # Main reminders list
│   ├── AddReminderView.swift       # Add new reminder form
│   ├── ReminderDetailView.swift    # Detailed reminder view/editor
│   └── SettingsView.swift          # Settings and preferences
├── ViewModels/
│   └── ReminderViewModel.swift     # Business logic and data management
├── Services/
│   ├── PersistenceController.swift # Core Data management
│   └── NotificationManager.swift   # Notification handling
├── Extensions/
│   └── DateExtensions.swift        # Date formatting and utilities
└── Assets.xcassets/                # App icons and colors
```

### 🔧 Core Data Model
- **Reminder Entity**: Stores all reminder data including title, notes, dates, priority, tags, etc.
- **ReminderCategory Entity**: Manages custom categories with icons and colors
- **Relationships**: One-to-many relationship between categories and reminders
- **Migration Support**: Automatic Core Data migrations for schema updates

## Installation & Setup

### Prerequisites
- Xcode 15.0 or later
- iOS 17.0 or later
- Swift 5.9 or later

### Setup Instructions
1. Open `RemindersApp.xcodeproj` in Xcode
2. Select your development team in project settings
3. Update the bundle identifier if needed
4. Build and run on device or simulator

### Permissions Required
- **Notifications**: Required for reminder alerts
- **Location** (Optional): For location-based reminders (future feature)

## Usage Guide

### Creating Reminders
1. Tap the "+" button in the main view
2. Enter a title (required)
3. Optionally add notes, due date, priority, category, and tags
4. Choose a color theme and set recurring options
5. Tap "Save" to create the reminder

### Managing Categories
1. Go to Settings tab
2. Tap "Add Category" to create new categories
3. Customize with name, icon, and color
4. Use categories to organize reminders by type

### Notification Setup
1. Grant notification permissions when prompted
2. Reminders with due dates will automatically schedule notifications
3. Use notification actions to quickly manage reminders
4. Adjust notification settings in iOS Settings if needed

## Features in Detail

### Smart Filtering
- **All**: View all reminders
- **Today**: Reminders due today
- **This Week**: Reminders due this week
- **Overdue**: Past due reminders
- **No Due Date**: Reminders without specific dates

### Recurring Reminders
- **Daily**: Repeat every N days
- **Weekly**: Repeat every N weeks
- **Monthly**: Repeat every N months
- **Yearly**: Repeat every N years
- **Custom intervals**: Flexible repeat patterns

### Priority System
- **None**: Default priority (gray indicator)
- **Low**: Low priority (blue indicator)
- **Medium**: Medium priority (orange indicator)
- **High**: High priority (red indicator)

### Notification Actions
- **Mark Complete**: Complete reminder directly from notification
- **Snooze**: Delay reminder by 10 minutes
- **View**: Open app to full reminder details

## Advanced Features

### Data Management
- **Auto-save**: All changes saved automatically
- **Data Export**: Export reminders to CSV or JSON format
- **Backup Ready**: Core Data supports CloudKit integration (future feature)

### Performance Optimizations
- **Lazy Loading**: Efficient memory usage with large reminder lists
- **Background Processing**: Notification scheduling in background
- **Optimized Queries**: Efficient Core Data fetch requests with predicates

### Accessibility
- **VoiceOver**: Full screen reader support
- **Dynamic Type**: Supports iOS text size preferences
- **High Contrast**: Compatible with accessibility display options
- **Voice Control**: Works with iOS voice control features

## Customization Options

### Themes and Colors
- Blue, Red, Green, Orange, Purple, Pink, Yellow, Gray
- Each reminder and category can have its own color
- Color-coded priority indicators

### Categories
- Unlimited custom categories
- 12 built-in icons to choose from
- Custom names and color themes
- Automatic reminder counting

### Layout Options
- List view with detailed information
- Compact mode for more reminders on screen
- Search and filter combinations
- Multiple sorting options

## Future Enhancements

### Planned Features
- **Location-based Reminders**: Alerts based on geographic location
- **Apple Watch Support**: Manage reminders from your wrist
- **Siri Integration**: Voice commands for creating reminders
- **CloudKit Sync**: Sync across all your Apple devices
- **Widgets**: Home screen widgets for quick reminder access
- **Apple Shortcuts**: Custom automation support

### Advanced Notifications
- **Smart Scheduling**: AI-powered optimal notification timing
- **Geofencing**: Location-based reminder triggers
- **Time-based Logic**: Context-aware notification delivery

## Support and Feedback

For support, feature requests, or bug reports:
- Email: support@yourapp.com
- Create an issue in the project repository
- Rate the app in the App Store

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Contributing

Contributions are welcome! Please read our contributing guidelines and submit pull requests for any improvements.

---

Built with ❤️ using SwiftUI and modern iOS development practices.
