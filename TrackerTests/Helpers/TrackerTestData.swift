//
//  TrackerTestData.swift
//  TrackerTests
//
//  Created by Daria Pshenichnaya on 25.12.2026.
//

import XCTest
@testable import Tracker

@MainActor
func makeSUT(database: TrackerDatabase = TrackerDatabase(inMemory: true)) -> TrackersViewController {
    let controller = TrackersViewController(database: database)
    controller.loadViewIfNeeded()
    return controller
}

@MainActor
@discardableResult
func addHabit(
    to controller: TrackersViewController,
    name: String = "Прогулка",
    schedule: Set<Weekday> = Set(Weekday.allCases)
) throws -> UUID {
    let tracker = Tracker(id: UUID(), name: name, color: .trackerRed, emoji: "🌿", schedule: schedule)
    try controller.addHabit(tracker, categoryTitle: "Важное")
    return try XCTUnwrap(controller.categories.first?.trackers.last?.id)
}
