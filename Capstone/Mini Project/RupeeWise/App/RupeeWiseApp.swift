// RupeeWiseApp.swift
// RupeeWise
//
// The entry point of the RupeeWise application.
// Creates the shared ViewModel and injects it into the view hierarchy.

import SwiftUI

/// App entry point. The @main attribute tells iOS this is where the app starts.
///
/// KEY CONCEPT (for viva):
/// We create a single TransactionViewModel here and pass it to ContentView.
/// SwiftUI's @State ensures this ViewModel lives as long as the app does.
/// All child views access this same ViewModel, so they all share the same data.
@main
struct RupeeWiseApp: App {
    /// The shared ViewModel that holds all transaction data.
    /// @State keeps it alive for the lifetime of the app.
    @State private var viewModel = TransactionViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(viewModel)
        }
    }
}
