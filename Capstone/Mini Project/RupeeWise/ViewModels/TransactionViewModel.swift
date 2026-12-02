// TransactionViewModel.swift
// RupeeWise
//
// The central ViewModel for the entire app.
// Contains all business logic: CRUD operations, calculations, filtering, and search.
//
// MVVM EXPLANATION (for viva):
// - The View (SwiftUI) only displays data and captures user input.
// - The ViewModel (this file) processes that input, runs calculations, and updates state.
// - The Model (Transaction, ExpenseCategory) defines the data structure.
// - The Service (PersistenceService) handles reading/writing to disk.
// - Views observe this ViewModel via @Published properties and update automatically.

import Foundation
import SwiftUI

/// Central ViewModel that manages all transaction data and business logic.
///
/// Marked as `@Observable` for SwiftUI to automatically track property changes.
/// When any published property changes, all views observing this ViewModel re-render.
@Observable
class TransactionViewModel {

    // MARK: - Published Properties (State)

    /// All transactions in the app (both income and expense)
    var transactions: [Transaction] = []

    /// Current search query in the transactions list
    var searchText: String = ""

    /// Currently selected category filter (nil = show all)
    var selectedCategoryFilter: ExpenseCategory? = nil

    /// Selected month filter for transactions view
    var selectedMonthFilter: DateFilter = .all

    /// Error message to display to the user
    var errorMessage: String? = nil

    /// Whether to show the error alert
    var showError: Bool = false

    // MARK: - Persistence

    /// Reference to the persistence service for saving/loading
    private let persistenceService: PersistenceService

    // MARK: - Initialization

    init(persistenceService: PersistenceService = .shared) {
        self.persistenceService = persistenceService
        loadTransactions()
    }

    // MARK: - CRUD Operations

    /// Adds a new transaction and saves to disk.
    /// - Parameter transaction: The transaction to add
    func addTransaction(_ transaction: Transaction) {
        transactions.append(transaction)
        saveTransactions()
    }

    /// Updates an existing transaction by matching its UUID.
    /// - Parameter updated: The transaction with updated values
    func updateTransaction(_ updated: Transaction) {
        // Find the index of the transaction with the matching ID
        if let index = transactions.firstIndex(where: { $0.id == updated.id }) {
            transactions[index] = updated
            saveTransactions()
        }
    }

    /// Deletes a transaction by its UUID.
    /// - Parameter id: The UUID of the transaction to remove
    func deleteTransaction(id: UUID) {
        transactions.removeAll { $0.id == id }
        saveTransactions()
    }

    /// Deletes transactions at the given index set (used by SwiftUI's onDelete).
    /// - Parameters:
    ///   - offsets: The indices to delete from the filtered list
    ///   - source: The filtered list those indices refer to
    func deleteTransactions(at offsets: IndexSet, from source: [Transaction]) {
        let idsToDelete = offsets.map { source[$0].id }
        transactions.removeAll { idsToDelete.contains($0.id) }
        saveTransactions()
    }

    /// Removes all transactions and clears persisted data.
    func clearAllTransactions() {
        transactions.removeAll()
        do {
            try persistenceService.deleteAll()
        } catch {
            showErrorMessage("Failed to clear data: \(error.localizedDescription)")
        }
    }

    // MARK: - Persistence Operations

    /// Loads transactions from disk. Called during initialization.
    private func loadTransactions() {
        let loaded = persistenceService.load()
        if loaded.isEmpty && !persistenceService.hasStoredData {
            // First launch — load demo data
            transactions = Self.demoTransactions
            saveTransactions()
        } else {
            transactions = loaded
        }
    }

    /// Saves the current transactions array to disk.
    private func saveTransactions() {
        do {
            try persistenceService.save(transactions)
        } catch {
            showErrorMessage("Failed to save: \(error.localizedDescription)")
        }
    }

    // MARK: - Financial Calculations

    /// Total of all expense transactions (all time).
    var totalExpenses: Decimal {
        transactions
            .filter { $0.transactionType == .expense }
            .reduce(Decimal.zero) { $0 + $1.amount }
    }

    /// Total of all income transactions (all time).
    var totalIncome: Decimal {
        transactions
            .filter { $0.transactionType == .income }
            .reduce(Decimal.zero) { $0 + $1.amount }
    }

    /// Net balance = total income - total expenses.
    var netBalance: Decimal {
        totalIncome - totalExpenses
    }

    /// Total expenses for the current calendar month.
    var currentMonthExpenses: Decimal {
        transactions
            .filter { $0.transactionType == .expense && $0.date.isInCurrentMonth }
            .reduce(Decimal.zero) { $0 + $1.amount }
    }

    /// Total income for the current calendar month.
    var currentMonthIncome: Decimal {
        transactions
            .filter { $0.transactionType == .income && $0.date.isInCurrentMonth }
            .reduce(Decimal.zero) { $0 + $1.amount }
    }

    /// Total expenses for the previous calendar month.
    var previousMonthExpenses: Decimal {
        transactions
            .filter { $0.transactionType == .expense && $0.date.isInPreviousMonth }
            .reduce(Decimal.zero) { $0 + $1.amount }
    }

