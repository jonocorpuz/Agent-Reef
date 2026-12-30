import SwiftUI

/// Helpers for rows that open to show more, where at most one row is open at a time.
nonisolated extension Optional where Wrapped == String {
    /// Opens the row with this id, or closes it if it's already open.
    mutating func toggle(_ id: String) {
        self = self == id ? nil : id
    }
}
