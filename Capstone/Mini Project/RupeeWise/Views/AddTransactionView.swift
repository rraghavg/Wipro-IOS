// AddTransactionView.swift
// RupeeWise
//
// Elegant form for adding and editing transactions.
// Reused for both creating new transactions and editing existing ones.

import SwiftUI

/// Form for adding a new transaction or editing an existing one.
///
/// KEY CONCEPT (for viva):
/// - This view uses @State for form fields (local, temporary state).
/// - On "Save", it validates the input using ValidationHelper.
/// - If valid, it creates a Transaction and calls the ViewModel's add/update method.
/// - The @Environment(\.dismiss) action closes the sheet.
/// - The same view handles both add and edit by checking `editingTransaction`.
struct AddTransactionView: View {
    @Environment(TransactionViewModel.self) private var viewModel
    @Environment(\.dismiss) private var dismiss

    /// If set, we're editing this transaction instead of creating a new one.
    var editingTransaction: Transaction? = nil

    // MARK: - Form State

    @State private var title: String = ""
    @State private var amountText: String = ""
    @State private var transactionType: TransactionType = .expense
    @State private var selectedCategory: ExpenseCategory = .foodAndDining
    @State private var date: Date = Date()
    @State private var note: String = ""

    // Validation error messages
    @State private var titleError: String? = nil
    @State private var amountError: String? = nil
    @State private var showValidationErrors = false

    /// Whether we're in edit mode
    private var isEditing: Bool { editingTransaction != nil }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // MARK: - Amount Input
                    amountSection

                    // MARK: - Transaction Type Toggle
                    typeToggle

                    // MARK: - Form Fields
                    formFields