    /// Balance for the current month = this month's income - this month's expenses.
    var currentMonthBalance: Decimal {
        currentMonthIncome - currentMonthExpenses
    }

    // MARK: - Category Analytics

    /// Spending breakdown by category for the current month.
    /// Uses `Dictionary(grouping:by:)` to group expenses, then `reduce` to sum each group.
    /// Returns an array of tuples sorted by amount (highest first).
    var categorySpending: [(category: ExpenseCategory, amount: Decimal)] {
        let expenses = transactions.filter {
            $0.transactionType == .expense && $0.date.isInCurrentMonth
        }

        // Group transactions by their category
        let grouped = Dictionary(grouping: expenses) { $0.category }

        // Sum the amounts for each category and sort by highest spending
        return grouped.map { (category, transactions) in
            let total = transactions.reduce(Decimal.zero) { $0 + $1.amount }
            return (category: category, amount: total)
        }
        .sorted { $0.amount > $1.amount }
    }

    /// All-time category spending (used for analytics).
    var allTimeCategorySpending: [(category: ExpenseCategory, amount: Decimal)] {
        let expenses = transactions.filter { $0.transactionType == .expense }
        let grouped = Dictionary(grouping: expenses) { $0.category }
        return grouped.map { (category, transactions) in
            let total = transactions.reduce(Decimal.zero) { $0 + $1.amount }
            return (category: category, amount: total)
        }
        .sorted { $0.amount > $1.amount }
    }

    /// Percentage of total monthly spending for a given category.
    /// Returns 0 if there are no expenses (avoids division by zero).
    func categoryPercentage(for category: ExpenseCategory) -> Double {
        let total = currentMonthExpenses
        guard total > 0 else { return 0 }

        let categoryTotal = transactions
            .filter { $0.transactionType == .expense && $0.category == category && $0.date.isInCurrentMonth }
            .reduce(Decimal.zero) { $0 + $1.amount }

        return NSDecimalNumber(decimal: categoryTotal / total).doubleValue * 100
    }

    /// The category with the highest spending this month.
    var highestSpendingCategory: (category: ExpenseCategory, amount: Decimal)? {
        categorySpending.first
    }

    /// Total number of transactions.
    var transactionCount: Int {
        transactions.count
    }

    /// Number of expense transactions this month.
    var currentMonthTransactionCount: Int {
        transactions.filter { $0.date.isInCurrentMonth }.count
    }

    // MARK: - Monthly Trend Data

    /// Spending by month for the last 6 months. Used in Charts.
    /// Returns an array of (month label, total expenses) sorted chronologically.
    var monthlySpendingTrend: [(month: String, amount: Double)] {
        let calendar = Calendar.current
        let now = Date()

        return (0..<6).reversed().map { monthsAgo in
            guard let monthDate = calendar.date(byAdding: .month, value: -monthsAgo, to: now) else {
                return (month: "", amount: 0.0)
            }

            let formatter = DateFormatter()
            formatter.dateFormat = "MMM"
            let label = formatter.string(from: monthDate)

            let monthStart = monthDate.startOfMonth
            let monthEnd = monthDate.endOfMonth

            let total = transactions
                .filter { $0.transactionType == .expense && $0.date >= monthStart && $0.date <= monthEnd }
                .reduce(Decimal.zero) { $0 + $1.amount }

            return (month: label, amount: NSDecimalNumber(decimal: total).doubleValue)
        }
    }

    /// Month-over-month spending change percentage.
    /// Positive means spending increased, negative means decreased.
    var monthOverMonthChange: Double? {
        let previous = NSDecimalNumber(decimal: previousMonthExpenses).doubleValue
        guard previous > 0 else { return nil }
        let current = NSDecimalNumber(decimal: currentMonthExpenses).doubleValue
        return ((current - previous) / previous) * 100
    }

    // MARK: - Filtering and Search

    /// Transactions filtered by search text, category, and date range.
    /// This is the main data source for the transactions list view.
    var filteredTransactions: [Transaction] {
        var result = transactions

        // Apply search filter — matches title or note (case-insensitive)
        if !searchText.isEmpty {
            result = result.filter { transaction in
                transaction.title.localizedCaseInsensitiveContains(searchText) ||
                transaction.note.localizedCaseInsensitiveContains(searchText) ||
                transaction.category.rawValue.localizedCaseInsensitiveContains(searchText)
            }
        }

        // Apply category filter
        if let category = selectedCategoryFilter {
            result = result.filter { $0.category == category }
        }

        // Apply date filter
        switch selectedMonthFilter {
        case .all:
            break
        case .today:
            result = result.filter { Calendar.current.isDateInToday($0.date) }
        case .thisWeek:
            result = result.filter { Calendar.current.isDate($0.date, equalTo: Date(), toGranularity: .weekOfYear) }
        case .thisMonth:
            result = result.filter { $0.date.isInCurrentMonth }
        }

        // Sort by date (newest first)
        return result.sorted { $0.date > $1.date }
    }

