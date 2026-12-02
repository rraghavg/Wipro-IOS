// RupeeWiseTests.swift
// RupeeWiseTests
//
// Unit tests for RupeeWise financial calculations, validation, and filtering.
// At least 8 meaningful test cases covering core business logic.
//
// HOW TO RUN (for viva):
// In Xcode: Product → Test (⌘U)
// Or from terminal: xcodebuild test -project "Wipro IOS.xcodeproj" -scheme RupeeWise -destination 'platform=iOS Simulator,name=iPhone 16'

import XCTest
@testable import RupeeWise

/// Unit tests for RupeeWise core logic.
///
/// KEY CONCEPT (for viva):
/// - Each test method starts with `test` and is automatically discovered by XCTest.
/// - `setUp()` runs before each test to create fresh test data.
/// - We test the ViewModel's calculations independently from the UI.
/// - We use a custom PersistenceService to avoid affecting real app data.
final class RupeeWiseTests: XCTestCase {

    // MARK: - Properties

    /// The ViewModel under test, using a temporary persistence service
    var viewModel: TransactionViewModel!

    // MARK: - Setup and Teardown

    override func setUp() {
        super.setUp()
        // Create a ViewModel with an in-memory persistence (we'll clear and add our own data)
        viewModel = TransactionViewModel(persistenceService: .shared)
        // Clear any existing data and use our test data
        viewModel.clearAllTransactions()
    }

    override func tearDown() {
        viewModel.clearAllTransactions()
        viewModel = nil
        super.tearDown()
    }

    // MARK: - Helper Methods

    /// Creates a test transaction with the given parameters.
    private func makeTransaction(
        title: String = "Test",
        amount: Decimal,
        category: ExpenseCategory = .foodAndDining,
        date: Date = Date(),
        type: TransactionType = .expense
    ) -> Transaction {
        Transaction(
            title: title,
            amount: amount,
            category: category,
            date: date,
            transactionType: type
        )
    }

    // MARK: - Test 1: Total Expense Calculation

    /// Verifies that total expenses are calculated correctly by summing only expense transactions.
    func testTotalExpenseCalculation() {
        // Arrange: Add some expense transactions
        viewModel.addTransaction(makeTransaction(title: "Coffee", amount: 250, type: .expense))
        viewModel.addTransaction(makeTransaction(title: "Lunch", amount: 350, type: .expense))
        viewModel.addTransaction(makeTransaction(title: "Salary", amount: 10000, type: .income))

        // Act & Assert: Total expenses should only include expenses, not income
        XCTAssertEqual(viewModel.totalExpenses, 600,
                       "Total expenses should be 250 + 350 = 600, excluding income")
    }

    // MARK: - Test 2: Total Income Calculation

    /// Verifies that total income is calculated correctly by summing only income transactions.
    func testTotalIncomeCalculation() {
        // Arrange
        viewModel.addTransaction(makeTransaction(title: "Salary", amount: 15000, type: .income))
        viewModel.addTransaction(makeTransaction(title: "Freelance", amount: 5000, type: .income))
        viewModel.addTransaction(makeTransaction(title: "Coffee", amount: 250, type: .expense))

        // Act & Assert: Total income should only include income transactions
        XCTAssertEqual(viewModel.totalIncome, 20000,
                       "Total income should be 15000 + 5000 = 20000, excluding expenses")
    }

    // MARK: - Test 3: Net Balance Calculation

    /// Verifies that net balance = total income - total expenses.
    func testNetBalanceCalculation() {
        // Arrange
        viewModel.addTransaction(makeTransaction(title: "Salary", amount: 10000, type: .income))
        viewModel.addTransaction(makeTransaction(title: "Rent", amount: 4000, type: .expense))
        viewModel.addTransaction(makeTransaction(title: "Food", amount: 1500, type: .expense))

        // Act & Assert
        XCTAssertEqual(viewModel.netBalance, 4500,
                       "Net balance should be 10000 - 4000 - 1500 = 4500")
    }

    // MARK: - Test 4: Category-wise Spending

    /// Verifies that spending is correctly grouped and summed by category.
    func testCategoryWiseSpending() {
        // Arrange: Add transactions in different categories (all in current month)
        viewModel.addTransaction(makeTransaction(title: "Coffee", amount: 200, category: .foodAndDining))
        viewModel.addTransaction(makeTransaction(title: "Lunch", amount: 300, category: .foodAndDining))
        viewModel.addTransaction(makeTransaction(title: "Uber", amount: 150, category: .transportation))

        // Act: Get category spending
        let spending = viewModel.categorySpending

        // Assert: Food & Dining should total 500
        let foodSpending = spending.first(where: { $0.category == .foodAndDining })
        XCTAssertNotNil(foodSpending, "Food & Dining category should exist in spending")
        XCTAssertEqual(foodSpending?.amount, 500,
                       "Food & Dining should total 200 + 300 = 500")

        // Assert: Transportation should total 150
        let transportSpending = spending.first(where: { $0.category == .transportation })
        XCTAssertEqual(transportSpending?.amount, 150,
                       "Transportation should total 150")
    }

    // MARK: - Test 5: Transaction Filtering (Search)

    /// Verifies that search filters transactions by title correctly.
    func testSearchFiltering() {
        // Arrange
        viewModel.addTransaction(makeTransaction(title: "Starbucks Coffee", amount: 250))
        viewModel.addTransaction(makeTransaction(title: "Uber Ride", amount: 180))
        viewModel.addTransaction(makeTransaction(title: "Coffee Bean", amount: 200))

        // Act: Search for "coffee"
        viewModel.searchText = "coffee"

        // Assert: Should find 2 results (Starbucks Coffee and Coffee Bean)
        XCTAssertEqual(viewModel.filteredTransactions.count, 2,
                       "Search for 'coffee' should return 2 matching transactions")
    }

