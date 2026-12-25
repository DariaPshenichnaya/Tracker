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
        let sut = makeSUT()
        sut.addHabit(name: "Бег", schedule: [.monday])
        let original = try XCTUnwrap(sut.categories.first)

        // When
        sut.addHabit(name: "Чтение", schedule: [.tuesday])

        // Then
        XCTAssertEqual(original.trackers.map(\.name), ["Бег"])
        XCTAssertEqual(sut.categories.count, 1)
        XCTAssertEqual(sut.categories.first?.title, original.title)
        XCTAssertEqual(sut.categories.first?.trackers.map(\.name), ["Бег", "Чтение"])
    }

    func testCreatedTrackersHaveUniqueIDs() throws {
        // Given
        let sut = makeSUT()
        let firstID = try addDailyHabit(to: sut)

        // When
        let secondID = try addDailyHabit(to: sut)

        // Then
        XCTAssertNotEqual(firstID, secondID)
    }

    func testDatePickerUsesCompactDateMode() throws {
        // Given
        let sut = makeSUT()

        // When
        let picker = try XCTUnwrap(sut.navigationItem.rightBarButtonItem?.customView as? UIDatePicker)

        // Then
        XCTAssertEqual(picker.preferredDatePickerStyle, .compact)
        XCTAssertEqual(picker.datePickerMode, .date)
    }

    func testSelectingDateUpdatesCurrentDate() throws {
        // Given
        let sut = makeSUT()
        let picker = try XCTUnwrap(sut.navigationItem.rightBarButtonItem?.customView as? UIDatePicker)
        let tomorrow = try XCTUnwrap(calendar.date(byAdding: .day, value: 1, to: sut.currentDate))

        // When
        picker.date = tomorrow
        picker.sendActions(for: .valueChanged)

        // Then
        XCTAssertTrue(calendar.isDate(sut.currentDate, inSameDayAs: tomorrow))
    }

    func testAddingHabitDisplaysItOnScheduledDay() throws {
        // Given
        let sut = makeSUT()
        let today = try XCTUnwrap(Weekday(rawValue: calendar.component(.weekday, from: sut.currentDate)))

        // When
        sut.addHabit(name: "Бег", schedule: [today])
        sut.addHabit(name: "Чтение", schedule: Set(Weekday.allCases))

        // Then
        XCTAssertEqual(sut.visibleCategories.first?.trackers.map(\.name), ["Бег", "Чтение"])
    }

    func testSelectingDateFiltersTrackersBySchedule() throws {
        // Given
        let sut = makeSUT()
        let today = try XCTUnwrap(Weekday(rawValue: calendar.component(.weekday, from: sut.currentDate)))
        let tomorrow = try XCTUnwrap(calendar.date(byAdding: .day, value: 1, to: sut.currentDate))
        sut.addHabit(name: "Бег", schedule: [today])
        sut.addHabit(name: "Чтение", schedule: Set(Weekday.allCases))

        // When
        sut.selectDate(tomorrow)

        // Then
        XCTAssertEqual(sut.visibleCategories.first?.trackers.map(\.name), ["Чтение"])
    }
}
