//
//  TrackerCategoryTests.swift
//  TrackerTests
//
//  Created by Daria Pshenichnaya on 25.12.2026.
//

import UIKit
import XCTest
@testable import Tracker

final class TrackerCategoryTests: XCTestCase {

    func testSearchMatchesPartOfNameIgnoringCase() {
        // Given
        let category = makeCategory()

        // When
        let result = category.filtered(for: .saturday, search: "БЕГ")

        // Then
        XCTAssertEqual(result?.trackers.map(\.name), ["Утренний бег"])
    }

    func testSearchExcludesMatchingHabitOnUnscheduledDay() {
        // Given
        let category = makeCategory()

        // When
        let result = category.filtered(for: .monday, search: "БЕГ")

        // Then
        XCTAssertNil(result)
    }

    func testHidesCategoryWhenNoHabitsAreScheduled() {
        // Given
        let category = makeCategory()

        // When
        let result = category.filtered(for: .sunday, search: "")

        // Then
        XCTAssertNil(result)
    }

    // MARK: - Helpers

    private func makeCategory() -> TrackerCategory {
        let running = Tracker(
            id: UUID(),
            name: "Утренний бег",
            color: .red,
            emoji: "🏃",
            schedule: [.saturday]
        )
        let reading = Tracker(
            id: UUID(),
            name: "Чтение",
            color: .blue,
            emoji: "📚",
            schedule: [.monday, .saturday]
        )
        return TrackerCategory(title: "Важное", trackers: [running, reading])
    }
}
