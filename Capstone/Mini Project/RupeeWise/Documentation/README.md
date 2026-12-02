# RupeeWise — Personal Expense Tracker

> *"Understand your money without making money management complicated."*

<p align="center">
  <strong>A beautifully designed iOS expense tracker built with SwiftUI</strong>
</p>

---

## 📋 Problem Statement

Students and young professionals often struggle to track their daily expenses. Without a simple and intuitive tool, it's easy to lose track of where money goes each month. Most finance apps are either too complex, require account creation, or collect unnecessary personal data.

**RupeeWise** solves this by providing a minimal, offline-first expense tracker that works entirely on-device — no sign-ups, no cloud sync, no data collection.

## 🎯 Target Users

- College students managing stipends and allowances
- Young professionals tracking monthly budgets
- Anyone who wants a simple, private expense tracking solution

## 🏆 Project Objectives

1. Record daily income and expense transactions
2. Understand spending patterns through visual analytics
3. Organize transactions by category with search and filtering
4. Persist all data locally without requiring internet
5. Demonstrate clean MVVM architecture with SwiftUI
6. Implement comprehensive unit testing

## ✨ Features

| Feature | Status |
|---------|--------|
| ✅ Add new transactions (income/expense) | Working |
| ✅ Edit existing transactions | Working |
| ✅ Delete transactions (swipe + context menu) | Working |
| ✅ Dashboard with financial overview | Working |
| ✅ Category-wise spending breakdown | Working |
| ✅ Monthly spending trends (bar chart) | Working |
| ✅ Donut chart for category visualization | Working |
| ✅ Search transactions by title/category | Working |
| ✅ Filter by date (Today/Week/Month/All) | Working |
| ✅ Filter by category | Working |
| ✅ Month-over-month spending comparison | Working |
| ✅ Local JSON data persistence | Working |
| ✅ Input validation with error messages | Working |
| ✅ Empty states for all screens | Working |
| ✅ Demo data on first launch | Working |
| ✅ Clear all data option | Working |
| ✅ 13 unit tests | Working |
| ✅ Dark mode support | Working |

## 🛠️ Technology Stack

| Component | Technology |
|-----------|-----------|
| Language | Swift |
| UI Framework | SwiftUI |
| Architecture | MVVM (Model-View-ViewModel) |
| Charts | Swift Charts |
| Persistence | Codable + JSON |
| Testing | XCTest |
| Navigation | Native TabView |
| Currency | Indian Rupee (₹) |
| Min. Deployment | iOS 17.0 |

## 🏗️ Architecture — MVVM

RupeeWise follows the **Model-View-ViewModel (MVVM)** pattern, which separates the app into three clear layers:

### Architecture Diagram

```mermaid
graph TD
    subgraph Views ["🖥️ Views (SwiftUI)"]
        A[DashboardView]
        B[TransactionsView]
        C[AddTransactionView]
        D[AnalyticsView]
        E[SettingsView]
        F[TransactionRow]
    end

    subgraph ViewModel ["🧠 ViewModel"]
        G[TransactionViewModel]
    end

    subgraph Models ["📦 Models"]
        H[Transaction]
        I[ExpenseCategory]
    end

    subgraph Services ["💾 Services"]
        J[PersistenceService]
    end

    subgraph Utilities ["🔧 Utilities"]
        K[CurrencyFormatter]
        L[DateHelpers]
        M[ValidationHelper]
    end

    A --> G
    B --> G
    C --> G
    D --> G
    E --> G
    F --> H
    G --> H
    G --> I
    G --> J
    C --> M
    A --> K
    D --> K
    G --> L
```

### Layer Responsibilities

| Layer | Responsibility | Example |
|-------|---------------|---------|
| **Model** | Defines the data structure | `Transaction` struct holds title, amount, category, date |
| **View** | Displays data and captures user input | `DashboardView` shows the financial summary card |
| **ViewModel** | Business logic, calculations, state management | `TransactionViewModel` calculates totals, filters, and saves |
| **Service** | Data persistence (read/write to disk) | `PersistenceService` saves/loads JSON file |
| **Utility** | Shared helper functions | `CurrencyFormatter` formats ₹ amounts consistently |

### Why MVVM?
- **Separation of concerns**: Each layer has one job
- **Testability**: ViewModel logic can be tested independently from the UI
- **Maintainability**: Changes to one layer don't break others
- **SwiftUI-friendly**: `@Observable` ViewModel integrates naturally with SwiftUI's data flow

## 📂 Folder Structure

```
Capstone/Mini Project/RupeeWise/
├── App/
│   └── RupeeWiseApp.swift           # App entry point
├── Models/
│   ├── Transaction.swift            # Transaction data model
│   └── ExpenseCategory.swift        # Category enum with icons & colors
├── Views/
│   ├── ContentView.swift            # Root view with tab bar
│   ├── DashboardView.swift          # Home screen with overview
│   ├── TransactionsView.swift       # Full transaction history
│   ├── AddTransactionView.swift     # Add/Edit transaction form
│   ├── AnalyticsView.swift          # Charts and analytics
│   ├── SettingsView.swift           # Settings and app info
│   └── Components/
│       └── TransactionRow.swift     # Reusable transaction row
├── ViewModels/
│   └── TransactionViewModel.swift   # Central business logic
├── Services/
│   └── PersistenceService.swift     # JSON file persistence
├── Utilities/
│   ├── CurrencyFormatter.swift      # INR formatting
│   ├── DateHelpers.swift            # Date extensions
│   └── ValidationHelper.swift       # Input validation
├── Resources/
│   └── Assets.xcassets/             # Colors and assets
├── Tests/
│   └── RupeeWiseTests.swift         # 13 unit tests
└── Documentation/
    ├── README.md                    # This file
    └── RupeeWise_Interview_and_Architecture_Guide.pdf
```

