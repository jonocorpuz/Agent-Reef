nonisolated extension Agent {
    /// One line on what matters most right now: what it needs, what it's doing, or where it is.
    var summary: String {
        switch status {
        case .waiting: waitingFor?.capitalizingFirstLetter ?? activity.action ?? project
        case .working: activity.action ?? project
        case .idle: project
        }
    }
}

private nonisolated extension String {
    var capitalizingFirstLetter: String { prefix(1).uppercased() + dropFirst() }
}
