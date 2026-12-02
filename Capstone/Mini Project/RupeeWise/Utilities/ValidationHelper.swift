// ValidationHelper.swift
// RupeeWise
//
// Input validation for transaction forms.
// Returns descriptive error messages that guide the user to fix the issue.

import Foundation

/// Validates transaction input fields before saving.
///
/// Each method returns an optional error message:
/// - `nil` means the input is valid
/// - A `String` describes what's wrong
///
/// This keeps validation logic out of the View and ViewModel,
/// making it independently testable.
struct ValidationHelper {

    /// Validates the transaction title.
    /// - Parameter title: The title to validate
    /// - Returns: Error message if invalid, nil if valid
    static func validateTitle(_ title: String) -> String? {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            return "Please enter a transaction title"
        }
        if trimmed.count < 2 {
            return "Title must be at least 2 characters"
        }
        if trimmed.count > 100 {
            return "Title must be less than 100 characters"
        }
        return nil
    }

    /// Validates the transaction amount.
    /// - Parameter amount: The amount string from the text field
    /// - Returns: Error message if invalid, nil if valid
    static func validateAmount(_ amount: String) -> String? {
        let trimmed = amount.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            return "Please enter an amount"
        }

        // Try to parse as a number
        guard let value = Decimal(string: trimmed), value > 0 else {
            if Decimal(string: trimmed) != nil {
                return "Amount must be greater than zero"
            }
            return "Please enter a valid number"
        }

        // Reasonable upper limit
        if value > 10_000_000 {
            return "Amount seems too large. Please check."
        }

        return nil
    }

    /// Validates that a Decimal amount is positive.
    /// - Parameter amount: The Decimal amount
    /// - Returns: Error message if invalid, nil if valid
    static func validateDecimalAmount(_ amount: Decimal) -> String? {
        if amount <= 0 {
            return "Amount must be greater than zero"
        }
        if amount > 10_000_000 {
            return "Amount seems too large. Please check."
        }
        return nil
    }

    /// Validates the optional note field.
    /// - Parameter note: The note text
    /// - Returns: Error message if invalid, nil if valid
    static func validateNote(_ note: String) -> String? {
        if note.count > 500 {
            return "Note must be less than 500 characters"
        }
        return nil
    }
}