## 📊 Data Model

### Transaction
```swift
struct Transaction: Identifiable, Codable, Equatable {
    let id: UUID              // Unique identifier
    var title: String         // e.g., "Starbucks Coffee"
    var amount: Decimal       // Financial amount (Decimal for precision)
    var category: ExpenseCategory  // Category enum
    var date: Date            // Transaction date
    var note: String          // Optional description
    var transactionType: TransactionType  // .income or .expense
}
```

**Why Decimal instead of Double?**
Floating-point numbers (Double) can cause rounding errors with money:
- `0.1 + 0.2 = 0.30000000000000004` (with Double)
- `0.1 + 0.2 = 0.3` (with Decimal)

### ExpenseCategory
An enum with 10 expense categories + 1 income category, each with:
- An SF Symbol icon name
- A display color for charts
- A background color for icon badges

## 💾 Persistence Approach

RupeeWise uses **Codable + JSON file persistence**:

1. Transactions are encoded to JSON using `JSONEncoder` with ISO 8601 dates
2. The JSON file is saved to the app's **Documents directory**
3. The file uses `.atomic` writing (write-complete-or-not-at-all to prevent corruption)
4. `.completeFileProtection` encrypts the file when the device is locked
5. On load, if the file is corrupted, the app handles the error gracefully (returns empty array)

**Why JSON instead of SwiftData?**
- Simpler to understand and explain
- No dependency on specific iOS version quirks
- Easy to debug (you can read the JSON file)
- Perfectly adequate for a personal expense tracker

## 🚀 Setup Instructions

### Prerequisites
- macOS with Xcode 15.0 or later
- iOS 17.0+ Simulator or device

### How to Run

1. Open `Wipro IOS.xcodeproj` in Xcode
2. Select the **RupeeWise** scheme from the scheme selector
3. Choose an iOS Simulator (e.g., iPhone 16)
4. Press **⌘R** (Cmd + R) to build and run
5. The app will launch with demo transactions pre-populated

### How to Run Unit Tests

1. Open `Wipro IOS.xcodeproj` in Xcode
2. Select the **RupeeWise** scheme
3. Press **⌘U** (Cmd + U) to run all tests
4. View results in the Test navigator (⌘6)

Or from terminal:
```bash
xcodebuild test \
  -project "Wipro IOS.xcodeproj" \
  -scheme RupeeWise \
  -destination 'platform=iOS Simulator,name=iPhone 16'
```

## 🧪 Unit Tests (13 Tests)

| # | Test | What It Verifies |
|---|------|-----------------|
| 1 | `testTotalExpenseCalculation` | Expenses sum correctly, excluding income |
| 2 | `testTotalIncomeCalculation` | Income sums correctly, excluding expenses |
| 3 | `testNetBalanceCalculation` | Balance = income − expenses |
| 4 | `testCategoryWiseSpending` | Category grouping and summing works |
| 5 | `testSearchFiltering` | Search matches transaction titles |
| 6 | `testRejectZeroAmount` | Zero amounts are rejected |
| 7 | `testRejectNegativeAmount` | Negative amounts are rejected |
| 8 | `testRejectEmptyTitle` | Empty/whitespace titles are rejected |
| 9 | `testCurrentMonthFiltering` | Only current-month transactions are included |
| 10 | `testEmptyDatasetHandling` | No crashes with zero transactions |
| 11 | `testCRUDOperations` | Add, update, and delete all work |
| 12 | `testRejectInvalidNumericInput` | Non-numeric strings are rejected |
| 13 | `testCategoryFiltering` | Category filter shows correct results |

## ⚠️ Known Limitations

1. **No App Icon**: A custom app icon asset has not been designed (uses default)
2. **No iCloud Sync**: Data is stored locally only — no cross-device sync
3. **No Budgeting**: No budget-setting or spending-limit alerts
4. **No Export**: No option to export transactions to CSV/PDF
5. **No Biometric Lock**: No Face ID/Touch ID lock screen
6. **No Widgets**: No home screen widgets for quick stats
7. **Currency**: Hardcoded to Indian Rupee (₹) — not configurable

## 🔮 Future Improvements

- [ ] Custom app icon design
- [ ] iCloud sync for multi-device support
- [ ] Monthly budget setting with alerts
- [ ] Export transactions to CSV
- [ ] Recurring transactions (auto-add monthly bills)
- [ ] Face ID / Touch ID authentication
- [ ] Home screen widgets
- [ ] Multi-currency support
- [ ] Photo receipts attached to transactions
- [ ] Spending notifications and insights

## 🔒 Privacy & Security

- ✅ All data stored locally on device
- ✅ No internet connection required
- ✅ No user accounts or authentication
- ✅ No analytics or tracking SDKs
- ✅ No third-party dependencies
- ✅ No personal data collection
- ✅ File encryption when device is locked

---

**RupeeWise** — Built with ❤️ as an iOS capstone project
