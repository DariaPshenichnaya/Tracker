//
//  TrackerCategory.swift
//  Tracker
//
//  Created by Daria Pshenichnaya on 25.12.2026.
//

import Foundation

struct TrackerCategory {
    let title: String
    let trackers: [Tracker]

    func filtered(for day: Weekday, search: String) -> TrackerCategory? {
        let matches = trackers.filter {
            $0.schedule.contains(day) && (search.isEmpty || $0.name.localizedCaseInsensitiveContains(search))
        }
        guard !matches.isEmpty else { return nil }
        return TrackerCategory(title: title, trackers: matches)
    }
}
