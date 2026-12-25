//
//  TrackerTestData.swift
//  TrackerTests
//
//  Created by Daria Pshenichnaya on 25.12.2026.
//

import XCTest
@testable import Tracker

@MainActor
func makeSUT() -> TrackersViewController {
    let controller = TrackersViewController()
    controller.loadViewIfNeeded()
    return controller
}

@MainActor
func addDailyHabit(to controller: TrackersViewController, name: String = "Прогулка") throws -> UUID {
    controller.addHabit(name: name, schedule: Set(Weekday.allCases))
    return try XCTUnwrap(controller.categories.first?.trackers.last?.id)
}
