// DateHelpers.swift
// RupeeWise
//
// Date utility extensions used throughout the app for filtering and display.

import Foundation

/// Extends Date with helpers for month-based filtering, grouping, and display formatting.
extension Date {
    /// Returns the start of the current calendar month.
    /// Example: If today is Nov 15, 2026 → returns Nov 1, 2026 at 00:00:00
    var startOfMonth: Date {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month], from: self)
        return calendar.date(from: components) ?? self
    }

    /// Returns the end of the current calendar month (last moment before next month).
    var endOfMonth: Date {
        let calendar = Calendar.current
        guard let nextMonth = calendar.date(byAdding: .month, value: 1, to: self.startOfMonth) else {
            return self
        }
        return calendar.date(byAdding: .second, value: -1, to: nextMonth) ?? self
    }

    /// Returns the start of the previous calendar month.
    var startOfPreviousMonth: Date {
        let calendar = Calendar.current
        guard let previousMonth = calendar.date(byAdding: .month, value: -1, to: self.startOfMonth) else {
            return self
        }
        return previousMonth
    }

    /// Returns the end of the previous calendar month.
    var endOfPreviousMonth: Date {
        let calendar = Calendar.current
        return calendar.date(byAdding: .second, value: -1, to: self.startOfMonth) ?? self
    }

    /// Checks if this date falls within the current calendar month.
    var isInCurrentMonth: Bool {
        Calendar.current.isDate(self, equalTo: Date(), toGranularity: .month)
    }

    /// Checks if this date falls within the previous calendar month.
    var isInPreviousMonth: Bool {
        let calendar = Calendar.current
        guard let previousMonth = calendar.date(byAdding: .month, value: -1, to: Date()) else {
            return false
        }
        return calendar.isDate(self, equalTo: previousMonth, toGranularity: .month)
    }

    /// Formatted display string: "23 Nov 2026"
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMM yyyy"
        return formatter.string(from: self)
    }

    /// Short display: "23 Nov"
    var shortDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMM"
        return formatter.string(from: self)
    }

    /// Month and year: "November 2026"
    var monthYear: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: self)
    }

    /// Relative description: "Today", "Yesterday", or "23 Nov"
    var relativeDate: String {
        let calendar = Calendar.current
        if calendar.isDateInToday(self) {
            return "Today"
        } else if calendar.isDateInYesterday(self) {
            return "Yesterday"
        } else {
            return shortDate
        }
    }

    /// Groups a date into "Today", "Yesterday", "This Week", "This Month", or the month name.
    var sectionHeader: String {
        let calendar = Calendar.current
        if calendar.isDateInToday(self) {
            return "Today"
        } else if calendar.isDateInYesterday(self) {
            return "Yesterday"
        } else if calendar.isDate(self, equalTo: Date(), toGranularity: .weekOfYear) {
            return "This Week"
        } else if calendar.isDate(self, equalTo: Date(), toGranularity: .month) {
            return "This Month"
        } else {
            return self.monthYear
        }
    }
}
