// TransactionsView.swift
// RupeeWise
//
// Complete transaction history with search, filtering, edit, and delete capabilities.

import SwiftUI

/// Displays all transactions with search, category filter, and date filter.
///
/// KEY CONCEPT (for viva):
/// This view uses computed properties from the ViewModel (`filteredTransactions`,
/// `groupedTransactions`) which automatically update when the user types in the
/// search bar or selects a filter. SwiftUI re-renders only the parts that changed.
struct TransactionsView: View {
    @Environment(TransactionViewModel.self) private var viewModel
    @State private var showAddTransaction = false
    @State private var transactionToEdit: Transaction? = nil

    var body: some View {
        VStack(spacing: 0) {
            // MARK: - Date Filter Pills
            dateFilterPills

            // MARK: - Category Filter (horizontal scroll)
            categoryFilterScroll

            // MARK: - Transaction List
            if viewModel.filteredTransactions.isEmpty {
                emptyState
            } else {
                transactionList
            }
        }
        .background(Color("PrimaryBackground"))
        .navigationTitle("Transactions")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showAddTransaction = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                        .foregroundStyle(Color("AccentGreen"))
                }
            }
        }
        .searchable(
            text: Bindable(viewModel).searchText,
            prompt: "Search transactions..."
        )
        .sheet(isPresented: $showAddTransaction) {
            AddTransactionView()
        }
        .sheet(item: $transactionToEdit) { transaction in
            AddTransactionView(editingTransaction: transaction)
        }
    }

    // MARK: - Date Filter Pills

    private var dateFilterPills: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(DateFilter.allCases, id: \.self) { filter in
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            viewModel.selectedMonthFilter = filter
                        }
                    } label: {
                        Text(filter.rawValue)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(
                                viewModel.selectedMonthFilter == filter
                                    ? .white
                                    : Color("PrimaryText")
                            )
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(
                                Capsule()
                                    .fill(
                                        viewModel.selectedMonthFilter == filter
                                            ? Color("AccentGreen")
                                            : Color("SecondaryMint").opacity(0.5)
                                    )
                            )
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
        }
    }

    // MARK: - Category Filter

    private var categoryFilterScroll: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                // "All" option
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        viewModel.selectedCategoryFilter = nil
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "square.grid.2x2")
                            .font(.caption2)
                        Text("All")
                            .font(.caption)
                    }
                    .foregroundStyle(
                        viewModel.selectedCategoryFilter == nil
                            ? .white
                            : Color("PrimaryText")
                    )
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        Capsule().fill(
                            viewModel.selectedCategoryFilter == nil
                                ? Color("AccentGreen")
                                : Color("CardBackground")
                        )
                    )
                    .overlay(
                        Capsule()
                            .strokeBorder(Color("SecondaryText").opacity(0.1), lineWidth: 1)
                    )
                }

                // Individual categories
                ForEach(ExpenseCategory.allCases) { category in
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            viewModel.selectedCategoryFilter = category
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: category.iconName)
                                .font(.caption2)
                            Text(category.rawValue)
                                .font(.caption)
                        }
                        .foregroundStyle(
                            viewModel.selectedCategoryFilter == category
                                ? .white
                                : Color("PrimaryText")
                        )
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(
                            Capsule().fill(
                                viewModel.selectedCategoryFilter == category
                                    ? category.color
                                    : Color("CardBackground")
                            )
                        )
                        .overlay(
                            Capsule()
                                .strokeBorder(Color("SecondaryText").opacity(0.1), lineWidth: 1)
                        )
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 8)
        }
    }

    // MARK: - Transaction List

    private var transactionList: some View {
        ScrollView {
            LazyVStack(spacing: 16, pinnedViews: [.sectionHeaders]) {
                ForEach(viewModel.groupedTransactions, id: \.key) { group in
                    Section {
                        VStack(spacing: 2) {
                            ForEach(group.transactions) { transaction in
                                TransactionRow(transaction: transaction)
                                    .contentShape(Rectangle())
                                    .onTapGesture {
                                        transactionToEdit = transaction
                                    }
                                    .contextMenu {
                                        Button {
                                            transactionToEdit = transaction
                                        } label: {
                                            Label("Edit", systemImage: "pencil")
                                        }

                                        Button(role: .destructive) {
                                            withAnimation {
                                                viewModel.deleteTransaction(id: transaction.id)
                                            }
                                        } label: {
                                            Label("Delete", systemImage: "trash")
                                        }
                                    }
                                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                        Button(role: .destructive) {
                                            withAnimation {
                                                viewModel.deleteTransaction(id: transaction.id)
                                            }
                                        } label: {
                                            Label("Delete", systemImage: "trash")
                                        }
                                    }
                                    .swipeActions(edge: .leading) {
                                        Button {
                                            transactionToEdit = transaction
                                        } label: {
                                            Label("Edit", systemImage: "pencil")
                                        }
                                        .tint(Color("AccentGreen"))
                                    }

                                if transaction.id != group.transactions.last?.id {
                                    Divider()
                                        .padding(.leading, 48)
                                }
                            }
                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(Color("CardBackground"))
                        )
                        .shadow(color: .black.opacity(0.03), radius: 6, x: 0, y: 3)
                        .padding(.horizontal, 20)
                    } header: {
                        HStack {
                            Text(group.key)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(Color("SecondaryText"))
                            Spacer()
                        }
                        .padding(.horizontal, 24)
                        .padding(.vertical, 6)
                        .background(Color("PrimaryBackground"))
                    }
                }
            }
            .padding(.bottom, 32)
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 16) {
            Spacer()

            Image(systemName: "magnifyingglass")
                .font(.system(size: 48))
                .foregroundStyle(Color("SecondaryText").opacity(0.4))

            Text(viewModel.searchText.isEmpty ? "No Transactions" : "No Results")
                .font(.title3.bold())
                .foregroundStyle(Color("PrimaryText"))

            Text(viewModel.searchText.isEmpty
                 ? "Add your first transaction to get started."
                 : "Try adjusting your search or filters.")
                .font(.subheadline)
                .foregroundStyle(Color("SecondaryText"))
                .multilineTextAlignment(.center)

            if viewModel.searchText.isEmpty {
                Button {
                    showAddTransaction = true
                } label: {
                    Text("Add Transaction")
                        .font(.subheadline.bold())
                        .foregroundStyle(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(Color("AccentGreen"))
                        .clipShape(Capsule())
                }
                .padding(.top, 8)
            }

            Spacer()
        }
        .padding(40)
    }
}
