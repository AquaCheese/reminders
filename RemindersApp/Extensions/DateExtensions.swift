import Foundation

extension Date {
    /// Returns a string representation of the date in a user-friendly format
    func formatted() -> String {
        let formatter = DateFormatter()
        
        let calendar = Calendar.current
        let now = Date()
        
        if calendar.isDateInToday(self) {
            formatter.dateFormat = "h:mm a"
            return "Today at \(formatter.string(from: self))"
        } else if calendar.isDateInTomorrow(self) {
            formatter.dateFormat = "h:mm a"
            return "Tomorrow at \(formatter.string(from: self))"
        } else if calendar.isDateInYesterday(self) {
            formatter.dateFormat = "h:mm a"
            return "Yesterday at \(formatter.string(from: self))"
        } else if calendar.isDate(self, equalTo: now, toGranularity: .weekOfYear) {
            formatter.dateFormat = "EEEE 'at' h:mm a"
            return formatter.string(from: self)
        } else if calendar.isDate(self, equalTo: now, toGranularity: .year) {
            formatter.dateFormat = "MMM d 'at' h:mm a"
            return formatter.string(from: self)
        } else {
            formatter.dateFormat = "MMM d, yyyy 'at' h:mm a"
            return formatter.string(from: self)
        }
    }
    
    /// Returns a short string representation of the date
    func shortFormatted() -> String {
        let formatter = DateFormatter()
        
        let calendar = Calendar.current
        let now = Date()
        
        if calendar.isDateInToday(self) {
            formatter.dateFormat = "h:mm a"
            return formatter.string(from: self)
        } else if calendar.isDateInTomorrow(self) {
            return "Tomorrow"
        } else if calendar.isDateInYesterday(self) {
            return "Yesterday"
        } else if calendar.isDate(self, equalTo: now, toGranularity: .weekOfYear) {
            formatter.dateFormat = "EEEE"
            return formatter.string(from: self)
        } else if calendar.isDate(self, equalTo: now, toGranularity: .year) {
            formatter.dateFormat = "MMM d"
            return formatter.string(from: self)
        } else {
            formatter.dateFormat = "MMM d, yyyy"
            return formatter.string(from: self)
        }
    }
    
    /// Returns true if the date is overdue (in the past and not today)
    var isOverdue: Bool {
        let calendar = Calendar.current
        let now = Date()
        
        return self < now && !calendar.isDateInToday(self)
    }
    
    /// Returns true if the date is due today
    var isDueToday: Bool {
        Calendar.current.isDateInToday(self)
    }
    
    /// Returns true if the date is due tomorrow
    var isDueTomorrow: Bool {
        Calendar.current.isDateInTomorrow(self)
    }
    
    /// Returns true if the date is due this week
    var isDueThisWeek: Bool {
        let calendar = Calendar.current
        let now = Date()
        
        return calendar.isDate(self, equalTo: now, toGranularity: .weekOfYear) && self >= now
    }
    
    /// Returns the start of the day for this date
    var startOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }
    
    /// Returns the end of the day for this date
    var endOfDay: Date {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: self)
        return calendar.date(byAdding: .day, value: 1, to: startOfDay)?.addingTimeInterval(-1) ?? self
    }
    
    /// Returns the start of the week for this date
    var startOfWeek: Date {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: self)
        return calendar.date(from: components) ?? self
    }
    
    /// Returns the end of the week for this date
    var endOfWeek: Date {
        let calendar = Calendar.current
        return calendar.date(byAdding: .weekOfYear, value: 1, to: startOfWeek)?.addingTimeInterval(-1) ?? self
    }
    
    /// Returns the start of the month for this date
    var startOfMonth: Date {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month], from: self)
        return calendar.date(from: components) ?? self
    }
    
    /// Returns the end of the month for this date
    var endOfMonth: Date {
        let calendar = Calendar.current
        return calendar.date(byAdding: .month, value: 1, to: startOfMonth)?.addingTimeInterval(-1) ?? self
    }
    
    /// Returns a date by adding the specified number of days
    func addingDays(_ days: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: days, to: self) ?? self
    }
    
    /// Returns a date by adding the specified number of weeks
    func addingWeeks(_ weeks: Int) -> Date {
        Calendar.current.date(byAdding: .weekOfYear, value: weeks, to: self) ?? self
    }
    
    /// Returns a date by adding the specified number of months
    func addingMonths(_ months: Int) -> Date {
        Calendar.current.date(byAdding: .month, value: months, to: self) ?? self
    }
    
    /// Returns a date by adding the specified number of years
    func addingYears(_ years: Int) -> Date {
        Calendar.current.date(byAdding: .year, value: years, to: self) ?? self
    }
    
    /// Returns the time interval until this date from now
    var timeIntervalUntilNow: TimeInterval {
        self.timeIntervalSince(Date())
    }
    
    /// Returns a human-readable string describing the time until this date
    var timeUntilString: String {
        let interval = timeIntervalUntilNow
        
        if interval < 0 {
            return "Overdue"
        }
        
        let seconds = Int(interval)
        let minutes = seconds / 60
        let hours = minutes / 60
        let days = hours / 24
        
        if days > 0 {
            return "\(days) day\(days == 1 ? "" : "s")"
        } else if hours > 0 {
            return "\(hours) hour\(hours == 1 ? "" : "s")"
        } else if minutes > 0 {
            return "\(minutes) minute\(minutes == 1 ? "" : "s")"
        } else {
            return "Less than a minute"
        }
    }
}

extension Calendar {
    /// Returns true if the two dates are on the same day
    func isSameDay(_ date1: Date, _ date2: Date) -> Bool {
        return isDate(date1, equalTo: date2, toGranularity: .day)
    }
    
    /// Returns true if the two dates are in the same week
    func isSameWeek(_ date1: Date, _ date2: Date) -> Bool {
        return isDate(date1, equalTo: date2, toGranularity: .weekOfYear)
    }
    
    /// Returns true if the two dates are in the same month
    func isSameMonth(_ date1: Date, _ date2: Date) -> Bool {
        return isDate(date1, equalTo: date2, toGranularity: .month)
    }
    
    /// Returns true if the two dates are in the same year
    func isSameYear(_ date1: Date, _ date2: Date) -> Bool {
        return isDate(date1, equalTo: date2, toGranularity: .year)
    }
}
