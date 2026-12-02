// CurrencyFormatter.swift
// RupeeWise
//
// Utility for consistent Indian Rupee formatting throughout the app.

import Foundation

/// Provides consistent currency formatting for the Indian Rupee (₹).
///
/// Usage:
///   CurrencyFormatter.format(1250)      → "₹1,250"
///   CurrencyFormatter.format(1250.50)   → "₹1,250.50"
///   CurrencyFormatter.formatDecimal(amount) → "₹1,250"
struct CurrencyFormatter {
    /// Shared NumberFormatter configured for INR display.
    /// Uses the Indian locale for proper grouping (e.g., ₹1,25,000 for large numbers).
    private static let formatter: NumberFormatter = {
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.currencySymbol = "₹"
        f.locale = Locale(identifier: "en_IN")
        f.maximumFractionDigits = 0
        f.minimumFractionDigits = 0
        return f
    }()

    /// Formats a Double value as Indian Rupees.
    /// - Parameter value: The amount to format
    /// - Returns: Formatted string like "₹1,250" or "₹0" if formatting fails
    static func format(_ value: Double) -> String {
        formatter.string(from: NSNumber(value: value)) ?? "₹0"
    }

    /// Formats a Decimal value as Indian Rupees.
    /// - Parameter value: The Decimal amount to format
    /// - Returns: Formatted string like "₹1,250" or "₹0" if formatting fails
    static func formatDecimal(_ value: Decimal) -> String {
        formatter.string(from: value as NSDecimalNumber) ?? "₹0"
    }

    /// Formats with decimals shown (e.g., for detailed views).
    static func formatWithDecimals(_ value: Decimal) -> String {
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.currencySymbol = "₹"
        f.locale = Locale(identifier: "en_IN")
        f.maximumFractionDigits = 2
        f.minimumFractionDigits = 2
        return f.string(from: value as NSDecimalNumber) ?? "₹0.00"
    }
}
