import Foundation

/// Steps through calendar days.
nonisolated struct DayMath {
    private let calendar = Calendar.current

    func startOfDay(_ date: Date) -> Date { calendar.startOfDay(for: date) }

    /// Some time zones skip midnight when clocks change, so this always returns to the start of the day.
    func day(_ day: Date, minus count: Int) -> Date {
        calendar.startOfDay(for: calendar.date(byAdding: .day, value: -count, to: day)!)
    }
}
