//
//  TrackerTestData.swift
//  TrackerTests
//
//  Created by Daria Pshenichnaya on 25.12.2026.
//

import XCTest
@testable import Tracker

@MainActor
func makeSUT(database: TrackerDatabase = TrackerDatabase(inMemory: true)) throws -> TrackersViewModel {
    let viewModel = TrackersViewModel(database: database)
    try viewModel.load()
    return viewModel
}

@MainActor
@discardableResult
func addHabit(
    to viewModel: TrackersViewModel,
    name: String = "Прогулка",
    schedule: Set<Weekday> = Set(Weekday.allCases)
) throws -> UUID {
    let tracker = Tracker(id: UUID(), name: name, color: .trackerRed, emoji: "🌿", schedule: schedule)
    try viewModel.addHabit(tracker, categoryTitle: "Важное")
    return try XCTUnwrap(viewModel.categories.first?.trackers.last?.id)
}
