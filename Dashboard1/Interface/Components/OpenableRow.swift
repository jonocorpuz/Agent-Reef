import SwiftUI

// Shared by the rows that open to show more.
extension View {
    /// Tells assistive technology whether this row is open.
    func accessibilityExpanded(_ isExpanded: Bool) -> some View {
        accessibilityValue(isExpanded ? "Expanded" : "Collapsed")
    }
}

/// For lists where at most one row is open at a time.
nonisolated extension Optional where Wrapped == String {
    /// Opens the row with this id, or closes it if it's already open.
    mutating func toggle(_ id: String) {
        self = self == id ? nil : id
    }
}
