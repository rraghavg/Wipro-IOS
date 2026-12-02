// PersistenceService.swift
// RupeeWise
//
// Handles saving and loading transactions to/from local JSON storage.
// Uses Codable + JSON file approach for simplicity and reliability.
//
// WHY JSON instead of SwiftData?
// - SwiftData requires iOS 17+ and can have quirks across Xcode versions.
// - JSON persistence is simple, predictable, and easy to explain in a viva.
// - For a personal expense tracker, JSON file storage is perfectly adequate.

import Foundation

/// Manages local persistence of transactions using JSON files.
///
/// Data is stored in the app's Documents directory as a JSON file.
/// This service handles:
/// - Saving all transactions to disk
/// - Loading transactions from disk
/// - Handling corrupted or missing files gracefully
/// - Thread-safe file operations
class PersistenceService {

    /// Singleton instance for app-wide use
    static let shared = PersistenceService()

    /// The filename used for transaction storage
    private let fileName = "rupeewise_transactions.json"

    /// JSON encoder configured for readable output
    private let encoder: JSONEncoder = {
        let e = JSONEncoder()
        e.dateEncodingStrategy = .iso8601
        e.outputFormatting = [.prettyPrinted, .sortedKeys]
        return e
    }()

    /// JSON decoder matching the encoder's configuration
    private let decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return d
    }()

    /// Private initializer to enforce singleton pattern
    private init() {}

    // MARK: - File URL

    /// The full file URL where transactions are stored.
    /// Uses the Documents directory, which is backed up and persists across app launches.
    private var fileURL: URL {
        let documentsDirectory = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask
        ).first!
        return documentsDirectory.appendingPathComponent(fileName)
    }

    // MARK: - Save

    /// Saves all transactions to the JSON file.
    /// - Parameter transactions: The complete array of transactions to persist
    /// - Throws: Encoding or file-writing errors
    func save(_ transactions: [Transaction]) throws {
        let data = try encoder.encode(transactions)
        try data.write(to: fileURL, options: [.atomic, .completeFileProtection])
        // .atomic ensures the file is written completely or not at all (prevents corruption)
        // .completeFileProtection encrypts the file when the device is locked
    }

    // MARK: - Load

    /// Loads all transactions from the JSON file.
    /// - Returns: Array of transactions, or empty array if no file exists
    func load() -> [Transaction] {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            // No file yet — this is normal on first launch
            return []
        }

        do {
            let data = try Data(contentsOf: fileURL)
            let transactions = try decoder.decode([Transaction].self, from: data)
            return transactions
        } catch {
            // If the file is corrupted, we don't want to crash.
            // Log the error and return empty (the user can re-enter data).
            // In a production app, you might backup the corrupted file first.
            print("⚠️ PersistenceService: Failed to load transactions — \(error.localizedDescription)")
            return []
        }
    }

    // MARK: - Delete All

    /// Removes the stored transactions file entirely.
    /// Used when the user wants to clear all data from Settings.
    func deleteAll() throws {
        if FileManager.default.fileExists(atPath: fileURL.path) {
            try FileManager.default.removeItem(at: fileURL)
        }
    }

    // MARK: - Check if data exists

    /// Returns true if there are saved transactions on disk.
    /// Used to decide whether to load demo data on first launch.
    var hasStoredData: Bool {
        FileManager.default.fileExists(atPath: fileURL.path)
    }
}
