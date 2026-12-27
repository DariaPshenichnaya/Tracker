//
//  TrackersViewControllerTests.swift
//  TrackerTests
//
//  Created by Daria Pshenichnaya on 25.12.2026.
//

import UIKit
import XCTest
@testable import Tracker

@MainActor
final class TrackersViewControllerTests: XCTestCase {

    private let calendar = Calendar.current

    func testAddingHabitPreservesExistingCategory() throws {
        // Given
        let sut = try makeSUT()
        try addHabit(to: sut, name: "Бег", schedule: [.monday])
        let original = try XCTUnwrap(sut.categories.first)

        // When
        try addHabit(to: sut, name: "Чтение", schedule: [.tuesday])

        // Then
        XCTAssertEqual(original.trackers.map(\.name), ["Бег"])
        XCTAssertEqual(sut.categories.count, 1)
        XCTAssertEqual(sut.categories.first?.title, original.title)
        XCTAssertEqual(sut.categories.first?.trackers.map(\.name), ["Бег", "Чтение"])
    }

    func testCreatedTrackersHaveUniqueIDs() throws {
        // Given
        let sut = try makeSUT()
        let firstID = try addHabit(to: sut)

        // When
        let secondID = try addHabit(to: sut)

        // Then
        XCTAssertNotEqual(firstID, secondID)
    }

    func testStoredHabitKeepsCustomStyleAndSchedule() throws {
        // Given
        let database = TrackerDatabase(inMemory: true)
        let sut = try makeSUT(database: database)
        let tracker = Tracker(
            id: UUID(), name: "Музыка", color: UIColor(rgb: 0x33CF69),
            emoji: "🎸", schedule: [.sunday, .tuesday, .saturday]
        )

        // When
        try sut.addHabit(tracker, categoryTitle: "Важное")

        // Then
        let restored = try XCTUnwrap(makeSUT(database: database).categories.first?.trackers.first)
        XCTAssertEqual(restored.id, tracker.id)
        XCTAssertEqual(restored.name, tracker.name)
        XCTAssertEqual(restored.emoji, tracker.emoji)
        XCTAssertEqual(restored.color, tracker.color)
        XCTAssertEqual(restored.schedule, tracker.schedule)
    }

    func testDatePickerUsesCompactDateMode() throws {
        // Given
        let sut = TrackersViewController(viewModel: TrackersViewModel(database: TrackerDatabase(inMemory: true)))
        sut.loadViewIfNeeded()

        // When
        let picker = try XCTUnwrap(sut.navigationItem.rightBarButtonItem?.customView as? UIDatePicker)

        // Then
        XCTAssertEqual(picker.preferredDatePickerStyle, .compact)
        XCTAssertEqual(picker.datePickerMode, .date)
    }

    func testSelectingDateUpdatesCurrentDate() throws {
        // Given
        let viewModel = TrackersViewModel(database: TrackerDatabase(inMemory: true))
        let sut = TrackersViewController(viewModel: viewModel)
        sut.loadViewIfNeeded()
        let picker = try XCTUnwrap(sut.navigationItem.rightBarButtonItem?.customView as? UIDatePicker)
        let tomorrow = try XCTUnwrap(calendar.date(byAdding: .day, value: 1, to: viewModel.currentDate))

        // When
        picker.date = tomorrow
        picker.sendActions(for: .valueChanged)

        // Then
        XCTAssertTrue(calendar.isDate(viewModel.currentDate, inSameDayAs: tomorrow))
    }

    func testAddingHabitDisplaysItOnScheduledDay() throws {
        // Given
        let sut = try makeSUT()
        let today = try XCTUnwrap(Weekday(rawValue: calendar.component(.weekday, from: sut.currentDate)))

        // When
        try addHabit(to: sut, name: "Бег", schedule: [today])
        try addHabit(to: sut, name: "Чтение")

        // Then
        XCTAssertEqual(sut.visibleCategories.first?.trackers.map(\.name), ["Бег", "Чтение"])
    }

    func testSelectingDateFiltersTrackersBySchedule() throws {
        // Given
        let sut = try makeSUT()
        let today = try XCTUnwrap(Weekday(rawValue: calendar.component(.weekday, from: sut.currentDate)))
        let tomorrow = try XCTUnwrap(calendar.date(byAdding: .day, value: 1, to: sut.currentDate))
        try addHabit(to: sut, name: "Бег", schedule: [today])
        try addHabit(to: sut, name: "Чтение")

        // When
        sut.selectDate(tomorrow)

        // Then
        XCTAssertEqual(sut.visibleCategories.first?.trackers.map(\.name), ["Чтение"])
    }
}