                    // MARK: - Save Button
                    saveButton
                }
                .padding(20)
            }
            .background(Color("PrimaryBackground"))
            .navigationTitle(isEditing ? "Edit Transaction" : "Add Transaction")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundStyle(Color("SecondaryText"))
                }
            }
            .onAppear {
                // Pre-fill form if editing
                if let transaction = editingTransaction {
                    title = transaction.title
                    amountText = "\(transaction.amount)"
                    transactionType = transaction.transactionType
                    selectedCategory = transaction.category
                    date = transaction.date
                    note = transaction.note
                }
            }
        }
    }

    // MARK: - Amount Section

    private var amountSection: some View {
        VStack(spacing: 8) {
            Text("Amount")
                .font(.subheadline)
                .foregroundStyle(Color("SecondaryText"))

            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text("₹")
                    .font(.system(size: 32, weight: .light, design: .rounded))
                    .foregroundStyle(Color("SecondaryText"))

                TextField("0", text: $amountText)
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundStyle(Color("PrimaryText"))
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.center)
                    .onChange(of: amountText) { _, _ in
                        amountError = nil
                    }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)

            if let error = amountError, showValidationErrors {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)
                    .transition(.opacity)
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color("CardBackground"))
        )
        .shadow(color: .black.opacity(0.03), radius: 6, x: 0, y: 3)
    }

    // MARK: - Transaction Type Toggle

    private var typeToggle: some View {
        HStack(spacing: 0) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    transactionType = .expense
                    if selectedCategory == .income {
                        selectedCategory = .foodAndDining
                    }
                }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.subheadline)
                    Text("Expense")
                        .font(.subheadline.weight(.semibold))
                }
                .foregroundStyle(transactionType == .expense ? .white : Color("PrimaryText"))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(transactionType == .expense
                              ? Color(red: 0.9, green: 0.5, blue: 0.45)
                              : Color.clear)
                )
            }

            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    transactionType = .income
                    selectedCategory = .income
                }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "arrow.down.circle.fill")
                        .font(.subheadline)
                    Text("Income")
                        .font(.subheadline.weight(.semibold))
                }
                .foregroundStyle(transactionType == .income ? .white : Color("PrimaryText"))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(transactionType == .income
                              ? Color("AccentGreen")
                              : Color.clear)
                )
            }
        }
        .padding(4)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color("SecondaryMint").opacity(0.4))
        )
    }

    // MARK: - Form Fields

    private var formFields: some View {
        VStack(spacing: 0) {
            // Title field
            formRow(icon: "pencil", label: "Title") {
                TextField("e.g. Starbucks Coffee", text: $title)
                    .font(.subheadline)
                    .onChange(of: title) { _, _ in
                        titleError = nil
                    }
            }

            if let error = titleError, showValidationErrors {
                HStack {
                    Text(error)
                        .font(.caption)
                        .foregroundStyle(.red)
                        .padding(.leading, 48)
                    Spacer()
                }
                .padding(.bottom, 8)
            }

            Divider().padding(.leading, 48)

            // Category picker (only for expenses)
            if transactionType == .expense {
                formRow(icon: "tag.fill", label: "Category") {
                    Picker("Category", selection: $selectedCategory) {
                        ForEach(ExpenseCategory.expenseCategories) { category in
                            HStack {
                                Image(systemName: category.iconName)
                                Text(category.rawValue)
                            }
                            .tag(category)
                        }
                    }
                    .tint(Color("PrimaryText"))
                }

                Divider().padding(.leading, 48)
            }

            // Date picker
            formRow(icon: "calendar", label: "Date") {
                DatePicker("", selection: $date, displayedComponents: .date)
                    .labelsHidden()
                    .tint(Color("AccentGreen"))
            }

            Divider().padding(.leading, 48)

            // Note field
            formRow(icon: "note.text", label: "Note") {
                TextField("Optional note...", text: $note)
                    .font(.subheadline)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color("CardBackground"))
        )
        .shadow(color: .black.opacity(0.03), radius: 6, x: 0, y: 3)
    }

    /// Helper to create consistent form rows.
    private func formRow<Content: View>(icon: String, label: String, @ViewBuilder content: () -> Content) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.subheadline)
                .foregroundStyle(Color("AccentGreen"))
                .frame(width: 24)

            Text(label)
                .font(.subheadline)
                .foregroundStyle(Color("SecondaryText"))
                .frame(width: 70, alignment: .leading)

            content()
        }
        .padding(.vertical, 12)
    }

    // MARK: - Save Button

    private var saveButton: some View {
        Button {
            saveTransaction()
        } label: {
            Text(isEditing ? "Save Changes" : "Add Transaction")
                .font(.headline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color("AccentGreen"))
                )
                .shadow(color: Color("AccentGreen").opacity(0.3), radius: 8, x: 0, y: 4)
        }
        .padding(.top, 8)
    }

    // MARK: - Save Logic

    /// Validates the form and saves the transaction.
    ///
    /// VALIDATION FLOW:
    /// 1. Validate title (must not be empty, at least 2 chars)
    /// 2. Validate amount (must be a positive number)
    /// 3. If any validation fails, show error messages and stop
    /// 4. If all valid, create/update the transaction and dismiss
    private func saveTransaction() {
        showValidationErrors = true

        // Validate title
        titleError = ValidationHelper.validateTitle(title)

        // Validate amount
        amountError = ValidationHelper.validateAmount(amountText)

        // Check if any errors exist
        guard titleError == nil, amountError == nil else { return }

        // Parse the amount safely
        guard let amount = Decimal(string: amountText.trimmingCharacters(in: .whitespaces)),
              amount > 0 else {
            amountError = "Please enter a valid amount"
            return
        }

        // Create the transaction
        let transaction = Transaction(
            id: editingTransaction?.id ?? UUID(),
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            amount: amount,
            category: transactionType == .income ? .income : selectedCategory,
            date: date,
            note: note.trimmingCharacters(in: .whitespacesAndNewlines),
            transactionType: transactionType
        )

        // Save via ViewModel
        if isEditing {
            viewModel.updateTransaction(transaction)
        } else {
            viewModel.addTransaction(transaction)
        }

        // Close the sheet
        dismiss()
    }
}
