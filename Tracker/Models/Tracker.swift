//
//  Tracker.swift
//  Tracker
//
//  Created by Daria Pshenichnaya on 24.12.2026.
//

import UIKit

struct Tracker {
    let id: UUID
    let name: String
    let color: UIColor
    let emoji: String
    let schedule: Set<Weekday>
    var isPinned = false
}
