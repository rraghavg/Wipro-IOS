// ExpenseCategory.swift
// RupeeWise
//
// Defines all expense categories with their icons and display colors.
// Each category is a case of a Swift enum, making it type-safe and easy to extend.

import SwiftUI

/// Represents the different categories a transaction can belong to.
/// Conforms to `String`, `Codable`, and `CaseIterable` so we can:
/// - Store it as a string in JSON
/// - Iterate over all cases for pickers and analytics
/// - Decode/encode it safely
enum ExpenseCategory: String, Codable, CaseIterable, Identifiable {
    case foodAndDining = "Food & Dining"
    case transportation = "Transportation"
    case shopping = "Shopping"
    case entertainment = "Entertainment"
    case billsAndUtilities = "Bills & Utilities"
    case health = "Health"
    case education = "Education"
    case groceries = "Groceries"
    case travel = "Travel"
    case other = "Other"
    case income = "Income" // Special category for income transactions

    /// Unique identifier for SwiftUI lists and ForEach
    var id: String { rawValue }

    /// SF Symbol icon name for each category
    var iconName: String {
        switch self {
        case .foodAndDining:      return "fork.knife"
        case .transportation:     return "car.fill"
        case .shopping:           return "bag.fill"
        case .entertainment:      return "film.fill"
        case .billsAndUtilities:  return "bolt.fill"
        case .health:             return "heart.fill"
        case .education:          return "book.fill"
        case .groceries:          return "cart.fill"
        case .travel:             return "airplane"
        case .other:              return "square.grid.2x2.fill"
        case .income:             return "indianrupeesign.circle.fill"
        }
    }

    /// Display color for each category, used in charts and icons
    var color: Color {
        switch self {
        case .foodAndDining:      return Color(red: 0.95, green: 0.55, blue: 0.35)  // Warm orange
        case .transportation:     return Color(red: 0.35, green: 0.55, blue: 0.85)  // Blue
        case .shopping:           return Color(red: 0.80, green: 0.45, blue: 0.65)  // Pink
        case .entertainment:      return Color(red: 0.70, green: 0.50, blue: 0.85)  // Purple
        case .billsAndUtilities:  return Color(red: 0.90, green: 0.70, blue: 0.25)  // Amber
        case .health:             return Color(red: 0.85, green: 0.40, blue: 0.40)  // Red
        case .education:          return Color(red: 0.40, green: 0.65, blue: 0.85)  // Sky blue
        case .groceries:          return Color(red: 0.45, green: 0.75, blue: 0.45)  // Green
        case .travel:             return Color(red: 0.55, green: 0.75, blue: 0.70)  // Teal
        case .other:              return Color(red: 0.60, green: 0.60, blue: 0.65)  // Gray
        case .income:             return Color(red: 0.14, green: 0.36, blue: 0.27)  // Deep forest green
        }
    }

    /// Light background color for category icon badges
    var backgroundColor: Color {
        color.opacity(0.12)
    }

    /// Only expense categories (excludes income) — used for category pickers on expenses
    static var expenseCategories: [ExpenseCategory] {
        allCases.filter { $0 != .income }
    }
}