    /// Transactions grouped by their date section header.
    /// Used to create sectioned lists in the UI.
    var groupedTransactions: [(key: String, transactions: [Transaction])] {
        let grouped = Dictionary(grouping: filteredTransactions) { $0.date.sectionHeader }

        // Define sort order for section headers
        let order = ["Today", "Yesterday", "This Week", "This Month"]

        return grouped.map { (key: $0.key, transactions: $0.value) }
            .sorted { a, b in
                let indexA = order.firstIndex(of: a.key) ?? Int.max
                let indexB = order.firstIndex(of: b.key) ?? Int.max
                if indexA != indexB {
                    return indexA < indexB
                }
                // For custom month headers, sort reverse chronologically
                return a.key > b.key
            }
    }

    /// Recent transactions (last 5) for the dashboard.
    var recentTransactions: [Transaction] {
        Array(transactions.sorted { $0.date > $1.date }.prefix(5))
    }

    // MARK: - Error Handling

    /// Shows an error message to the user via an alert.
    private func showErrorMessage(_ message: String) {
        errorMessage = message
        showError = true
    }

    // MARK: - Demo Data

    /// Sample transactions loaded on first launch to populate the app.
    /// These make the app look lived-in and help demonstrate all features.
    static var demoTransactions: [Transaction] {
        let calendar = Calendar.current
        let now = Date()

        // Helper to create a date relative to today
        func daysAgo(_ days: Int) -> Date {
            calendar.date(byAdding: .day, value: -days, to: now) ?? now
        }

        return [
            // Current month transactions
            Transaction(title: "Starbucks Coffee", amount: 250, category: .foodAndDining,
                       date: daysAgo(0), note: "Morning cappuccino", transactionType: .expense),
            Transaction(title: "Uber Ride", amount: 180, category: .transportation,
                       date: daysAgo(0), note: "Office commute", transactionType: .expense),
            Transaction(title: "Grocery Shopping", amount: 1250, category: .groceries,
                       date: daysAgo(1), note: "Weekly groceries from BigBasket", transactionType: .expense),
            Transaction(title: "Movie Tickets", amount: 450, category: .entertainment,
                       date: daysAgo(2), note: "Weekend movie with friends", transactionType: .expense),
            Transaction(title: "Monthly Stipend", amount: 12000, category: .income,
                       date: daysAgo(3), note: "November stipend", transactionType: .income),
            Transaction(title: "Electricity Bill", amount: 950, category: .billsAndUtilities,
                       date: daysAgo(4), note: "November electricity", transactionType: .expense),
            Transaction(title: "Pharmacy", amount: 350, category: .health,
                       date: daysAgo(5), note: "Vitamins and cold medicine", transactionType: .expense),
            Transaction(title: "Online Course", amount: 499, category: .education,
                       date: daysAgo(6), note: "Udemy iOS development course", transactionType: .expense),
            Transaction(title: "Amazon Shopping", amount: 1800, category: .shopping,
                       date: daysAgo(7), note: "New phone case and cable", transactionType: .expense),
            Transaction(title: "Metro Card Recharge", amount: 500, category: .transportation,
                       date: daysAgo(8), note: "Monthly metro recharge", transactionType: .expense),
            Transaction(title: "Freelance Payment", amount: 8000, category: .income,
                       date: daysAgo(10), note: "Website project payment", transactionType: .income),
            Transaction(title: "Zomato Order", amount: 380, category: .foodAndDining,
                       date: daysAgo(11), note: "Dinner delivery", transactionType: .expense),
            Transaction(title: "Gym Membership", amount: 1200, category: .health,
                       date: daysAgo(14), note: "Monthly gym fee", transactionType: .expense),
            Transaction(title: "Train Ticket", amount: 650, category: .travel,
                       date: daysAgo(16), note: "Weekend trip to Pune", transactionType: .expense),
            Transaction(title: "Netflix Subscription", amount: 199, category: .entertainment,
                       date: daysAgo(18), note: "Monthly subscription", transactionType: .expense),

            // Previous month transactions (for month-over-month comparison)
            Transaction(title: "Rent Transfer", amount: 15000, category: .income,
                       date: daysAgo(35), note: "October stipend", transactionType: .income),
            Transaction(title: "Swiggy Order", amount: 420, category: .foodAndDining,
                       date: daysAgo(36), note: "Lunch delivery", transactionType: .expense),
            Transaction(title: "Bus Pass", amount: 800, category: .transportation,
                       date: daysAgo(38), note: "Monthly bus pass", transactionType: .expense),
            Transaction(title: "Bookstore", amount: 550, category: .education,
                       date: daysAgo(40), note: "Programming books", transactionType: .expense),
            Transaction(title: "Mobile Recharge", amount: 299, category: .billsAndUtilities,
                       date: daysAgo(42), note: "Prepaid recharge", transactionType: .expense),
        ]
    }
}

// MARK: - Date Filter Enum

/// Filter options for the transaction list date selector.
enum DateFilter: String, CaseIterable {
    case all = "All"
    case today = "Today"
    case thisWeek = "This Week"
    case thisMonth = "This Month"
}
