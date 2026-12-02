// TransactionRow.swift
// RupeeWise
//
// Reusable row component for displaying a single transaction.
// Used in Dashboard (recent transactions) and TransactionsView (full list).

import SwiftUI

/// A single transaction row with icon, title, category, date, and amount.
///
/// Design: Clean, minimal row with the category icon on the left,
/// transaction details in the middle, and the amount on the right.
/// Income is shown in green, expenses in the default text color.
struct TransactionRow: View {
    let transaction: Transaction

    var body: some View {
        HStack(spacing: 12) {
            // Category icon badge
            Image(systemName: transaction.category.iconName)
                .font(.caption)
                .foregroundStyle(transaction.category.color)
                .frame(width: 36, height: 36)
                .background(transaction.category.backgroundColor)
                .clipShape(RoundedRectangle(cornerRadius: 10))

            // Title and category
            VStack(alignment: .leading, spacing: 3) {
                Text(transaction.title)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Color("PrimaryText"))
                    .lineLimit(1)

                HStack(spacing: 4) {
                    Text(transaction.category.rawValue)
                        .font(.caption)
                        .foregroundStyle(Color("SecondaryText"))

                    Text("·")
                        .font(.caption)
                        .foregroundStyle(Color("SecondaryText"))

                    Text(transaction.date.relativeDate)
                        .font(.caption)
                        .foregroundStyle(Color("SecondaryText"))
                }
            }

            Spacer()

            // Amount with income/expense indicator
            Text(formattedAmount)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(amountColor)
                .monospacedDigit()
        }
        .padding(.vertical, 6)
    }

    /// Formatted amount with + or - prefix
    private var formattedAmount: String {
        let formatted = CurrencyFormatter.formatDecimal(transaction.amount)
        return transaction.transactionType == .income ? "+\(formatted)" : "-\(formatted)"
    }

    /// Green for income, coral for expenses
    private var amountColor: Color {
        transaction.transactionType == .income
            ? Color("AccentGreen")
            : Color(red: 0.9, green: 0.5, blue: 0.45)
    }
}
