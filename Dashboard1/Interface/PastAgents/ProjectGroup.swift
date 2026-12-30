import Foundation

/// The past sessions of one project folder, newest first.
nonisolated struct ProjectGroup: Identifiable {
    let folder: String
    let sessions: [PastSession]

    var id: String { folder }
    var name: String { projectName(folder) }

    /// Groups sessions that arrive newest first. The project used last comes first.
    static func groups(of sessions: [PastSession], matching search: String) -> [ProjectGroup] {
        let matches = search.isEmpty ? sessions : sessions.filter { $0.matches(search) }
        return Dictionary(grouping: matches, by: \.folder)
            .map { ProjectGroup(folder: $0.key, sessions: $0.value) }
            .sorted { $0.lastActive > $1.lastActive }
    }

    private var lastActive: Date { sessions.first?.lastActive ?? .distantPast }
}

private nonisolated extension PastSession {
    func matches(_ search: String) -> Bool {
        [title, project, lastPrompt ?? ""].contains { $0.localizedStandardContains(search) }
    }
}
