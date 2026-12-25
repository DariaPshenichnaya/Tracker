//
//  WeekdayTests.swift
//  TrackerTests
//
//  Created by Daria Pshenichnaya on 25.12.2026.
//

import XCTest
@testable import Tracker

final class WeekdayTests: XCTestCase {

    func testCalendarWeekdaysStartWithMondayInSchedule() {
        // Given
        let days = Weekday.allCases

        // When
        let values = days.map(\.rawValue)

        // Then
        XCTAssertEqual(days.first, .monday)
        XCTAssertEqual(values, [2, 3, 4, 5, 6, 7, 1])
    }

    func testSummaryListsSelectedDaysInWeekOrder() {
        // Given
        let days: Set<Weekday> = [.sunday, .friday, .monday]

        // When
        let summary = Weekday.summary(for: days)

        // Then
        XCTAssertEqual(summary, "Пн, Пт, Вс")
    }

    func testSummaryForAllDays() {
        // Given
        let days = Set(Weekday.allCases)

        // When
        let summary = Weekday.summary(for: days)

        // Then
        XCTAssertEqual(summary, "Каждый день")
    }

    func testSummaryForEmptySchedule() {
        // Given
        let days: Set<Weekday> = []

        // When
        let summary = Weekday.summary(for: days)

        // Then
        XCTAssertEqual(summary, "")
    }
}
