import UIKit

struct Tracker {
    let id: UUID
    let name: String
    let color: UIColor
    let emoji: String
    let schedule: Set<WeekDay>
}

struct TrackerCategory {
    let title: String
    let trackers: [Tracker]

    func filtered(for day: WeekDay, search: String) -> TrackerCategory? {
        let matches = trackers.filter {
            $0.schedule.contains(day) && (search.isEmpty || $0.name.localizedCaseInsensitiveContains(search))
        }
        guard !matches.isEmpty else { return nil }
        return TrackerCategory(title: title, trackers: matches)
    }
}

struct TrackerRecord: Equatable {
    let trackerID: UUID
    let date: Date
}
