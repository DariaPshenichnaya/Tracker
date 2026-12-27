//
//  TrackerCellTests.swift
//  TrackerTests
//
//  Created by Daria Pshenichnaya on 25.12.2026.
//

import XCTest
@testable import Tracker

final class TrackerCellTests: XCTestCase {

    @MainActor
    func testDayCountDeclension() {
        // Given
        let counts = [0, 1, 2, 5, 11, 12, 14, 21, 22, 111]

        // When
        let labels = counts.map(TrackerCell.dayCountText)

        // Then
        if Bundle.main.preferredLocalizations.first == "en" {
            XCTAssertEqual(labels, counts.map { "\($0) " + ($0 == 1 ? "day" : "days") })
            return
        }
        XCTAssertEqual(labels, [
            "0 дней", "1 день", "2 дня", "5 дней", "11 дней",
            "12 дней", "14 дней", "21 день", "22 дня", "111 дней"
        ])
    }

    @MainActor
    func testMainScreenLanguage() throws {
        let english = Bundle.main.preferredLocalizations.first == "en"
        XCTAssertEqual(try makeSUT().title, english ? "Trackers" : "Трекеры")
        XCTAssertEqual(StatisticsViewModel().title, english ? "Statistics" : "Статистика")
        XCTAssertEqual(String(localized: "filters.title"), english ? "Filters" : "Фильтры")
    }
}
