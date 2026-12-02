// SettingsView.swift
// RupeeWise
//
// Application settings and information screen.
// Provides data management, app info, and privacy details.

import SwiftUI

/// Settings screen with app info, data management, and about section.
///
/// KEY CONCEPT (for viva):
/// The "Clear All Data" button uses a confirmation dialog to prevent accidental
/// data loss. This is a critical UX pattern — destructive actions should always
/// require explicit confirmation.
struct SettingsView: View {
    @Environment(TransactionViewModel.self) private var viewModel
    @State private var showClearConfirmation = false
    @State private var showClearSuccess = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // MARK: - App Identity
                appHeader

                // MARK: - General Info
                generalSection

                // MARK: - Data Management
                dataSection

                // MARK: - About
                aboutSection

                // MARK: - Privacy
                privacySection

                // Footer
                Text("Made with ❤️ for learning")
                    .font(.caption)
                    .foregroundStyle(Color("SecondaryText").opacity(0.6))
                    .padding(.top, 8)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 32)
        }
        .background(Color("PrimaryBackground"))
        .navigationTitle("Settings")
        .confirmationDialog(
            "Clear All Transactions",
            isPresented: $showClearConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete All Transactions", role: .destructive) {
                viewModel.clearAllTransactions()
                showClearSuccess = true
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will permanently delete all your transactions. This action cannot be undone.")
        }
        .alert("Data Cleared", isPresented: $showClearSuccess) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("All transactions have been removed.")
        }
    }

    // MARK: - App Header

    private var appHeader: some View {
        VStack(spacing: 12) {
            // App icon placeholder
            ZStack {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(Color("AccentGreen"))
                    .frame(width: 72, height: 72)

                Text("₹")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            }
            .shadow(color: Color("AccentGreen").opacity(0.3), radius: 8, x: 0, y: 4)

            Text("RupeeWise")
                .font(.title2.bold())
                .foregroundStyle(Color("PrimaryText"))

            Text("Personal Expense Tracker")
                .font(.subheadline)
                .foregroundStyle(Color("SecondaryText"))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
    }

    // MARK: - General Section

    private var generalSection: some View {
        settingsCard(title: "General") {
            settingsRow(icon: "indianrupeesign.circle", title: "Currency", value: "Indian Rupee (₹)")
            Divider().padding(.leading, 48)
            settingsRow(icon: "iphone", title: "Platform", value: "iOS")
            Divider().padding(.leading, 48)
            settingsRow(icon: "swift", title: "Built with", value: "SwiftUI")
            Divider().padding(.leading, 48)
            settingsRow(icon: "number", title: "Version", value: "1.0.0")
        }
    }

    // MARK: - Data Section

    private var dataSection: some View {
        settingsCard(title: "Data") {
            settingsRow(icon: "internaldrive", title: "Storage", value: "Local (On Device)")
            Divider().padding(.leading, 48)
            settingsRow(icon: "doc.text", title: "Format", value: "JSON")
            Divider().padding(.leading, 48)
            settingsRow(icon: "number.circle", title: "Transactions", value: "\(viewModel.transactionCount)")
            Divider().padding(.leading, 48)

            // Clear all data button
            Button {
                showClearConfirmation = true
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "trash")
                        .font(.subheadline)
                        .foregroundStyle(.red)
                        .frame(width: 24)

                    Text("Clear All Transactions")
                        .font(.subheadline)
                        .foregroundStyle(.red)

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundStyle(.red.opacity(0.5))
                }
                .padding(.vertical, 12)
            }
        }
    }

    // MARK: - About Section

    private var aboutSection: some View {
        settingsCard(title: "About") {
            VStack(alignment: .leading, spacing: 12) {
                Text("RupeeWise is a personal expense tracker designed to help students and young professionals understand their spending habits.")
                    .font(.subheadline)
                    .foregroundStyle(Color("SecondaryText"))
                    .lineSpacing(4)

                Text("Built as an iOS capstone project demonstrating SwiftUI, MVVM architecture, local data persistence, and unit testing.")
                    .font(.subheadline)
                    .foregroundStyle(Color("SecondaryText"))
                    .lineSpacing(4)
            }
            .padding(.vertical, 4)
        }
    }

    // MARK: - Privacy Section

    private var privacySection: some View {
        settingsCard(title: "Privacy") {
            VStack(alignment: .leading, spacing: 10) {
                privacyItem(icon: "lock.shield", text: "All data stored locally on your device")
                privacyItem(icon: "wifi.slash", text: "No internet connection required")
                privacyItem(icon: "person.crop.circle.badge.xmark", text: "No account or sign-up needed")
                privacyItem(icon: "eye.slash", text: "No analytics or tracking")
                privacyItem(icon: "hand.raised", text: "No third-party data sharing")
            }
        }
    }

    // MARK: - Helpers

    private func settingsCard(title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color("SecondaryText"))
                .textCase(.uppercase)
                .padding(.leading, 4)

            VStack(spacing: 0) {
                content()
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color("CardBackground"))
            )
            .shadow(color: .black.opacity(0.03), radius: 6, x: 0, y: 3)
        }
    }

    private func settingsRow(icon: String, title: String, value: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.subheadline)
                .foregroundStyle(Color("AccentGreen"))
                .frame(width: 24)

            Text(title)
                .font(.subheadline)
                .foregroundStyle(Color("PrimaryText"))

            Spacer()

            Text(value)
                .font(.subheadline)
                .foregroundStyle(Color("SecondaryText"))
        }
        .padding(.vertical, 8)
    }

    private func privacyItem(icon: String, text: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(Color("AccentGreen"))
                .frame(width: 20)

            Text(text)
                .font(.subheadline)
                .foregroundStyle(Color("SecondaryText"))
        }
    }
}