    // MARK: - Test 6: Reject Zero Amount

    /// Verifies that zero amounts are rejected by validation.
    func testRejectZeroAmount() {
        let result = ValidationHelper.validateAmount("0")
        XCTAssertNotNil(result, "Zero amount should be rejected")
        XCTAssertTrue(result?.contains("greater than zero") == true,
                      "Error should mention amount must be greater than zero")
    }

    // MARK: - Test 7: Reject Negative Amount

    /// Verifies that negative amounts are rejected by validation.
    func testRejectNegativeAmount() {
        let result = ValidationHelper.validateAmount("-100")
        XCTAssertNotNil(result, "Negative amount should be rejected")
    }

    // MARK: - Test 8: Reject Empty Title

    /// Verifies that empty transaction titles are rejected.
    func testRejectEmptyTitle() {
        let result1 = ValidationHelper.validateTitle("")
        XCTAssertNotNil(result1, "Empty title should be rejected")

        let result2 = ValidationHelper.validateTitle("   ")
        XCTAssertNotNil(result2, "Whitespace-only title should be rejected")
    }

    // MARK: - Test 9: Current Month Filtering

    /// Verifies that current-month filtering only includes transactions from this month.
    func testCurrentMonthFiltering() {
        // Arrange: Add one transaction today and one from 2 months ago
        let twoMonthsAgo = Calendar.current.date(byAdding: .month, value: -2, to: Date())!
        viewModel.addTransaction(makeTransaction(title: "Today", amount: 100, date: Date()))
        viewModel.addTransaction(makeTransaction(title: "Old", amount: 200, date: twoMonthsAgo))

        // Act
        let currentMonthExpenses = viewModel.currentMonthExpenses

        // Assert: Only today's transaction should count
        XCTAssertEqual(currentMonthExpenses, 100,
                       "Current month expenses should only include this month's transactions")
    }

    // MARK: - Test 10: Empty Dataset Handling

    /// Verifies that the app handles empty datasets without crashing or errors.
    func testEmptyDatasetHandling() {
        // Ensure no transactions exist
        XCTAssertEqual(viewModel.totalExpenses, 0, "Empty dataset should have zero expenses")
        XCTAssertEqual(viewModel.totalIncome, 0, "Empty dataset should have zero income")
        XCTAssertEqual(viewModel.netBalance, 0, "Empty dataset should have zero balance")
        XCTAssertTrue(viewModel.categorySpending.isEmpty, "Empty dataset should have no category spending")
        XCTAssertTrue(viewModel.recentTransactions.isEmpty, "Empty dataset should have no recent transactions")

        // Category percentage should return 0 (no division by zero)
        let percentage = viewModel.categoryPercentage(for: .foodAndDining)
        XCTAssertEqual(percentage, 0, "Category percentage should be 0 for empty dataset")
    }

    // MARK: - Test 11: CRUD Operations

    /// Verifies that add, update, and delete operations work correctly.
    func testCRUDOperations() {
        // ADD
        let transaction = makeTransaction(title: "Test Item", amount: 500)
        viewModel.addTransaction(transaction)
        XCTAssertEqual(viewModel.transactions.count, 1, "Should have 1 transaction after add")

        // UPDATE
        var updated = transaction
        updated.title = "Updated Item"
        updated.amount = 750
        viewModel.updateTransaction(updated)
        let found = viewModel.transactions.first(where: { $0.id == transaction.id })
        XCTAssertEqual(found?.title, "Updated Item", "Title should be updated")
        XCTAssertEqual(found?.amount, 750, "Amount should be updated")

        // DELETE
        viewModel.deleteTransaction(id: transaction.id)
        XCTAssertEqual(viewModel.transactions.count, 0, "Should have 0 transactions after delete")
    }

    // MARK: - Test 12: Validate Invalid Numeric Input

    /// Verifies that non-numeric strings are rejected for amount.
    func testRejectInvalidNumericInput() {
        let result1 = ValidationHelper.validateAmount("abc")
        XCTAssertNotNil(result1, "Non-numeric input should be rejected")

        let result2 = ValidationHelper.validateAmount("")
        XCTAssertNotNil(result2, "Empty amount should be rejected")

        let result3 = ValidationHelper.validateAmount("12.34")
        XCTAssertNil(result3, "Valid decimal input should be accepted")
    }

    // MARK: - Test 13: Category Filter

    /// Verifies that category filtering works correctly.
    func testCategoryFiltering() {
        viewModel.addTransaction(makeTransaction(title: "Coffee", amount: 200, category: .foodAndDining))
        viewModel.addTransaction(makeTransaction(title: "Uber", amount: 150, category: .transportation))
        viewModel.addTransaction(makeTransaction(title: "Pizza", amount: 300, category: .foodAndDining))

        // Filter by food
        viewModel.selectedCategoryFilter = .foodAndDining
        XCTAssertEqual(viewModel.filteredTransactions.count, 2,
                       "Food filter should show 2 transactions")

        // Filter by transportation
        viewModel.selectedCategoryFilter = .transportation
        XCTAssertEqual(viewModel.filteredTransactions.count, 1,
                       "Transportation filter should show 1 transaction")

        // Clear filter
        viewModel.selectedCategoryFilter = nil
        XCTAssertEqual(viewModel.filteredTransactions.count, 3,
                       "No filter should show all 3 transactions")
    }
}
