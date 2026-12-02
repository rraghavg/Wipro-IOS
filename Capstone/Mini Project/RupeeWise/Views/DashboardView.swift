// DashboardView.swift
// RupeeWise
//
// The main home screen showing a financial overview.
// Displays: greeting, monthly summary card, recent transactions, and category breakdown.

import SwiftUI

/// The dashboard / home screen — the first thing users see.
///
/// Design philosophy: Show the user their financial position at a glance.
/// The premium card at the top shows key numbers, and recent activity below
/// gives context without overwhelming.
struct DashboardView: View {
    @Environment(TransactionViewModel.self) private var viewModel
    @Binding var showAddTransaction: Bool

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 24) {
                // MARK: - Header with greeting
                headerSection

                // MARK: - Financial Summary Card
                summaryCard

                // MARK: - Quick Category Overview
                if !viewModel.categorySpending.isEmpty {
                    categoryOverview
                }

                // MARK: - Recent Transactions
                recentTransactionsSection
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 32)
        }
        .background(Color("PrimaryBackground"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showAddTransaction = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                        .foregroundStyle(Color("Golden"))
                }
            }
        }
    }

    // MARK: - Header Section

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(greetingText)
                .font(.subheadline)
                .foregroundStyle(Color("SecondaryText"))

            Text("RupeeWise")
                .font(.title.bold())
                .foregroundStyle(Color("PrimaryText"))

            Text(Date().monthYear)
                .font(.subheadline)
                .foregroundStyle(Color("SecondaryText"))
        }
        .padding(.top, 8)
    }

    /// Returns a time-appropriate greeting.
    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12:  return "Good Morning ☀️"
        case 12..<17: return "Good Afternoon☀️"
        case 17..<21: return "Good Evening 🌅"
        default:      return "Good Night 🌙"
        }
    }

    // MARK: - Summary Card

    private var summaryCard: some View {
        VStack(spacing: 20) {
            // Monthly spending total
            VStack(spacing: 4) {
                Text("This Month")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.7))

                Text(CurrencyFormatter.formatDecimal(viewModel.currentMonthExpenses))
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .contentTransition(.numericText())
            }

            // Divider
            Rectangle()
                .fill(.white.opacity(0.15))
                .frame(height: 1)

            // Income, Expenses, Balance row
            HStack(spacing: 0) {
                summaryItem(
                    title: "Income",
                    amount: viewModel.currentMonthIncome,
                    icon: "arrow.down.circle.fill",
                    color: .yellow
                )

                Spacer()

                summaryItem(
                    title: "Expenses",
                    amount: viewModel.currentMonthExpenses,
                    icon: "arrow.up.circle.fill",
                    color: Color(red: 0.9, green: 0.5, blue: 0.45)
                )

                Spacer()

                summaryItem(
                    title: "Balance",
                    amount: viewModel.currentMonthBalance,
                    icon: "equal.circle.fill",
                    color: .white
                )
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color("AccentGreen"),
                            Color("AccentGreen").opacity(0.85)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .shadow(color: Color("AccentGreen").opacity(0.25), radius: 16, x: 0, y: 8)
    }

    private func summaryItem(title: String, amount: Decimal, icon: String, color: Color) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(color)

            Text(title)
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.7))

            Text(CurrencyFormatter.formatDecimal(amount))
                .font(.subheadline.bold())
                .foregroundStyle(.white)
                .monospacedDigit()
        }
    }

    // MARK: - Category Overview

    private var categoryOverview: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Top Categories")
                    .font(.headline)
                    .foregroundStyle(Color("PrimaryText"))

                Spacer()
            }

            VStack(spacing: 10) {
                ForEach(Array(viewModel.categorySpending.prefix(4)), id: \.category) { item in
                    categoryRow(item: item)
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color("CardBackground"))
        )
        .shadow(color: .black.opacity(0.04), radius: 8, x: 0, y: 4)
    }

    private func categoryRow(item: (category: ExpenseCategory, amount: Decimal)) -> some View {
        let percentage = viewModel.categoryPercentage(for: item.category)

        return HStack(spacing: 12) {
            // Category icon
            Image(systemName: item.category.iconName)
                .font(.caption)
                .foregroundStyle(item.category.color)
                .frame(width: 32, height: 32)
                .background(item.category.backgroundColor)
                .clipShape(RoundedRectangle(cornerRadius: 8))

            // Category name
            Text(item.category.rawValue)
                .font(.subheadline)
                .foregroundStyle(Color("PrimaryText"))

            Spacer()

            // Percentage and amount
            VStack(alignment: .trailing, spacing: 2) {
                Text(CurrencyFormatter.formatDecimal(item.amount))
                    .font(.subheadline.bold())
                    .foregroundStyle(Color("PrimaryText"))
                    .monospacedDigit()

                Text("\(Int(percentage))%")
                    .font(.caption2)
                    .foregroundStyle(Color("SecondaryText"))
            }
        }
    }

    // MARK: - Recent Transactions

    private var recentTransactionsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Recent Activity")
                    .font(.headline)
                    .foregroundStyle(Color("PrimaryText"))

                Spacer()

                // This text is not a navigation link; it's just informational
                Text("Latest")
                    .font(.caption)
                    .foregroundStyle(Color("SecondaryText"))
            }

            if viewModel.recentTransactions.isEmpty {
                // Empty state
                VStack(spacing: 12) {
                    Image(systemName: "tray")
                        .font(.system(size: 32))
                        .foregroundStyle(Color("SecondaryText").opacity(0.5))

                    Text("No transactions yet")
                        .font(.subheadline)
                        .foregroundStyle(Color("SecondaryText"))

                    Button {
                        showAddTransaction = true
                    } label: {
                        Text("Add Your First Transaction")
                            .font(.subheadline.bold())
                            .foregroundStyle(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                            .background(Color("AccentGreen"))
                            .clipShape(Capsule())
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 32)
            } else {
                VStack(spacing: 2) {
                    ForEach(viewModel.recentTransactions) { transaction in
                        TransactionRow(transaction: transaction)
                        if transaction.id != viewModel.recentTransactions.last?.id {
                            Divider()
                                .padding(.leading, 48)
                        }
                    }
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color("CardBackground"))
        )
        .shadow(color: .black.opacity(0.04), radius: 8, x: 0, y: 4)
    }
}
