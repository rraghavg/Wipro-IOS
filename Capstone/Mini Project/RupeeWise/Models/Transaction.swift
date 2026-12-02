// Transaction.swift
// RupeeWise
//
// The core data model for every transaction in the app.
// Uses Decimal for financial precision (avoids floating-point rounding errors).

import Foundation

/// Represents whether a transaction is money coming in or going out.
enum TransactionType: String, Codable {
    case income
    case expense
}

/// A single financial transaction recorded by the user.
///
/// Key design decisions:
/// - `Decimal` for `amount` to avoid floating-point rounding errors (e.g., 0.1 + 0.2 ≠ 0.3 with Double)
/// - `UUID` for unique identification
/// - Conforms to `Codable` for JSON persistence and `Identifiable` for SwiftUI lists
struct Transaction: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var amount: Decimal
    var category: ExpenseCategory
    var date: Date
    var note: String
    var transactionType: TransactionType

    /// Creates a new transaction with a generated UUID.
    /// - Parameters:
    ///   - title: Name/description of the transaction (e.g., "Starbucks Coffee")
    ///   - amount: The monetary value in INR (must be > 0)
    ///   - category: The spending or income category
    ///   - date: When the transaction occurred
    ///   - note: Optional additional details
    ///   - transactionType: Whether this is income or expense
    init(
        id: UUID = UUID(),
        title: String,
        amount: Decimal,
        category: ExpenseCategory,
        date: Date = Date(),
        note: String = "",
        transactionType: TransactionType
    ) {
        self.id = id
        self.title = title
        self.amount = amount
        self.category = category
        self.date = date
        self.note = note
        self.transactionType = transactionType
    }

    /// The amount as a Double (for use with Charts and formatting).
    /// We store as Decimal for precision but sometimes need Double for display frameworks.
    var amountAsDouble: Double {
        NSDecimalNumber(decimal: amount).doubleValue
    }
}
