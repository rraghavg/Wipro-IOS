// ContentView.swift
// RupeeWise
//
// The root view that sets up the tab bar navigation.
// Uses native iOS TabView with a clean, minimal design.

import SwiftUI

/// Root view containing the bottom tab bar navigation.
///
/// KEY CONCEPT (for viva):
/// TabView is SwiftUI's native tab bar component.
/// Each tab contains a NavigationStack for push navigation within that tab.
/// The @Environment property wrapper lets us access the shared ViewModel.
struct ContentView: View {
    @Environment(TransactionViewModel.self) private var viewModel
    @State private var selectedTab = 0
    @State private var showAddTransaction = false

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                // MARK: - Home Tab
                NavigationStack {
                    DashboardView(showAddTransaction: $showAddTransaction)
                }
                .tag(0)
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }

                // MARK: - Transactions Tab
                NavigationStack {
                    TransactionsView()
                }
                .tag(1)
                .tabItem {
                    Label("Transactions", systemImage: "list.bullet")
                }

                // MARK: - Analytics Tab
                NavigationStack {
                    AnalyticsView()
                }
                .tag(2)
                .tabItem {
                    Label("Analytics", systemImage: "chart.pie.fill")
                }

                // MARK: - Settings Tab
                NavigationStack {
                    SettingsView()
                }
                .tag(3)
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
            }
            .tint(Color("AccentGreen"))
        }
        .sheet(isPresented: $showAddTransaction) {
            AddTransactionView()
        }
        // Error alert shown when persistence or validation fails
        .alert("Error", isPresented: Bindable(viewModel).showError) {
            Button("OK", role: .cancel) {
                viewModel.errorMessage = nil
            }
        } message: {
            Text(viewModel.errorMessage ?? "An unexpected error occurred.")
        }
    }
}
