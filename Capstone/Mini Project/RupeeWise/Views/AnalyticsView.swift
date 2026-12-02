// AnalyticsView.swift
// RupeeWise
//
// Visual spending analytics with charts and category breakdowns.
// Uses Swift Charts framework for native, beautiful data visualization.

import SwiftUI
import Charts

/// Analytics screen showing spending insights through charts and summaries.
///
/// KEY CONCEPT (for viva):
/// - Swift Charts is Apple's native charting framework (iOS 16+).
/// - All data comes from the ViewModel's computed properties.
/// - Charts automatically update when transaction data changes.
/// - We use `filter`, `map`, `reduce`, and `Dictionary(grouping:by:)` for data processing.
struct AnalyticsView: View {
    @Environment(TransactionViewModel.self) private var viewModel

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                // MARK: - Summary Stats
                summaryStats

                // MARK: - Monthly Trend Chart
                monthlyTrendChart

                // MARK: - Category Breakdown
                categoryBreakdown

                // MARK: - Month Comparison
                monthComparison

                // MARK: - Quick Stats
                quickStats
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 32)
        }
        .background(Color("PrimaryBackground"))
        .navigationTitle("Analytics")
    }

    // MARK: - Summary Stats Row

    private var summaryStats: some View {
        HStack(spacing: 12) {
            statCard(
                title: "This Month",
                amount: viewModel.currentMonthExpenses,
                icon: "calendar",
                color: Color(red: 0.9, green: 0.5, blue: 0.45)
            )

            statCard(
                title: "Income",
                amount: viewModel.currentMonthIncome,
                icon: "arrow.down",
                color: Color("AccentGreen")
            )
        }
    }

    private func statCard(title: String, amount: Decimal, icon: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.caption)
                    .foregroundStyle(color)
                Text(title)
                    .font(.caption)
                    .foregroundStyle(Color("SecondaryText"))
            }

            Text(CurrencyFormatter.formatDecimal(amount))
                .font(.title3.bold())
                .foregroundStyle(Color("PrimaryText"))
                .monospacedDigit()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color("CardBackground"))
        )
        .shadow(color: .black.opacity(0.03), radius: 6, x: 0, y: 3)
    }

    // MARK: - Monthly Trend Chart

    private var monthlyTrendChart: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Spending Trend")
                .font(.headline)
                .foregroundStyle(Color("PrimaryText"))

            if viewModel.monthlySpendingTrend.contains(where: { $0.amount > 0 }) {
                Chart {
                    ForEach(viewModel.monthlySpendingTrend, id: \.month) { data in
                        BarMark(
                            x: .value("Month", data.month),
                            y: .value("Amount", data.amount)
                        )
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color("AccentGreen"), Color("AccentGreen").opacity(0.6)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .cornerRadius(6)
                    }
                }
                .chartYAxis {
                    AxisMarks(position: .leading) { value in
                        AxisValueLabel {
                            if let amount = value.as(Double.self) {
                                Text(CurrencyFormatter.format(amount))
                                    .font(.caption2)
                            }
                        }
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [4]))
                            .foregroundStyle(Color("SecondaryText").opacity(0.2))
                    }
                }
                .chartXAxis {
                    AxisMarks { value in
                        AxisValueLabel()
                            .font(.caption)
                    }
                }
                .frame(height: 200)
            } else {
                noDataPlaceholder(message: "No spending data to display trends.")
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color("CardBackground"))
        )
        .shadow(color: .black.opacity(0.03), radius: 6, x: 0, y: 3)
    }

    // MARK: - Category Breakdown

    private var categoryBreakdown: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("By Category")
                .font(.headline)
                .foregroundStyle(Color("PrimaryText"))

            if viewModel.categorySpending.isEmpty {
                noDataPlaceholder(message: "No expenses this month to show categories.")
            } else {
                // Donut chart
                Chart {
                    ForEach(viewModel.categorySpending, id: \.category) { item in
                        SectorMark(
                            angle: .value("Amount", item.amount.doubleValue),
                            innerRadius: .ratio(0.6),
                            angularInset: 2
                        )
                        .foregroundStyle(item.category.color)
                        .cornerRadius(4)
                    }
                }
                .frame(height: 200)

                // Category legend list
                VStack(spacing: 10) {
                    ForEach(viewModel.categorySpending, id: \.category) { item in
                        HStack(spacing: 12) {
                            Circle()
                                .fill(item.category.color)
                                .frame(width: 10, height: 10)

                            Image(systemName: item.category.iconName)
                                .font(.caption)
                                .foregroundStyle(item.category.color)
                                .frame(width: 20)

                            Text(item.category.rawValue)
                                .font(.subheadline)
                                .foregroundStyle(Color("PrimaryText"))

                            Spacer()

                            Text("\(Int(viewModel.categoryPercentage(for: item.category)))%")
                                .font(.caption)
                                .foregroundStyle(Color("SecondaryText"))
                                .monospacedDigit()

                            Text(CurrencyFormatter.formatDecimal(item.amount))
                                .font(.subheadline.bold())
                                .foregroundStyle(Color("PrimaryText"))
                                .monospacedDigit()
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
        .shadow(color: .black.opacity(0.03), radius: 6, x: 0, y: 3)
    }

    // MARK: - Month Comparison

    private var monthComparison: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("vs Last Month")
                .font(.headline)
                .foregroundStyle(Color("PrimaryText"))

            HStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("This Month")
                        .font(.caption)
                        .foregroundStyle(Color("SecondaryText"))
                    Text(CurrencyFormatter.formatDecimal(viewModel.currentMonthExpenses))
                        .font(.title3.bold())
                        .foregroundStyle(Color("PrimaryText"))
                        .monospacedDigit()
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text("Last Month")
                        .font(.caption)
                        .foregroundStyle(Color("SecondaryText"))
                    Text(CurrencyFormatter.formatDecimal(viewModel.previousMonthExpenses))
                        .font(.title3.bold())
                        .foregroundStyle(Color("PrimaryText"))
                        .monospacedDigit()
                }
            }

            // Change indicator
            if let change = viewModel.monthOverMonthChange {
                HStack(spacing: 6) {
                    Image(systemName: change >= 0 ? "arrow.up.right" : "arrow.down.right")
                        .font(.caption)

                    Text(String(format: "%.1f%%", abs(change)))
                        .font(.subheadline.bold())
                        .monospacedDigit()

                    Text(change >= 0 ? "more than last month" : "less than last month")
                        .font(.caption)
                        .foregroundStyle(Color("SecondaryText"))
                }
                .foregroundStyle(change >= 0
                    ? Color(red: 0.9, green: 0.5, blue: 0.45)
                    : Color("AccentGreen"))
                .padding(.top, 4)
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color("CardBackground"))
        )
        .shadow(color: .black.opacity(0.03), radius: 6, x: 0, y: 3)
    }

    // MARK: - Quick Stats

    private var quickStats: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Overview")
                .font(.headline)
                .foregroundStyle(Color("PrimaryText"))

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                quickStatItem(
                    title: "Total Transactions",
                    value: "\(viewModel.transactionCount)",
                    icon: "number"
                )

                quickStatItem(
                    title: "This Month",
                    value: "\(viewModel.currentMonthTransactionCount)",
                    icon: "calendar.badge.clock"
                )

                if let highest = viewModel.highestSpendingCategory {
                    quickStatItem(
                        title: "Top Category",
                        value: highest.category.rawValue,
                        icon: highest.category.iconName
                    )
                }

                quickStatItem(
                    title: "Net Balance",
                    value: CurrencyFormatter.formatDecimal(viewModel.netBalance),
                    icon: "equal.circle"
                )
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color("CardBackground"))
        )
        .shadow(color: .black.opacity(0.03), radius: 6, x: 0, y: 3)
    }

    private func quickStatItem(title: String, value: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon)
                .font(.subheadline)
                .foregroundStyle(Color("AccentGreen"))

            Text(value)
                .font(.subheadline.bold())
                .foregroundStyle(Color("PrimaryText"))
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            Text(title)
                .font(.caption2)
                .foregroundStyle(Color("SecondaryText"))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color("SecondaryMint").opacity(0.3))
        )
    }

    // MARK: - No Data Placeholder

    private func noDataPlaceholder(message: String) -> some View {
        VStack(spacing: 10) {
            Image(systemName: "chart.bar.xaxis.ascending")
                .font(.system(size: 32))
                .foregroundStyle(Color("SecondaryText").opacity(0.4))

            Text(message)
                .font(.subheadline)
                .foregroundStyle(Color("SecondaryText"))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
    }
}

// MARK: - Decimal Double Extension

private extension Decimal {
    var doubleValue: Double {
        NSDecimalNumber(decimal: self).doubleValue
    }
}
